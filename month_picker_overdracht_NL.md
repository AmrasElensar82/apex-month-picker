# Month Picker Plugin — Overdrachtsdocument

**Component:** Custom Oracle APEX Item Type plugin
**Interne naam:** `MONTH_PICKER` (verschijnt als `PLUGIN_MONTH_PICKER` in de APEX-metadata)
**Renderprocedure:** `render_month_picker`
**Status:** In productie
**Laatste grote herwerking:** oktober 2026 (item-interface via `apex.item.create`)
**Documentdatum:** oktober 2026
**Laatste documentrevisie:** november 2026 — afgeronde punten uit 9 en 3.2
bijgewerkt, bestandsnamen en attribuutprompts gelijkgetrokken met de plugin

---

## 1. Waarvoor dit bestaat

Een datumkiezer die alleen **maand en jaar** selecteert, geen dag. De gebruiker
ziet `Maart 2026`; het item geeft `2026-03-01` door. De plugin bestaat omdat de
native APEX-datumkiezer een dag afdwingt, en dat is verkeerd voor
rapportageperiodes, geldigheidsmaanden van prijzen en vergelijkbare data op
maandniveau.

De interface is volledig Nederlands: maandnamen, de placeholder
`Selecteer maand`, en de foutmeldingen.

---

## 2. Architectuur

Drie onderdelen, samen geregistreerd als één plugin:

| Onderdeel | Bestand / locatie | Rol |
|---|---|---|
| Renderprocedure | `render_month_picker` (PL/SQL) | Zet de HTML neer, bepaalt min/max server-side, injecteert de init-JS |
| JavaScript | `month_picker_v4.js` (pluginbestand) | `initMonthPicker(itemId, options)` — bouwt en beheert de dropdown |
| CSS | `month_picker_v4.css` (pluginbestand) | Opmaak van de dropdown; wordt ook in het bovenliggende document geïnjecteerd bij een iframe |

Beide bestanden moeten in **File URLs** van de plugin staan, zodat APEX ze laadt
op elke pagina met het item. Ontbreekt de JS-verwijzing, dan krijg je
`initMonthPicker is not defined` bij het laden. Dat was de eerste faalmodus toen
dit gebouwd werd.

De plugin bevat daarnaast `month_picker_v4.min.js` en `month_picker_v4.min.css`.
Die zijn actueel — ze bevatten de item-interface van oktober 2026 — maar de
*File URLs* verwijzen naar de onverkleinde bestanden, dus de min-varianten
worden niet geladen. Wijzig je de bronbestanden, minify dan mee of laat de
min-varianten weg; een halve minify is erger dan geen.

### 2.1 Twee inputs

De plugin rendert **twee** inputs binnen `.month-picker-wrapper`:

```
<input type="hidden" id="P10_MAAND">          ← het echte item; waarde 2026-03-01
<input id="P10_MAAND_DISPLAY" readonly>       ← wat de gebruiker ziet; "Maart 2026"
```

Alles stroomafwaarts (`:P10_MAAND`, `apex.item('P10_MAAND').getValue()`) leest de
verborgen input. De suffix `_DISPLAY` is dragend: de JS leidt hem af als
`itemId + '_DISPLAY'`. Niet hernoemen.

Sinds oktober 2026 registreert de plugin een item-interface, zodat
`apex.item(...).setValue()` beide inputs bijwerkt. Zet een waarde dus altijd via
`apex.item`, nooit met `$('#P10_MAAND').val()`: dat laatste raakt het zichtbare
veld niet en laat het scherm achter op de oude maand. Zie 5.6.

### 2.2 Het waardecontract

- **Opgeslagen en doorgegeven formaat:** `YYYY-MM-DD`, altijd met dag `01`.
- **Weergegeven formaat:** `fmMonth YYYY` met `NLS_DATE_LANGUAGE=DUTCH`, initcap.

Het formaat is in september 2026 gewijzigd van `DD.MM.YYYY` naar `YYYY-MM-DD`.
De reden is niet esthetisch: `YYYY-MM-DD` sorteert correct als string. Overal
waar deze waarde als tekst door JavaScript, een AJAX-callback of een export
gaat, is dat het verschil tussen werkt en werkt-meestal.

Bij het renderen wordt de waarde altijd opnieuw weggeschreven in het actuele
formaat, ongeacht in welke notatie ze binnenkwam. Oude sessiewaarden in de
punt-notatie genezen dus vanzelf bij de eerste paginaopbouw.

Omdat de waarde altijd de eerste van de maand is, blijven bereikqueries
eenvoudig:

```sql
where datum_kolom >= to_date(:P10_MAAND, 'YYYY-MM-DD')
  and datum_kolom <  add_months(to_date(:P10_MAAND, 'YYYY-MM-DD'), 1)
```

Let op: het item is een **string** in session state, geen `DATE`. Converteer
altijd expliciet met een masker. Schrijf nooit `where datum_kolom >= :P10_MAAND`
en laat Oracle impliciet converteren — dat leunt op `NLS_DATE_FORMAT` en dat
verschilt tussen SQL Developer, ORDS en een batchjob.

**Aanbevolen patroon.** Zet het masker niet in elke query en elk pageproces
opnieuw, maar in één functie in een applicatiepackage:

```sql
-- Waardeformaat van de monthpicker-plugin. Enige plek in de applicatie
-- die dit kent.
c_monthpicker_masker CONSTANT VARCHAR2(20 CHAR) := 'YYYY-MM-DD';

-- TRUNC maakt de dagcomponent irrelevant, zodat dit blijft werken als de
-- plugin ooit iets anders dan de 1e teruggeeft.
FUNCTION maand_start (p_waarde IN VARCHAR2) RETURN DATE IS
BEGIN
  RETURN TRUNC(TO_DATE(p_waarde, c_monthpicker_masker), 'MM');
END maand_start;
```

Wijzigt het formaat van de plugin ooit opnieuw, dan wijzigt er in de applicatie
één regel. Zonder zo'n functie heb je het masker typisch op drie plaatsen staan
— de rapportquery, het opslagproces en de kolomkoppen — en breekt er bij een
wijziging één zichtbaar en twee stil.

Voeg er meteen een `aantal_dagen(p_maand_start)` aan toe als je met dagen per
maand werkt. Dan hoef je het aantal dagen niet in een page item bij te houden,
en kan het niet uit de pas lopen met de gekozen maand.

---

## 3. Plugin-attributen

De labels hieronder zijn de prompts zoals ze in Page Designer staan.

| Attr | Prompt in Page Designer | Attribuuttype | Betekenis |
|---|---|---|---|
| `attribute_01` | Min datum | Text | Ondergrens — page item of letterlijke datum |
| `attribute_02` | Max datum | Text | Bovengrens — page item of letterlijke datum; verborgen als de checkbox aanstaat |
| `attribute_03` | Max datum = huidige datum | Checkbox | Pint de bovengrens op de huidige maand |

`attribute_01` en `attribute_02` aanvaarden **twee vormen**: de naam van een
page item, of een letterlijke datum als tekst. De resolutie probeert eerst het
item en valt terug op de tekst:

```sql
l_min_date := coalesce(v(p_item.attribute_01), p_item.attribute_01);
```

```js
var itm = apex.item(minAttr);
if (itm && itm.node) { minItemVal = itm.getValue() || "..."; }
else                 { minItemVal = minAttr; }   // behandel als statische tekst
```

Verwijs je naar een page item, dan **moet dat item op de pagina gerenderd zijn**
(hidden mag). Een Computation zonder gerenderd item voldoet aan de serverkant,
maar de client valt dan terug op zijn default en server en client lopen
stilzwijgend uiteen.

`attribute_03` wint van `attribute_02` aan beide kanten. Beide instellen is geen
fout; de checkbox heeft consistent voorrang.

### 3.1 Aanvaarde formaten voor de grenzen

De parser (`parse_plugin_date`, en zijn JS-tweelingbroer `parseDate`) aanvaardt:

- `YYYY-MM-DD`
- `DD.MM.YYYY`
- `DD/MM/YYYY`

Iets anders rendert een `t-Alert--danger` blok **in plaats van het item** en
keert vroegtijdig terug. Dat is opzet: een verkeerd geconfigureerde grens faalt
zichtbaar in plaats van het bereik stil op te rekken.

Die soepelheid is bewust behouden na de formaatwijziging. De plugin is streng in
wat hij **uitschrijft** (altijd `YYYY-MM-DD`) en soepel in wat hij
**aanvaardt** — een ontwikkelaar die `31/12/2030` in een attribuut typt, hoort
gewoon geholpen te worden.

De beginwaarde (`p_param.value`) gaat door een **tweede, aparte** parser met een
andere lijst: die aanvaardt `YYYY-MM-DD`, `DD.MM.YYYY` en `YYYY-MM`, maar
**niet** `DD/MM/YYYY`. Onparseerbaar levert daar stil `null` op, geen
foutmelding — zie 4, stap 1. Zie ook punt 9.

### 3.2 Defaults als een grens ontbreekt

| | Server (PL/SQL) | Client (JS) |
|---|---|---|
| Min | `1950-01-01` | `minYear: 1950` |
| Max | `sysdate + 120 maanden` | `nu + 10 jaar` |

Deze zijn gelijkwaardig maar onafhankelijk berekend. Wijzig je er één, wijzig
dan de andere mee. Zie punt 9: dat de twee implementaties naast elkaar bestaan
blijft het risico, ook nu de waarden wél overeenkomen.

### 3.3 De dagcomponent wordt genegeerd

Beide kanten halen alleen jaar en maand eruit:

- PL/SQL: `to_number(to_char(l_parsed_max, 'MM'))`
- JS: `maxDate.getMonth() + 1`

`2026-12-31` en `2026-12-01` leveren dus identieke grenzen op. Steek geen moeite
in `last_day()` of normaliseren naar de eerste van de maand voor de grensitems.

---

## 4. De renderprocedure stap voor stap

Volgorde van bewerkingen in `render_month_picker`:

1. **De binnenkomende waarde parsen** (`p_param.value`) naar een datum; daaruit
   `l_value` (Nederlandse weergave) en `l_hidden_value` (`YYYY-MM-DD`) afleiden.
   Onparseerbaar → beide leeg, geen foutmelding.
2. **CSS-classes opbouwen**, met een aftakking op
   `p_param.is_readonly or p_param.is_printer_friendly`.
3. **Min en max bepalen** via `v()` op de attributen, met terugval op de
   letterlijke tekst en daarna op de defaults.
4. **De grenzen parsen.** Bij falen het alertblok tonen en `return` — het item
   wordt dan helemaal niet gerenderd.
5. **De HTML wegschrijven.** In readonly-modus een vlakke display-only input met
   `pointer-events: none` en zonder ARIA-interactieattributen. Interactief de
   `t-Form-itemWrapper`-structuur met de kalenderknop en `aria-haspopup="dialog"`.
6. **De init-JS wegschrijven** via `apex_javascript.add_onload_code`, maar
   **alleen** als het item niet readonly is.

### 4.1 Waarom de JS de page items opnieuw uitleest

De gegenereerde JS krijgt de opgeloste grenzen niet als letterlijke waarden mee.
Hij krijgt de *attribuutwaarden* en leest ze client-side opnieuw uit binnen
`initPicker()`. Dat is wat cascaderen mogelijk maakt: een Dynamic Action kan
`P10_MIN_DATUM` wijzigen, de picker verversen, en die herberekent zijn eigen
grenzen zonder paginaherlaad.

Gevolg dat je moet kennen: `l_min_year`, `l_max_year`, `l_min_month` en
`l_max_month` worden server-side wél berekend maar **nergens aan de JS
doorgegeven**. Ze dienen alleen om het foutblok te kunnen tonen bij een
onparseerbare grens. Zie ook punt 9.

### 4.2 De refresh-levenscyclus

```
initPicker()                          ← draait één keer bij paginaopbouw
  ↓
$('#ITEM').on('apexrefresh', ...)     ← draait initPicker() na 50 ms opnieuw
  ↓
destroy() bestaande instantie → items opnieuw lezen → grenzen herberekenen
                              → initMonthPicker()
```

Instanties worden bijgehouden in `window.monthPickerInstances[itemId]`. De
`setTimeout(initPicker, 50)` is een bewuste vertraging zodat de ververste DOM
tot rust is gekomen voor de herinitialisatie.

Wil je dat een picker reageert op gewijzigde grenzen: een DA op het grensitem,
*Change* → *Refresh* → doel is het monthpicker-item.

### 4.3 Debuggen

De procedure is rijkelijk voorzien van `apex_debug.message` onder de prefix
`Month Picker Plugin: `. Draai de pagina in debugmodus en filter op die tekst om
de ruwe attributen, de opgeloste itemwaarden, de geparste grenzen en de volledige
gegenereerde JS te zien.

De JS logt naar de console: `Reading page items: min=… max=…` en
`Calculated dynamic values: minYear=… maxYear=… minMonth=… maxMonth=…`. Als
server en client van mening verschillen, zie je dat op die twee regels.

---

## 5. De JavaScript stap voor stap

`initMonthPicker(itemId, options)` aanvaardt `minYear`, `maxYear`, `minMonth`,
`maxMonth`, en vult de Nederlandse maandnamen zelf aan.

### 5.1 De portal-architectuur

De dropdown is **geen** kind van de item-wrapper. Hij wordt aan `document.body`
gehangen (of `parent.document.body`, zie hieronder) en absoluut gepositioneerd
met `getBoundingClientRect()` op de `_DISPLAY`-input plus de scroll-offsets. Dat
is gedaan om te ontsnappen aan `overflow: hidden` op APEX-regio's en
formuliercontainers.

Gevolg: scroll- en resize-listeners moeten de dropdown herpositioneren, en
klik-buiten-detectie moet op documentniveau hangen. Beide zijn genamespaced als
`.monthPicker_<itemId>`, zodat `destroy()` ze netjes kan losmaken.

### 5.2 Ontsnappen aan het iframe (de modal-fix)

**Modale dialoogpagina's in APEX draaien in een `<iframe>`.** Geen enkele
z-indexwaarde ontsnapt aan een iframe-grens — dat is getest en bevestigd. De
portal-z-index naar 110000 brengen veranderde niets.

De gekozen oplossing:

```js
var isInIframe = (function() {
    try { return window.self !== window.top; } catch (e) { return true; }
})();
var targetDoc = isInIframe ? parent.document : document;
```

In een iframe:

- wordt de dropdown aan `parent.document.body` gehangen;
- wordt de benodigde CSS in de `<head>` van het bovenliggende document
  geïnjecteerd, bewaakt door `getElementById('monthPickerPortalCSS')` zodat
  meerdere instanties hem niet dubbel toevoegen (het bovenliggende document
  heeft de plugin-CSS niet geladen);
- zoekt de positionering het iframe-element in het bovenliggende document door
  te matchen op `contentWindow === window`, en telt daarna diens
  `getBoundingClientRect()`-offset op bij de lokale coördinaten van de input;
- hangen klik-buiten- en scroll/resize-listeners op **beide** documenten.

> **Algemene regel die hier blootgelegd wordt:** code die in een modale pagina
> draait en iets met de modal-chrome moet doen (titelbalk, sluitknop, afmetingen
> van de dialoog) moet `parent.$()` gebruiken, niet `$()`. De console van de
> browser staat standaard op de *bovenste* frame, dus zo'n fout "werkt in de
> console" en faalt in de Dynamic Action. Dat onderscheid heeft ons meer dan
> eens gebeten.

### 5.3 Grenzen afdwingen

`updateMonthAvailability(year)` zet maandknoppen buiten het bereik op disabled:

```js
if (year === settings.minYear && month + 1 < settings.minMonth) → disabled
if (year === settings.maxYear && month + 1 > settings.maxMonth) → disabled
```

Een hulpfunctie `isValidYearMonth(year, month)` centraliseert dezelfde logica
voor de andere aanroepplekken.

**Historische bug die je moet kennen (opgelost aug 2025):** bij een smal bereik
zoals min `2024-11-01` / max `2024-12-01` toonde de jaar-`<select>` correct
alleen 2024, maar bleef de interne `selectedYear` op 2025 staan en gaf het item
een datum in 2025 door. De oplossing voegde grenscontrole toe in
`parseCurrentValue()`, een expliciete `$yearSelect.val(selectedYear)` na het
opbouwen van de dropdown om UI en interne staat gelijk te zetten, en
grensvalidatie in de change-handler. Kom je aan de jaarselectie, hertest dan met
een bereik binnen één jaar.

### 5.4 Wissen bij jaarwissel

**Opgelost april 2026.** Voorheen: kies een maand, wijzig dan het jaar → de
maand bleef gemarkeerd en er werd een verouderde datum doorgegeven. Nu wist elke
jaarwissel onvoorwaardelijk `selectedMonth`, verwijdert `.selected` van alle
maandknoppen, en maakt zowel de verborgen als de zichtbare input leeg. Er
bestaat geen waarde tot de gebruiker een maand in het nieuwe jaar kiest.

Dit is bedoeld gedrag, geen bug. Niet "terugrepareren".

### 5.5 Formaatafhandeling in de JS

Twee plekken kennen het waardeformaat:

```js
// parseCurrentValue — leest de verborgen input
var parts = $input.val().split('-');
selectedYear  = parseInt(parts[0], 10);
selectedMonth = parseInt(parts[1], 10) - 1;

// bij een maandklik — schrijft de verborgen input
var hiddenValue = selectedYear + '-' + monthStr + '-01';
```

Sinds oktober 2026 kent `displayValueFor` het formaat als derde plek in de JS;
die bouwt de Nederlandse weergave op uit dezelfde drie delen.

Deze moeten altijd bij elkaar passen. Wijzigt het formaat ooit opnieuw, dan zijn
dit samen met `l_hidden_value` in de renderprocedure de vier plaatsen die mee
moeten. `parseCurrentValue` is daarbij de stille: de picker schrijft dan nog
correct weg maar herkent zijn eigen waarde niet meer bij een herinitialisatie.

`parseDate` (voor de grenzen) gebruikt voor alle drie de formaten de lokale
`Date`-constructor met losse jaar-, maand- en dagargumenten. Gebruik **niet**
`new Date(dateStr)` voor `YYYY-MM-DD` — die parst als UTC en schuift in onze
tijdzone een dag op ten opzichte van de andere twee takken.

### 5.6 De item-interface (`apex.item.create`)

**Toegevoegd oktober 2026.** Onderaan `initMonthPicker` registreert de plugin
zich bij APEX als een echt item:

```js
apex.item.create(itemId, {
    item_type: 'MONTH_PICKER',
    getValue:          function ()       { return $input.val(); },
    setValue:          function (pValue) { $input.val(pValue || ''); handleValueChange(); },
    displayValueFor:   function (pValue) { /* "September 2026" uit YYYY-MM-DD */ },
    getPopupSelector:  function ()       { return '.month-picker-dropdown'; },
    setFocusTo:        $display
});
```

**Waarom dit nodig was.** Zonder registratie behandelt APEX de verborgen input
als een gewoon tekstveld. De plugin hing zijn displaylogica aan het
change-event van die input, en dat werkt alleen zolang iedereen het event ook
laat vuren. Bij

```js
apex.item("P7_MAAND").setValue(waarde, null, true);
```

onderdrukt het derde argument juist dat event. De waarde klopte dan wel, maar
het zichtbare veld bleef op de vorige maand staan. Dat kwam aan het licht in een
consumerende applicatie, waar een geannuleerde maandwissel de picker moet
terugzetten zonder de dynamic action opnieuw te triggeren.

**Wat de callbacks doen.** De documentatie van `apex.item` is hier expliciet:
ook wanneer je `setValue` zelf definieert, roept APEX daarna de
standaardafhandeling aan en vuurt het change-event volgens
`pSuppressChangeEvent`. Die parameter krijg je enkel ter informatie mee en kan
genegeerd worden. Jouw implementatie zet dus alleen de waarde en het display.

`getPopupSelector` is er voor het geval de plugin ooit als IG-kolom gebruikt
wordt: elk plugin-itemtype met een popup hoort op te geven waar die popup staat,
zodat de regio de focus kan coördineren. `setFocusTo` wijst naar het zichtbare
veld; zonder die aanwijzing zou de focus naar de verborgen input gaan.

**Gevolgen elders in de plugin.** Twee dingen zijn tegelijk opgeruimd:

- De **maandklik** deed de waarde drie keer zetten:
  `$input.val(...).trigger('change')`, dan `$display.val(...)`, dan
  `apex.item(itemId).setValue(...)` plus een `refresh()`. Daardoor kon een
  dynamic action op *Change* twee keer vuren bij één maandkeuze. Nu is het één
  `setValue`, en APEX vuurt het event.
- De **change-handler op `$input`** is verwijderd. Die was de omweg die
  `apex.item.create` nu overbodig maakt. De `apexafterrefresh`-handler blijft
  wel staan.

De jaarwissel maakt het item ook via `setValue('')` leeg in plaats van met een
stille `$input.val('')`, zodat een dynamic action op *Change* ook dat geval
meekrijgt.

---

## 6. CSS

Belangrijke classes: `.month-picker-wrapper`, `.month-picker-input`,
`.month-picker-dropdown` (met de modifiers `.portal`, `.opens-upward`,
`.closing`), `.month-picker-months` (grid van 3 kolommen, 2 onder 480px),
`.month-picker-month` (met `.selected`, `.disabled`).

**Waarschuwing over scoping.** De stylesheet droeg ooit brede
`overflow: visible !important`-regels op `.t-Form-inputContainer`,
`.t-Region-body`, `.apex-item-wrapper`, `.ui-dialog-content` en soortgelijke.
Die braken het **Select Many** page item, dat dezelfde selectors gebruikt.

Omdat de dropdown naar de body portaleert, zijn de meeste overflow-overrides
helemaal niet meer nodig. **Voeg geen ongescopede overflow-regels opnieuw toe.**
Wordt de dropdown afgeknipt, dan ligt de oorzaak bij de portal-positionering of
de iframe-grens, niet bij container-overflow.

---

## 7. Recente wijzigingen

### 7.1 September 2026

| Wijziging | Gevolg |
|---|---|
| Waardeformaat van `DD.MM.YYYY` naar `YYYY-MM-DD` | Zie 2.2. Alle consumerende applicaties moeten hun maskers nakijken. |
| `attribute_03` (Max datum = huidige datum) geïmplementeerd | Was eerder ontworpen maar niet gebouwd. Zie 3. |
| Letterlijke datums toegestaan in `attribute_01` en `attribute_02` | Een page item per instantie is niet langer verplicht. Zie 3. |
| Dubbel `maxItemVal`-blok verwijderd | Het tweede blok verwees naar een niet-gedeclareerde `maxItemId`. Zolang `attribute_03` aanstond viel dat niet op; met een max-item zou het een `ReferenceError` gegooid hebben en initialiseerde de picker helemaal niet. |
| `parseDate` gebruikt de lokale constructor voor `YYYY-MM-DD` | Zie 5.5. |

### 7.2 Oktober 2026

| Wijziging | Gevolg |
|---|---|
| Item-interface geregistreerd met `apex.item.create` | `setValue` werkt nu het zichtbare veld bij, ook met onderdrukt change-event. Zie 5.6. |
| Drievoudige waardetoekenning bij de maandklik vervangen door één `setValue` | Een dynamic action op *Change* vuurt niet langer twee keer bij één maandkeuze. |
| Change-handler op de verborgen input verwijderd | Overbodig geworden; `setValue` doet dit nu. |
| Jaarwissel maakt leeg via `setValue('')` | Een dynamic action op *Change* merkt nu ook dat het item leeggemaakt is. |

---

## 8. Installaties terugvinden

Welke applicaties de plugin geregistreerd hebben:

```sql
select application_id,
       application_name,
       display_name,
       plugin_type,
       name as internal_name
  from apex_appl_plugins
 where plugin_type = 'Item Type'          -- gemengde kapitalisatie, NIET uppercase
   and upper(display_name) like '%MONTH%PICKER%'
 order by application_id;
```

Welke page items hem werkelijk gebruiken:

```sql
select i.application_id,
       i.page_id,
       i.item_name,
       i.display_as
  from apex_application_page_items i
 where i.display_as_code like 'PLUGIN%'   -- APEX prefixt plugin item types met PLUGIN_
   and upper(i.display_as) like '%MONTH%PICKER%'
 order by i.application_id, i.page_id;
```

Beide filters zijn niet vanzelfsprekend en zijn met vallen en opstaan gevonden:
`plugin_type` staat opgeslagen als `'Item Type'` in gemengde kapitalisatie, en
`display_as_code` komt terug als `PLUGIN_MONTH_PICKER`. Die laatste is puur
metadata en heeft geen effect tijdens het uitvoeren.

---

## 9. Openstaande punten en risico's

**De punt-notatie in de min/max-keten is weg (afgerond).** Dit punt stond hier
eerder als openstaand: vijf plekken in de renderprocedure zouden nog
`DD.MM.YYYY` uitschrijven. Dat is niet meer zo — `l_max_date` (beide takken),
`minItemVal` (beide plekken) en `maxItemVal` (beide takken) produceren nu alle
`YYYY-MM-DD`. De punt-notatie komt in de renderprocedure alleen nog voor waar
ze hoort, namelijk aan de *invoer*kant: in `parse_plugin_date` (de grenzen), in
de parser van de beginwaarde `p_param.value` — dat is wat oude sessiewaarden
laat genezen, zie 2.2 — en in de helpteksten van de attributen. Streng in wat
hij uitschrijft, soepel in wat hij aanvaardt; zie 3.1.

Let op de asymmetrie tussen die twee parsers: `parse_plugin_date` aanvaardt
`YYYY-MM-DD`, `DD.MM.YYYY` en `DD/MM/YYYY`, de parser van de beginwaarde
aanvaardt `YYYY-MM-DD`, `DD.MM.YYYY` en `YYYY-MM` — dus géén `DD/MM/YYYY`. Dat
is nooit een probleem geweest omdat de plugin zijn eigen waarde altijd in
`YYYY-MM-DD` wegschrijft, maar zet je met de hand een waarde in session state,
dan is dat het formaat dat stil op `null` uitkomt.

**Dubbele grensbepaling.** De min/max-logica bestaat twee keer — één keer in
PL/SQL, één keer in gegenereerde JS — met onafhankelijk gecodeerde defaults en
parsers. Elke wijziging aan formaat of default moet op beide plekken. Dit is de
meest waarschijnlijke bron van toekomstige bugs. Verzwarend: de server-side
berekende jaren en maanden worden helemaal niet aan de client doorgegeven, dus
de twee implementaties kunnen uiteenlopen zonder dat iets faalt.

**`l_js_code` is `varchar2(4000)`.** De gegenereerde JS is al fors en is met
`attribute_03` verder gegroeid. Nog veel meer inline toevoegen doet hem
stilzwijgend overlopen tijdens het uitvoeren. Verplaats bij een volgende
uitbreiding de logica naar `month_picker_v4.js` en geef een klein configuratie-
object door in plaats van code.

**`l_error_message` is een procedureniveau-variabele** die door de geneste
functie `parse_plugin_date` gemuteerd wordt. Het werkt, maar het is broos: de
aanroeper moet hem onmiddellijk na elke aanroep controleren. Overweeg een record
terug te geven als dit gebied ooit herwerkt wordt.

**Geen validatiefunctie op de plugin.** Waarden buiten het bereik kunnen alleen
ingegeven worden door de verborgen input te manipuleren; er is geen
server-side hercontrole bij submit. Voeg een validatie toe als een instantie
beveiligingsrelevant wordt in plaats van alleen UX-relevant.

**`getPopupSelector` en het gedrag in een modal zijn niet getest.** De
item-interface is in een consumerende applicatie getest op een gewone pagina.
Het zoeken van de popup gebeurt in het eigen document, terwijl de dropdown in
een modal in het bovenliggende document hangt (zie 5.2). Gebruik je de plugin
als IG-kolom of in een modale dialoog, test dat dan eerst.

**Er is geen manier om de waarde via de UI leeg te maken.** De dropdown heeft
geen wis-knop; leegmaken kan alleen via een jaarwissel of programmatisch. Voor
een scherm waar "geen maand" een geldige keuze is, moet dat erbij.

**Nederlands zit hardcoded.** De maandnamen staan in de JS-defaults,
`NLS_DATE_LANGUAGE=DUTCH` staat hardcoded in de render. Prima voor het huidige
gebruik, blokkerend voor een meertalige applicatie.

---

## 10. Versiegeschiedenis

| Datum | Wijziging |
|---|---|
| jul 2025 | Eerste bouw. Attributen herwerkt van jaartallen naar datumgrenzen met verwijzingen naar page items; waardecontract vastgelegd op de eerste van de maand |
| jul 2025 | Render gecorrigeerd van **functie** naar **procedure** met `p_result IN OUT NOCOPY` — APEX vereist die signatuur |
| aug 2025 | Grenzen worden dynamisch opnieuw gelezen bij `apexrefresh`; instantiebeheer en `destroy()` |
| aug 2025 | Mismatch tussen jaar-dropdown en interne staat opgelost, en het grijzen van maanden bij smalle bereiken |
| apr 2026 | Jaarwissel wist nu de selectie (verouderde-datumbug); ontsnappen aan het iframe via een portal naar het bovenliggende document; CSS-selectors gescopeerd met `:has()` om interferentie met Select Many te stoppen |
| okt 2026 | Item-interface via `apex.item.create` (`getValue`, `setValue`, `displayValueFor`, `getPopupSelector`, `setFocusTo`); drievoudige waardetoekenning bij de maandklik opgeruimd; change-handler op de verborgen input verwijderd |
| sep 2026 | Waardeformaat naar `YYYY-MM-DD`; `attribute_03` geïmplementeerd; letterlijke datums toegestaan als grens; dubbel `maxItemVal`-blok met ongedeclareerde `maxItemId` verwijderd; `parseDate` gebruikt de lokale constructor |
