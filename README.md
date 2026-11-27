# APEX Month Picker

A custom **Oracle APEX Item Type plugin** that lets the user pick a *month and a
year*, never a day. The user sees `Maart 2026`; the item hands downstream code
`2026-03-01`.

It exists because the native APEX date picker forces a day, which is wrong for
reporting periods, price validity months and other month-grained data.

> The user interface is **Dutch** (month names, the `Selecteer maand`
> placeholder, error messages). See [Known limitations](#known-limitations).

---

## Repository layout

| Path | What it is |
|---|---|
| `item_type_plugin_month_picker_v4.sql` | APEX component export of the whole plugin — the thing you import. Contains the render procedure and all four plugin files. |
| `source/month_picker_render_proc_v4.sql` | The PL/SQL render procedure, unwrapped and readable. |
| `source/month_picker_v4.js` | The client side: `initMonthPicker(itemId, options)`. |
| `source/month_picker_v4.css` | Dropdown styling. |
| `month_picker_overdracht_NL.md` | Handover document (Dutch). The deep "why it is built this way" reference — read it before changing anything non-trivial. |

The files under `source/` are a byte-for-byte mirror of what is embedded in the
export; they exist so the code is diffable and reviewable in Git. **Edit the
source files, then re-export the plugin** — never only one of the two.

The export also carries minified `month_picker_v4.min.js` / `.min.css`. They are
current, but the plugin's *File URLs* reference the unminified files, so the
minified ones are not actually loaded.

---

## Requirements

- Oracle APEX. The export was produced by APEX **21.2.8** (export format
  `2021.10.15`) and imports into later releases; it runs in production on 24.2.
- A parsing schema you can create the plugin in. The export carries the
  workspace and application id of its original home — on import you pick your
  own target application.
- No database objects, grants or supporting objects are needed. The plugin is
  self-contained.

## Installation

1. In the target application: **Shared Components -> Plug-ins -> Import**, and
   pick `item_type_plugin_month_picker_v4.sql`.
   (Or run the script in SQLcl against the parsing schema, with
   `apex_application_install` pointed at the target application.)
2. Confirm all four plugin files landed under **Plug-in -> Files**, and that
   *File URLs* list `#PLUGIN_FILES#month_picker_v4.js` and
   `#PLUGIN_FILES#month_picker_v4.css`.
   If the JS reference is missing you get `initMonthPicker is not defined` on
   page load — that is the classic first failure.
3. Set a page item's **Type** to *Month Picker*.

---

## The value contract

- **Stored / passed value:** `YYYY-MM-DD`, with the day always `01`.
- **Displayed value:** `fmMonth YYYY` with `NLS_DATE_LANGUAGE = DUTCH`, initcap.

The item is a **string** in session state, not a `DATE`. Always convert with an
explicit mask — never let Oracle convert implicitly, because that leans on
`NLS_DATE_FORMAT`, which differs between SQL Developer, ORDS and a batch job.

```sql
where datum_kolom >= to_date(:P10_MAAND, 'YYYY-MM-DD')
  and datum_kolom <  add_months(to_date(:P10_MAAND, 'YYYY-MM-DD'), 1)
```

Recommended: keep the mask in exactly one place in the consuming application
rather than in every query and every process.

```sql
-- Value format of the month picker plugin. The only place in the
-- application that knows this.
c_monthpicker_masker constant varchar2(20 char) := 'YYYY-MM-DD';

-- TRUNC makes the day component irrelevant, so this keeps working if the
-- plugin ever returns something other than the 1st.
function maand_start (p_waarde in varchar2) return date is
begin
  return trunc(to_date(p_waarde, c_monthpicker_masker), 'MM');
end maand_start;
```

Setting a value programmatically must go through `apex.item`, because that is
what updates the visible field as well:

```js
apex.item('P10_MAAND').setValue('2026-03-01');   // correct
$('#P10_MAAND').val('2026-03-01');               // leaves the display stale
```

---

## Plugin attributes

| Attribute | Prompt in Page Designer | Type | Meaning |
|---|---|---|---|
| `attribute_01` | Min datum | Text | Lower bound |
| `attribute_02` | Max datum | Text | Upper bound (hidden when the checkbox is on) |
| `attribute_03` | Max datum = huidige datum | Checkbox | Pins the upper bound to the current month |

`Min datum` and `Max datum` accept **either** the name of a page item **or** a
literal date. Resolution tries the item first and falls back to treating the
value as literal text.

Accepted bound formats: `YYYY-MM-DD`, `DD.MM.YYYY`, `DD/MM/YYYY`. Anything else
renders a `t-Alert--danger` block **instead of the item** — a misconfigured
bound fails loudly rather than silently widening the range. The plugin is strict
in what it writes (always `YYYY-MM-DD`) and lenient in what it accepts.

The day component of a bound is ignored: `2026-12-31` and `2026-12-01` produce
the same bound.

Defaults when a bound is absent: min `1950-01-01`, max `sysdate + 120 months`.

`attribute_03` wins over `attribute_02` on both the server and the client.
Setting both is not an error.

**If you point a bound at a page item, that item must actually be rendered on
the page** (hidden is fine). The client re-reads the bounds from the DOM, so a
Computation without a rendered item satisfies the server and then silently
diverges from the client.

### Cascading bounds

The generated JavaScript does not receive the resolved bounds as literals — it
receives the *attribute values* and re-reads them client-side on every
initialisation. That is what makes cascading work: a Dynamic Action can change
`P10_MIN_DATUM`, refresh the picker, and the picker recomputes its own bounds
without a page reload.

To wire it up: a DA on the bound item, **Change -> Refresh**, targeting the
month picker item.

---

## How it works

Three parts, registered as one plugin:

- **Render procedure** `render_month_picker` — emits the HTML, resolves min/max
  server-side, and injects the init JavaScript via
  `apex_javascript.add_onload_code` (only when the item is not readonly).
- **JavaScript** — builds and manages the dropdown, and registers the item with
  `apex.item.create` so `apex.item(...).setValue()` updates both inputs.
- **CSS** — dropdown styling, also injected into the parent document when the
  item sits inside an iframe.

### Two inputs

```html
<input type="hidden" id="P10_MAAND">      <!-- the real item; 2026-03-01 -->
<input id="P10_MAAND_DISPLAY" readonly>   <!-- what the user sees; "Maart 2026" -->
```

The `_DISPLAY` suffix is load-bearing — the JavaScript derives it as
`itemId + '_DISPLAY'`. Do not rename it.

### The dropdown is a portal

The dropdown is **not** a child of the item wrapper. It is appended to
`document.body` (or `parent.document.body`) and positioned absolutely from the
display input's `getBoundingClientRect()` plus scroll offsets, to escape
`overflow: hidden` on APEX regions and form containers.

Consequences: scroll and resize listeners have to reposition it, and
click-outside detection lives at document level. Both are namespaced
`.monthPicker_<itemId>` so `destroy()` can detach them cleanly.

### Escaping the modal iframe

APEX modal dialog pages run in an `<iframe>`, and **no z-index escapes an iframe
boundary** — that was tested and confirmed. Inside an iframe the plugin appends
the dropdown to `parent.document.body`, injects its CSS into the parent `<head>`
(guarded by `#monthPickerPortalCSS` so multiple instances do not duplicate it),
finds the iframe element by matching `contentWindow === window` to add its
offset, and binds listeners on **both** documents.

> General rule this exposes: code running in a modal page that touches the modal
> chrome must use `parent.$()`, not `$()`. The browser console defaults to the
> *top* frame, so this class of bug "works in the console" and fails in the
> Dynamic Action.

### Debugging

The render procedure logs richly through `apex_debug.message` under the prefix
`Month Picker Plugin: `. Run the page in debug mode and filter on that string to
see the raw attributes, the resolved item values, the parsed bounds and the full
generated JavaScript.

The client logs `Reading page items: min=... max=...` and `Calculated dynamic
values: ...`. If server and client disagree, those two lines show it.

### Deliberate behaviour — do not "fix" these

- **Changing the year clears the selection.** Every year change unconditionally
  clears `selectedMonth`, drops `.selected` from all month buttons and empties
  both inputs. There is no value until the user picks a month in the new year.
  Before this, a stale date from the old year was handed downstream.
- **A month click sets the value exactly once**, through `setValue`; APEX fires
  the change event. Earlier code set it three ways, so a DA on *Change* could
  fire twice for one click.

---

## Known limitations

- **Bound logic is implemented twice** — once in PL/SQL, once in generated
  JavaScript — with independently coded defaults and parsers. Any change to a
  format or a default has to be made in both. This is the most likely source of
  future bugs. Worse: the server-side computed years and months are never passed
  to the client, so the two implementations can drift apart without anything
  failing. The server-side values exist only to raise the error block.
- **`l_js_code` is `varchar2(4000)`.** The generated JavaScript is already
  sizeable. Adding much more inline will overflow it silently at runtime. Move
  logic into `month_picker_v4.js` and pass a small config object instead.
- **`l_error_message` is a procedure-level variable** mutated by the nested
  `parse_plugin_date` function. It works, but the caller must check it
  immediately after every call. Returning a record would be sturdier.
- **No validation function.** Out-of-range values can only be produced by
  tampering with the hidden input, and there is no server-side re-check on
  submit. Add a validation if an instance becomes security-relevant rather than
  only UX-relevant.
- **`getPopupSelector` and modal behaviour are untested.** The item interface was
  tested on an ordinary page. The popup lookup happens in the own document,
  while in a modal the dropdown lives in the parent document. Test before using
  the plugin as an Interactive Grid column or in a modal dialog.
- **There is no way to clear the value from the UI.** No clear button; clearing
  happens only via a year change or programmatically. A screen where "no month"
  is a valid choice needs one.
- **Dutch is hardcoded.** Month names sit in the JavaScript defaults and
  `NLS_DATE_LANGUAGE = DUTCH` is hardcoded in the render procedure. Fine for
  current use, blocking for a multilingual application.
- **No overflow hacks in the CSS.** The stylesheet once carried broad
  `overflow: visible !important` rules on `.t-Form-inputContainer`,
  `.t-Region-body`, `.apex-item-wrapper` and friends, which broke the **Select
  Many** page item. Since the dropdown portals to the body, those overrides are
  unnecessary. **Do not reintroduce unscoped overflow rules.** If the dropdown
  gets clipped, the cause is portal positioning or the iframe boundary, not
  container overflow.

---

## Finding installations

```sql
-- Which applications have the plugin registered
select application_id, application_name, display_name, plugin_type,
       name as internal_name
  from apex_appl_plugins
 where plugin_type = 'Item Type'          -- mixed case, NOT uppercase
   and upper(display_name) like '%MONTH%PICKER%'
 order by application_id;

-- Which page items actually use it
select i.application_id, i.page_id, i.item_name, i.display_as
  from apex_application_page_items i
 where i.display_as_code like 'PLUGIN%'   -- APEX prefixes plugin item types
   and upper(i.display_as) like '%MONTH%PICKER%'
 order by i.application_id, i.page_id;
```

Both filters are non-obvious: `plugin_type` is stored as `'Item Type'` in mixed
case, and `display_as_code` comes back as `PLUGIN_MONTH_PICKER`.

---

## History

| Date | Change |
|---|---|
| Jul 2025 | First build. Attributes reworked from plain years to date bounds referencing page items; value contract fixed on the 1st of the month. |
| Jul 2025 | Render corrected from **function** to **procedure** with `p_result in out nocopy` — APEX requires that signature. |
| Aug 2025 | Bounds re-read dynamically on `apexrefresh`; instance tracking and `destroy()`. |
| Aug 2025 | Fixed the mismatch between the year dropdown and internal state, and the greying out of months in narrow ranges. |
| Apr 2026 | Year change now clears the selection (stale-date bug); iframe escape via a portal to the parent document; CSS selectors scoped with `:has()` to stop interference with Select Many. |
| Sep 2026 | Value format changed to `YYYY-MM-DD`; `attribute_03` implemented; literal dates allowed as bounds; removed a duplicate `maxItemVal` block that referenced an undeclared `maxItemId`; `parseDate` uses the local `Date` constructor. |
| Oct 2026 | Item interface via `apex.item.create` (`getValue`, `setValue`, `displayValueFor`, `getPopupSelector`, `setFocusTo`); the triple value assignment on month click cleaned up; change handler on the hidden input removed. |

Full reasoning for each change is in
[`month_picker_overdracht_NL.md`](month_picker_overdracht_NL.md).

---

## Contributing

### One-time setup

```
git config core.hooksPath hooks
```

This enables `hooks/pre-commit`, which **refuses the commit** if a staged APEX
export still carries its originating-environment metadata. A fresh export from
APEX regenerates the workspace id, application id and name, id offset, parsing
schema, exporting user, export timestamp and instance id *every time*, and this
repository is public — so the guard is not optional. Git does not ship
`.git/hooks` with a clone, which is why the hook is tracked under `hooks/` and
needs that one config line.

When it fires, it tells you exactly which lines tripped it. The fix:

```
tools/sanitize-apex-export.sh item_type_plugin_month_picker_v4.sql
git add item_type_plugin_month_picker_v4.sql
```

The sanitiser rewrites the four `p_default_*` values to placeholders and
rebuilds the comment header. It is idempotent, leaves the plugin payload
byte-identical, and says `already clean` when there is nothing to do. Run it
straight after every re-export and the hook will never bother you.

`git commit --no-verify` overrides the hook. On a public repo, be sure.

### Working on the plugin

- Change `source/`, then re-export the plugin from APEX and commit both. The
  export is the artefact that gets installed; `source/` is what gets reviewed.
- If you touch the value format, four places must move together:
  `l_hidden_value` in the render procedure, and `parseCurrentValue`, the
  month-click handler and `displayValueFor` in the JavaScript.
  `parseCurrentValue` is the quiet one — the picker will still write correctly
  but stop recognising its own value on re-initialisation.
- If you touch the year selection, retest with a range inside a single year
  (min `2024-11-01`, max `2024-12-01`). That combination has broken before.
- Do not use `new Date(dateStr)` for `YYYY-MM-DD` — it parses as UTC and shifts
  a day in our timezone relative to the other parse branches.
