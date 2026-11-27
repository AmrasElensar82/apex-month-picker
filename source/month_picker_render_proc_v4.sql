procedure render_month_picker (
    p_item   in apex_plugin.t_page_item,
    p_plugin in apex_plugin.t_plugin,
    p_param  in apex_plugin.t_item_render_param,
    p_result IN OUT NOCOPY apex_plugin.t_item_render_result
)
is
    c_plugin_prefix constant varchar2(50) := 'Month Picker Plugin: ';

    l_value         varchar2(100);
    l_hidden_value  varchar2(100);
    l_item_id       varchar2(100);
    l_js_code       varchar2(4000);
    l_css_classes   varchar2(500);
    l_min_year      number := 1950;
    l_max_year      number := to_number(to_char(sysdate, 'YYYY')) + 10;
    l_min_month     number := 1;
    l_max_month     number := 12;
    l_min_date      varchar2(100);
    l_max_date      varchar2(100);
    l_parsed_min    date;
    l_parsed_max    date;
    l_error_message varchar2(4000);

    function parse_plugin_date (
        p_string        in varchar2,
        p_item_name     in varchar2,
        p_context_label in varchar2 default 'Datum'
    ) return date is
        l_parsed date;
    begin
        apex_debug.message(c_plugin_prefix || 'Parsing date string "%s" for context "%s"', p_string, p_context_label);

        if regexp_like(p_string, '^\d{2}\.\d{2}\.\d{4}$') then
            l_parsed := to_date(p_string, 'DD.MM.YYYY');
        elsif regexp_like(p_string, '^\d{4}-\d{2}-\d{2}$') then
            l_parsed := to_date(p_string, 'YYYY-MM-DD');
        elsif regexp_like(p_string, '^\d{2}/\d{2}/\d{4}$') then
            l_parsed := to_date(p_string, 'DD/MM/YYYY');
        else
            l_error_message := 'Ongeldig formaat voor ' || lower(p_context_label) || ': ' || p_string ||
                               '. Gebruik DD.MM.YYYY, YYYY-MM-DD of DD/MM/YYYY.';
            apex_debug.error(c_plugin_prefix || 'Invalid format for %s: %s', p_context_label, p_string);
            return null;
        end if;

        apex_debug.message(c_plugin_prefix || 'Parsed %s as %s', p_context_label, to_char(l_parsed, 'YYYY-MM-DD'));
        return l_parsed;
    exception
        when others then
            l_error_message := 'Fout bij het parsen van ' || lower(p_context_label) || ': ' || p_string;
            apex_debug.error(c_plugin_prefix || 'Exception while parsing %s: %s', p_context_label, sqlerrm);
            return null;
    end parse_plugin_date;
begin
    apex_debug.message(c_plugin_prefix || 'Rendering for item: %s', p_item.name);
    apex_debug.message(c_plugin_prefix || 'attribute_01 (min date item): %s', p_item.attribute_01);
    apex_debug.message(c_plugin_prefix || 'attribute_02 (max date item): %s', p_item.attribute_02);

    declare
        l_date date;
    begin
        if p_param.value is not null then
            apex_debug.message(c_plugin_prefix || 'Initial value: %s', p_param.value);
            begin
                if regexp_like(p_param.value, '^\d{2}\.\d{2}\.\d{4}$') then
                    l_date := to_date(p_param.value, 'DD.MM.YYYY');
                elsif regexp_like(p_param.value, '^\d{4}-\d{2}-\d{2}$') then
                    l_date := to_date(p_param.value, 'YYYY-MM-DD');
                elsif regexp_like(p_param.value, '^\d{4}-\d{2}$') then
                    l_date := to_date(p_param.value || '-01', 'YYYY-MM-DD');
                else
                    l_date := null;
                end if;
            exception
                when others then
                    apex_debug.error(c_plugin_prefix || 'Error parsing initial value: %s', sqlerrm);
                    l_date := null;
            end;
        end if;

        if l_date is not null then
            l_value := initcap(trim(to_char(l_date, 'fmMonth YYYY', 'NLS_DATE_LANGUAGE=DUTCH')));
            l_hidden_value := to_char(l_date, 'YYYY-MM-DD');
            apex_debug.message(c_plugin_prefix || 'Display value: %s, Hidden value: %s', l_value, l_hidden_value);
        else
            l_value := '';
            l_hidden_value := '';
        end if;
    end;

    l_item_id := p_item.name;
    
    -- Build CSS classes based on readonly state
    if p_param.is_readonly or p_param.is_printer_friendly then
        l_css_classes := 'apex-item-text apex-item-display-only ' || p_item.element_css_classes;
    else
        l_css_classes := 'month-picker-input apex-item-text apex-item-datepicker ' || p_item.element_css_classes;
    end if;

    -- Min date: kijk eerst of het een sessie/page item is; zo niet, gebruik de ingevoerde tekst direct
    if p_item.attribute_01 is not null then
        l_min_date := coalesce(v(p_item.attribute_01), p_item.attribute_01);
    else
        l_min_date := '1950-01-01';
    end if;

    -- Max date: checkbox wint, anders page item of statische tekst
    if nvl(p_item.attribute_03, 'N') = 'Y' then
        l_max_date := to_char(sysdate, 'YYYY-MM-DD');
    elsif p_item.attribute_02 is not null then
        l_max_date := coalesce(v(p_item.attribute_02), p_item.attribute_02);
    else
        l_max_date := to_char(add_months(sysdate, 120), 'YYYY-MM-DD');
    end if;

    apex_debug.message(c_plugin_prefix || 'Min date raw: %s', l_min_date);
    apex_debug.message(c_plugin_prefix || 'Max date raw: %s', l_max_date);

    declare
        l_has_error boolean := false;
        l_error_messages varchar2(4000) := '';
    begin
        l_parsed_min := parse_plugin_date(l_min_date, p_item.name, 'Min datum');
        if l_parsed_min is null and l_error_message is not null then
            l_error_messages := l_error_messages || l_error_message || chr(10);
            l_has_error := true;
        else
            l_min_year := to_number(to_char(l_parsed_min, 'YYYY'));
            l_min_month := to_number(to_char(l_parsed_min, 'MM'));
        end if;

        l_parsed_max := parse_plugin_date(l_max_date, p_item.name, 'Max datum');
        if l_parsed_max is null and l_error_message is not null then
            l_error_messages := l_error_messages || l_error_message || chr(10);
            l_has_error := true;
        else
            l_max_year := to_number(to_char(l_parsed_max, 'YYYY'));
            l_max_month := to_number(to_char(l_parsed_max, 'MM'));
        end if;

        if l_has_error then
            htp.p('<div class="t-Alert t-Alert--danger t-Alert--defaultIcons t-Alert--horizontal">');
            htp.p('  <div class="t-Alert-wrap">');
            htp.p('    <div class="t-Alert-icon"><span class="fa fa-exclamation-circle" aria-hidden="true"></span></div>');
            htp.p('    <div class="t-Alert-content"><div class="t-Alert-header">Fout</div>');
            htp.p('      <div class="t-Alert-body">');

            for msg in (
                select regexp_substr(l_error_messages, '[^' || chr(10) || ']+', 1, level) as line
                from dual
                connect by regexp_substr(l_error_messages, '[^' || chr(10) || ']+', 1, level) is not null
            ) loop
                htp.p('        <div>' || htf.escape_sc(msg.line) || '</div>');
            end loop;

            htp.p('      </div></div></div></div>');
            return;
        end if;
    end;

    apex_debug.message(c_plugin_prefix || 'Rendering with minYear=%s, maxYear=%s, minMonth=%s, maxMonth=%s',
                       l_min_year, l_max_year, l_min_month, l_max_month);
    
    apex_debug.message(c_plugin_prefix || 'Raw attribute values: attr_01=%s, attr_02=%s', 
                       p_item.attribute_01, p_item.attribute_02);
    
    apex_debug.message(c_plugin_prefix || 'Resolved page item values: min_date=%s, max_date=%s', 
                       l_min_date, l_max_date);

    htp.p('<div class="month-picker-wrapper">');
    htp.p('  <input type="hidden" id="' || l_item_id || '" name="' || l_item_id || '" value="' || htf.escape_sc(l_hidden_value) || '">');
    
    -- Render different HTML structure based on readonly state
    if p_param.is_readonly or p_param.is_printer_friendly then
        -- Display-only styling - no wrapper div, no ARIA attributes for interaction
        htp.p('  <input class="' || l_css_classes || '" id="' || l_item_id || '_DISPLAY" readonly="readonly" value="' || htf.escape_sc(l_value) || '" style="pointer-events: none; background-color: transparent; border: none; box-shadow: none; font-weight: bold;">');
    else
        -- Interactive styling - keep your exact structure
        htp.p('  <div class="t-Form-itemWrapper"><input aria-haspopup="dialog" class="' || l_css_classes || '" id="' || l_item_id || '_DISPLAY" readonly="readonly" placeholder="Selecteer maand" value="' || htf.escape_sc(l_value) || '" data-format="fmMonth YYYY" aria-expanded="false">');
        htp.p('  <button aria-haspopup="dialog" aria-label="Datum selecteren" class="a-Button a-Button--calendar" tabindex="-1" title="Datum selecteren" type="button" aria-controls="' || l_item_id || '_DISPLAY" aria-expanded="false"><span class="a-Icon icon-calendar"></span></button></div>');
    end if;
    
    htp.p('</div>');

    -- Only initialize JavaScript if not readonly
    if not (p_param.is_readonly or p_param.is_printer_friendly) then
        -- Use apexrefresh event and read page items dynamically
        l_js_code := '(function($) {' ||
                     '  function parseDate(dateStr) {' ||
                     '    if (!dateStr) return null;' ||
                     '    var parsed;' ||
                     '    if (/^\d{2}\.\d{2}\.\d{4}$/.test(dateStr)) {' ||
                     '      var parts = dateStr.split(".");' ||
                     '      parsed = new Date(parts[2], parts[1] - 1, parts[0]);' ||
                     '    } else if (/^\d{4}-\d{2}-\d{2}$/.test(dateStr)) {' ||
                     '    var parts = dateStr.split("-");' ||
                     '      parsed = new Date(parts[0], parts[1] - 1, parts[2]);' ||
                     '    } else if (/^\d{2}\/\d{2}\/\d{4}$/.test(dateStr)) {' ||
                     '    var parts = dateStr.split("/");' ||
                     '      parsed = new Date(parts[2], parts[1] - 1, parts[0]);' ||
                     '    }' ||
                     '    return parsed;' ||
                     '  }' ||
                     '  function initPicker() {' ||
                     '    if (window.monthPickerInstances && window.monthPickerInstances["' || l_item_id || '"]) {' ||
                     '      console.log("Cleaning up existing month picker instance for ' || l_item_id || '");' ||
                     '      window.monthPickerInstances["' || l_item_id || '"].destroy();' ||
                     '      delete window.monthPickerInstances["' || l_item_id || '"];' ||
                     '    }' ||
                     '    var minAttr = "' || replace(nvl(p_item.attribute_01, ''), '"', '\"') || '";' ||
                     '    var maxAttr = "' || replace(nvl(p_item.attribute_02, ''), '"', '\"') || '";' ||
                     '    var minItemVal = "1950-01-01";' ||
                     '    var maxItemVal = "";' ||
                     '    var maxIsCurrentMonth = ' || case when nvl(p_item.attribute_03,'N') = 'Y' then 'true' else 'false' end || ';' ||
                     '    if (minAttr && minAttr.length > 0) {' ||
                     '      var itm = apex.item(minAttr);' ||
                     '      if (itm && itm.node) {' ||
                     '        minItemVal = itm.getValue() || "1950-01-01";' ||
                     '      } else {' ||
                     '        minItemVal = minAttr;' || -- Behandel als statische tekst
                     '      }' ||
                     '    }' ||
                     '    if (maxIsCurrentMonth) {' ||
                     '      var nowD = new Date();' ||
                     '      maxItemVal = nowD.getFullYear() + "-" + (nowD.getMonth() + 1).toString().padStart(2, "0") + "-01";' ||
                     '    } else if (maxAttr && maxAttr.length > 0) {' ||
                     '      var itmMax = apex.item(maxAttr);' ||
                     '      if (itmMax && itmMax.node) {' ||
                     '        maxItemVal = itmMax.getValue();' ||
                     '      } else {' ||
                     '        maxItemVal = maxAttr;' || -- Behandel als statische tekst
                     '      }' ||
                     '    }' ||                     
                     '    if (!maxItemVal) {' ||
                     '      var futureDate = new Date();' ||
                     '      futureDate.setFullYear(futureDate.getFullYear() + 10);' ||
                     '      maxItemVal = futureDate.getFullYear() + "-" + (futureDate.getMonth() + 1).toString().padStart(2, "0") + "-" + futureDate.getDate().toString().padStart(2, "0");' ||
                     '    }' ||
                     '    console.log("Reading page items: min=" + minItemVal + ", max=" + maxItemVal);' ||
                     '    var minDate = parseDate(minItemVal);' ||
                     '    var maxDate = parseDate(maxItemVal);' ||
                     '    var dynMinYear = minDate ? minDate.getFullYear() : 1950;' ||
                     '    var dynMaxYear = maxDate ? maxDate.getFullYear() : new Date().getFullYear() + 10;' ||
                     '    var dynMinMonth = (minDate && minDate.getFullYear() === dynMinYear) ? minDate.getMonth() + 1 : 1;' ||
                     '    var dynMaxMonth = (maxDate && maxDate.getFullYear() === dynMaxYear) ? maxDate.getMonth() + 1 : 12;' ||
                     '    console.log("Calculated dynamic values: minYear=" + dynMinYear + ", maxYear=" + dynMaxYear + ", minMonth=" + dynMinMonth + ", maxMonth=" + dynMaxMonth);' ||
                     '    initMonthPicker("' || l_item_id || '", {' ||
                     '      minYear: dynMinYear,' ||
                     '      maxYear: dynMaxYear,' ||
                     '      minMonth: dynMinMonth,' ||
                     '      maxMonth: dynMaxMonth' ||
                     '    });' ||
                     '  }' ||
                     '  initPicker();' ||
                     '  $("#' || l_item_id || '").on("apexrefresh", function() {' ||
                     '    console.log("Month picker: apexrefresh detected, re-initializing");' ||
                     '    setTimeout(initPicker, 50);' ||
                     '  });' ||
                     '})(apex.jQuery);';
        
        apex_debug.message(c_plugin_prefix || 'Generated JavaScript: %s', l_js_code);
        apex_javascript.add_onload_code(l_js_code);
    end if;

    p_result.is_navigable := true;
end render_month_picker;