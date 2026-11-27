prompt --application/set_environment
set define off verify off feedback off
whenever sqlerror exit sql.sqlcode rollback
--------------------------------------------------------------------------------
--
-- ORACLE Application Express (APEX) export file
--
-- You should run the script connected to SQL*Plus as the Oracle user
-- APEX_210200 or as the owner (parsing schema) of the application.
--
-- NOTE: Calls to apex_application_install override the defaults below.
--
--------------------------------------------------------------------------------
begin
wwv_flow_api.import_begin (
 p_version_yyyy_mm_dd=>'2021.10.15'
,p_release=>'21.2.8'
,p_default_workspace_id=>0
,p_default_application_id=>0
,p_default_id_offset=>0
,p_default_owner=>'PARSING_SCHEMA'
);
end;
/

prompt APEX Month Picker - item type plugin
--
-- Oracle APEX Component Export
--   Export Type:     Component Export
--   Manifest
--     PLUGIN: 672020793900863158
--   Manifest End
--   Version:         21.2.8
--
-- The originating workspace id, application id, id offset, parsing schema,
-- exporting user and export timestamp have been removed from this file on
-- purpose; the four p_default_* values above are placeholders.
--
-- Import this file through Shared Components -> Plug-ins -> Import in the
-- APEX UI. That path supplies the real values and ignores the placeholders.
--
-- To run the script directly in SQLcl / SQL*Plus instead, set them first:
--
--   begin
--     apex_application_install.set_workspace_id(<your workspace id>);
--     apex_application_install.set_application_id(<your application id>);
--     apex_application_install.generate_offset;
--   end;
--   /
--

begin
  -- replace components
  wwv_flow_api.g_mode := 'REPLACE';
end;
/
prompt --application/shared_components/plugins/item_type/month_picker
begin
wwv_flow_api.create_plugin(
 p_id=>wwv_flow_api.id(672020793900863158)
,p_plugin_type=>'ITEM TYPE'
,p_name=>'MONTH_PICKER'
,p_display_name=>'Month Picker'
,p_supported_ui_types=>'DESKTOP:JQM_SMARTPHONE'
,p_supported_component_types=>'APEX_APPLICATION_PAGE_ITEMS:APEX_APPL_PAGE_IG_COLUMNS'
,p_javascript_file_urls=>'#PLUGIN_FILES#month_picker_v4.js'
,p_css_file_urls=>'#PLUGIN_FILES#month_picker_v4.css'
,p_plsql_code=>wwv_flow_string.join(wwv_flow_t_varchar2(
'procedure render_month_picker (',
'    p_item   in apex_plugin.t_page_item,',
'    p_plugin in apex_plugin.t_plugin,',
'    p_param  in apex_plugin.t_item_render_param,',
'    p_result IN OUT NOCOPY apex_plugin.t_item_render_result',
')',
'is',
'    c_plugin_prefix constant varchar2(50) := ''Month Picker Plugin: '';',
'',
'    l_value         varchar2(100);',
'    l_hidden_value  varchar2(100);',
'    l_item_id       varchar2(100);',
'    l_js_code       varchar2(4000);',
'    l_css_classes   varchar2(500);',
'    l_min_year      number := 1950;',
'    l_max_year      number := to_number(to_char(sysdate, ''YYYY'')) + 10;',
'    l_min_month     number := 1;',
'    l_max_month     number := 12;',
'    l_min_date      varchar2(100);',
'    l_max_date      varchar2(100);',
'    l_parsed_min    date;',
'    l_parsed_max    date;',
'    l_error_message varchar2(4000);',
'',
'    function parse_plugin_date (',
'        p_string        in varchar2,',
'        p_item_name     in varchar2,',
'        p_context_label in varchar2 default ''Datum''',
'    ) return date is',
'        l_parsed date;',
'    begin',
'        apex_debug.message(c_plugin_prefix || ''Parsing date string "%s" for context "%s"'', p_string, p_context_label);',
'',
'        if regexp_like(p_string, ''^\d{2}\.\d{2}\.\d{4}$'') then',
'            l_parsed := to_date(p_string, ''DD.MM.YYYY'');',
'        elsif regexp_like(p_string, ''^\d{4}-\d{2}-\d{2}$'') then',
'            l_parsed := to_date(p_string, ''YYYY-MM-DD'');',
'        elsif regexp_like(p_string, ''^\d{2}/\d{2}/\d{4}$'') then',
'            l_parsed := to_date(p_string, ''DD/MM/YYYY'');',
'        else',
'            l_error_message := ''Ongeldig formaat voor '' || lower(p_context_label) || '': '' || p_string ||',
'                               ''. Gebruik DD.MM.YYYY, YYYY-MM-DD of DD/MM/YYYY.'';',
'            apex_debug.error(c_plugin_prefix || ''Invalid format for %s: %s'', p_context_label, p_string);',
'            return null;',
'        end if;',
'',
'        apex_debug.message(c_plugin_prefix || ''Parsed %s as %s'', p_context_label, to_char(l_parsed, ''YYYY-MM-DD''));',
'        return l_parsed;',
'    exception',
'        when others then',
'            l_error_message := ''Fout bij het parsen van '' || lower(p_context_label) || '': '' || p_string;',
'            apex_debug.error(c_plugin_prefix || ''Exception while parsing %s: %s'', p_context_label, sqlerrm);',
'            return null;',
'    end parse_plugin_date;',
'begin',
'    apex_debug.message(c_plugin_prefix || ''Rendering for item: %s'', p_item.name);',
'    apex_debug.message(c_plugin_prefix || ''attribute_01 (min date item): %s'', p_item.attribute_01);',
'    apex_debug.message(c_plugin_prefix || ''attribute_02 (max date item): %s'', p_item.attribute_02);',
'',
'    declare',
'        l_date date;',
'    begin',
'        if p_param.value is not null then',
'            apex_debug.message(c_plugin_prefix || ''Initial value: %s'', p_param.value);',
'            begin',
'                if regexp_like(p_param.value, ''^\d{2}\.\d{2}\.\d{4}$'') then',
'                    l_date := to_date(p_param.value, ''DD.MM.YYYY'');',
'                elsif regexp_like(p_param.value, ''^\d{4}-\d{2}-\d{2}$'') then',
'                    l_date := to_date(p_param.value, ''YYYY-MM-DD'');',
'                elsif regexp_like(p_param.value, ''^\d{4}-\d{2}$'') then',
'                    l_date := to_date(p_param.value || ''-01'', ''YYYY-MM-DD'');',
'                else',
'                    l_date := null;',
'                end if;',
'            exception',
'                when others then',
'                    apex_debug.error(c_plugin_prefix || ''Error parsing initial value: %s'', sqlerrm);',
'                    l_date := null;',
'            end;',
'        end if;',
'',
'        if l_date is not null then',
'            l_value := initcap(trim(to_char(l_date, ''fmMonth YYYY'', ''NLS_DATE_LANGUAGE=DUTCH'')));',
'            l_hidden_value := to_char(l_date, ''YYYY-MM-DD'');',
'            apex_debug.message(c_plugin_prefix || ''Display value: %s, Hidden value: %s'', l_value, l_hidden_value);',
'        else',
'            l_value := '''';',
'            l_hidden_value := '''';',
'        end if;',
'    end;',
'',
'    l_item_id := p_item.name;',
'    ',
'    -- Build CSS classes based on readonly state',
'    if p_param.is_readonly or p_param.is_printer_friendly then',
'        l_css_classes := ''apex-item-text apex-item-display-only '' || p_item.element_css_classes;',
'    else',
'        l_css_classes := ''month-picker-input apex-item-text apex-item-datepicker '' || p_item.element_css_classes;',
'    end if;',
'',
'    -- Min date: kijk eerst of het een sessie/page item is; zo niet, gebruik de ingevoerde tekst direct',
'    if p_item.attribute_01 is not null then',
'        l_min_date := coalesce(v(p_item.attribute_01), p_item.attribute_01);',
'    else',
'        l_min_date := ''1950-01-01'';',
'    end if;',
'',
'    -- Max date: checkbox wint, anders page item of statische tekst',
'    if nvl(p_item.attribute_03, ''N'') = ''Y'' then',
'        l_max_date := to_char(sysdate, ''YYYY-MM-DD'');',
'    elsif p_item.attribute_02 is not null then',
'        l_max_date := coalesce(v(p_item.attribute_02), p_item.attribute_02);',
'    else',
'        l_max_date := to_char(add_months(sysdate, 120), ''YYYY-MM-DD'');',
'    end if;',
'',
'    apex_debug.message(c_plugin_prefix || ''Min date raw: %s'', l_min_date);',
'    apex_debug.message(c_plugin_prefix || ''Max date raw: %s'', l_max_date);',
'',
'    declare',
'        l_has_error boolean := false;',
'        l_error_messages varchar2(4000) := '''';',
'    begin',
'        l_parsed_min := parse_plugin_date(l_min_date, p_item.name, ''Min datum'');',
'        if l_parsed_min is null and l_error_message is not null then',
'            l_error_messages := l_error_messages || l_error_message || chr(10);',
'            l_has_error := true;',
'        else',
'            l_min_year := to_number(to_char(l_parsed_min, ''YYYY''));',
'            l_min_month := to_number(to_char(l_parsed_min, ''MM''));',
'        end if;',
'',
'        l_parsed_max := parse_plugin_date(l_max_date, p_item.name, ''Max datum'');',
'        if l_parsed_max is null and l_error_message is not null then',
'            l_error_messages := l_error_messages || l_error_message || chr(10);',
'            l_has_error := true;',
'        else',
'            l_max_year := to_number(to_char(l_parsed_max, ''YYYY''));',
'            l_max_month := to_number(to_char(l_parsed_max, ''MM''));',
'        end if;',
'',
'        if l_has_error then',
'            htp.p(''<div class="t-Alert t-Alert--danger t-Alert--defaultIcons t-Alert--horizontal">'');',
'            htp.p(''  <div class="t-Alert-wrap">'');',
'            htp.p(''    <div class="t-Alert-icon"><span class="fa fa-exclamation-circle" aria-hidden="true"></span></div>'');',
'            htp.p(''    <div class="t-Alert-content"><div class="t-Alert-header">Fout</div>'');',
'            htp.p(''      <div class="t-Alert-body">'');',
'',
'            for msg in (',
'                select regexp_substr(l_error_messages, ''[^'' || chr(10) || '']+'', 1, level) as line',
'                from dual',
'                connect by regexp_substr(l_error_messages, ''[^'' || chr(10) || '']+'', 1, level) is not null',
'            ) loop',
'                htp.p(''        <div>'' || htf.escape_sc(msg.line) || ''</div>'');',
'            end loop;',
'',
'            htp.p(''      </div></div></div></div>'');',
'            return;',
'        end if;',
'    end;',
'',
'    apex_debug.message(c_plugin_prefix || ''Rendering with minYear=%s, maxYear=%s, minMonth=%s, maxMonth=%s'',',
'                       l_min_year, l_max_year, l_min_month, l_max_month);',
'    ',
'    apex_debug.message(c_plugin_prefix || ''Raw attribute values: attr_01=%s, attr_02=%s'', ',
'                       p_item.attribute_01, p_item.attribute_02);',
'    ',
'    apex_debug.message(c_plugin_prefix || ''Resolved page item values: min_date=%s, max_date=%s'', ',
'                       l_min_date, l_max_date);',
'',
'    htp.p(''<div class="month-picker-wrapper">'');',
'    htp.p(''  <input type="hidden" id="'' || l_item_id || ''" name="'' || l_item_id || ''" value="'' || htf.escape_sc(l_hidden_value) || ''">'');',
'    ',
'    -- Render different HTML structure based on readonly state',
'    if p_param.is_readonly or p_param.is_printer_friendly then',
'        -- Display-only styling - no wrapper div, no ARIA attributes for interaction',
'        htp.p(''  <input class="'' || l_css_classes || ''" id="'' || l_item_id || ''_DISPLAY" readonly="readonly" value="'' || htf.escape_sc(l_value) || ''" style="pointer-events: none; background-color: transparent; border: none; box-shadow: none; font-wei'
||'ght: bold;">'');',
'    else',
'        -- Interactive styling - keep your exact structure',
'        htp.p(''  <div class="t-Form-itemWrapper"><input aria-haspopup="dialog" class="'' || l_css_classes || ''" id="'' || l_item_id || ''_DISPLAY" readonly="readonly" placeholder="Selecteer maand" value="'' || htf.escape_sc(l_value) || ''" data-format="fm'
||'Month YYYY" aria-expanded="false">'');',
'        htp.p(''  <button aria-haspopup="dialog" aria-label="Datum selecteren" class="a-Button a-Button--calendar" tabindex="-1" title="Datum selecteren" type="button" aria-controls="'' || l_item_id || ''_DISPLAY" aria-expanded="false"><span class="a-Ic'
||'on icon-calendar"></span></button></div>'');',
'    end if;',
'    ',
'    htp.p(''</div>'');',
'',
'    -- Only initialize JavaScript if not readonly',
'    if not (p_param.is_readonly or p_param.is_printer_friendly) then',
'        -- Use apexrefresh event and read page items dynamically',
'        l_js_code := ''(function($) {'' ||',
'                     ''  function parseDate(dateStr) {'' ||',
'                     ''    if (!dateStr) return null;'' ||',
'                     ''    var parsed;'' ||',
'                     ''    if (/^\d{2}\.\d{2}\.\d{4}$/.test(dateStr)) {'' ||',
'                     ''      var parts = dateStr.split(".");'' ||',
'                     ''      parsed = new Date(parts[2], parts[1] - 1, parts[0]);'' ||',
'                     ''    } else if (/^\d{4}-\d{2}-\d{2}$/.test(dateStr)) {'' ||',
'                     ''    var parts = dateStr.split("-");'' ||',
'                     ''      parsed = new Date(parts[0], parts[1] - 1, parts[2]);'' ||',
'                     ''    } else if (/^\d{2}\/\d{2}\/\d{4}$/.test(dateStr)) {'' ||',
'                     ''    var parts = dateStr.split("/");'' ||',
'                     ''      parsed = new Date(parts[2], parts[1] - 1, parts[0]);'' ||',
'                     ''    }'' ||',
'                     ''    return parsed;'' ||',
'                     ''  }'' ||',
'                     ''  function initPicker() {'' ||',
'                     ''    if (window.monthPickerInstances && window.monthPickerInstances["'' || l_item_id || ''"]) {'' ||',
'                     ''      console.log("Cleaning up existing month picker instance for '' || l_item_id || ''");'' ||',
'                     ''      window.monthPickerInstances["'' || l_item_id || ''"].destroy();'' ||',
'                     ''      delete window.monthPickerInstances["'' || l_item_id || ''"];'' ||',
'                     ''    }'' ||',
'                     ''    var minAttr = "'' || replace(nvl(p_item.attribute_01, ''''), ''"'', ''\"'') || ''";'' ||',
'                     ''    var maxAttr = "'' || replace(nvl(p_item.attribute_02, ''''), ''"'', ''\"'') || ''";'' ||',
'                     ''    var minItemVal = "1950-01-01";'' ||',
'                     ''    var maxItemVal = "";'' ||',
'                     ''    var maxIsCurrentMonth = '' || case when nvl(p_item.attribute_03,''N'') = ''Y'' then ''true'' else ''false'' end || '';'' ||',
'                     ''    if (minAttr && minAttr.length > 0) {'' ||',
'                     ''      var itm = apex.item(minAttr);'' ||',
'                     ''      if (itm && itm.node) {'' ||',
'                     ''        minItemVal = itm.getValue() || "1950-01-01";'' ||',
'                     ''      } else {'' ||',
'                     ''        minItemVal = minAttr;'' || -- Behandel als statische tekst',
'                     ''      }'' ||',
'                     ''    }'' ||',
'                     ''    if (maxIsCurrentMonth) {'' ||',
'                     ''      var nowD = new Date();'' ||',
'                     ''      maxItemVal = nowD.getFullYear() + "-" + (nowD.getMonth() + 1).toString().padStart(2, "0") + "-01";'' ||',
'                     ''    } else if (maxAttr && maxAttr.length > 0) {'' ||',
'                     ''      var itmMax = apex.item(maxAttr);'' ||',
'                     ''      if (itmMax && itmMax.node) {'' ||',
'                     ''        maxItemVal = itmMax.getValue();'' ||',
'                     ''      } else {'' ||',
'                     ''        maxItemVal = maxAttr;'' || -- Behandel als statische tekst',
'                     ''      }'' ||',
'                     ''    }'' ||                     ',
'                     ''    if (!maxItemVal) {'' ||',
'                     ''      var futureDate = new Date();'' ||',
'                     ''      futureDate.setFullYear(futureDate.getFullYear() + 10);'' ||',
'                     ''      maxItemVal = futureDate.getFullYear() + "-" + (futureDate.getMonth() + 1).toString().padStart(2, "0") + "-" + futureDate.getDate().toString().padStart(2, "0");'' ||',
'                     ''    }'' ||',
'                     ''    console.log("Reading page items: min=" + minItemVal + ", max=" + maxItemVal);'' ||',
'                     ''    var minDate = parseDate(minItemVal);'' ||',
'                     ''    var maxDate = parseDate(maxItemVal);'' ||',
'                     ''    var dynMinYear = minDate ? minDate.getFullYear() : 1950;'' ||',
'                     ''    var dynMaxYear = maxDate ? maxDate.getFullYear() : new Date().getFullYear() + 10;'' ||',
'                     ''    var dynMinMonth = (minDate && minDate.getFullYear() === dynMinYear) ? minDate.getMonth() + 1 : 1;'' ||',
'                     ''    var dynMaxMonth = (maxDate && maxDate.getFullYear() === dynMaxYear) ? maxDate.getMonth() + 1 : 12;'' ||',
'                     ''    console.log("Calculated dynamic values: minYear=" + dynMinYear + ", maxYear=" + dynMaxYear + ", minMonth=" + dynMinMonth + ", maxMonth=" + dynMaxMonth);'' ||',
'                     ''    initMonthPicker("'' || l_item_id || ''", {'' ||',
'                     ''      minYear: dynMinYear,'' ||',
'                     ''      maxYear: dynMaxYear,'' ||',
'                     ''      minMonth: dynMinMonth,'' ||',
'                     ''      maxMonth: dynMaxMonth'' ||',
'                     ''    });'' ||',
'                     ''  }'' ||',
'                     ''  initPicker();'' ||',
'                     ''  $("#'' || l_item_id || ''").on("apexrefresh", function() {'' ||',
'                     ''    console.log("Month picker: apexrefresh detected, re-initializing");'' ||',
'                     ''    setTimeout(initPicker, 50);'' ||',
'                     ''  });'' ||',
'                     ''})(apex.jQuery);'';',
'        ',
'        apex_debug.message(c_plugin_prefix || ''Generated JavaScript: %s'', l_js_code);',
'        apex_javascript.add_onload_code(l_js_code);',
'    end if;',
'',
'    p_result.is_navigable := true;',
'end render_month_picker;'))
,p_api_version=>2
,p_render_function=>'render_month_picker'
,p_standard_attributes=>'VISIBLE:READONLY:SOURCE:ELEMENT:WIDTH:ELEMENT_OPTION'
,p_substitute_attributes=>true
,p_subscribe_plugin_settings=>true
,p_version_identifier=>'4.0'
,p_files_version=>17
);
wwv_flow_api.create_plugin_attribute(
 p_id=>wwv_flow_api.id(672022174416870549)
,p_plugin_id=>wwv_flow_api.id(672020793900863158)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>1
,p_display_sequence=>10
,p_prompt=>'Min datum'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_is_translatable=>false
,p_help_text=>'Gebruik DD.MM.YYYY, YYYY-MM-DD of DD/MM/YYYY.'
);
wwv_flow_api.create_plugin_attribute(
 p_id=>wwv_flow_api.id(672022449233874833)
,p_plugin_id=>wwv_flow_api.id(672020793900863158)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>2
,p_display_sequence=>20
,p_prompt=>'Max datum'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_is_translatable=>false
,p_depending_on_attribute_id=>wwv_flow_api.id(672034053753973537)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'EQUALS'
,p_depending_on_expression=>'N'
,p_help_text=>'Gebruik DD.MM.YYYY, YYYY-MM-DD of DD/MM/YYYY.'
);
wwv_flow_api.create_plugin_attribute(
 p_id=>wwv_flow_api.id(672034053753973537)
,p_plugin_id=>wwv_flow_api.id(672020793900863158)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>3
,p_display_sequence=>30
,p_prompt=>'Max datum = huidige datum'
,p_attribute_type=>'CHECKBOX'
,p_is_required=>false
,p_default_value=>'N'
,p_is_translatable=>false
);
end;
/
begin
wwv_flow_api.g_varchar2_table := wwv_flow_api.empty_varchar2_table;
wwv_flow_api.g_varchar2_table(1) := '66756E6374696F6E20696E69744D6F6E74685069636B657228652C6F297B636F6E736F6C652E6C6F6728224D6F6E7468205069636B6572204F7074696F6E733A222C6F293B76617220743D617065782E6A51756572792C6E3D74282223222B65292C723D';
wwv_flow_api.g_varchar2_table(2) := '6E2E636C6F7365737428222E6D6F6E74682D7069636B65722D7772617070657222292E66696E6428222E612D427574746F6E2D2D63616C656E64617222292C693D74282223222B652B225F444953504C415922293B77696E646F772E6D6F6E7468506963';
wwv_flow_api.g_varchar2_table(3) := '6B6572496E7374616E6365735B655D262677696E646F772E6D6F6E74685069636B6572496E7374616E6365735B655D2E64657374726F7928293B76617220612C632C6C3D742E657874656E64287B6D696E596561723A313935302C6D6178596561723A28';
wwv_flow_api.g_varchar2_table(4) := '6E65772044617465292E67657446756C6C5965617228292B31302C6D696E4D6F6E74683A312C6D61784D6F6E74683A31322C6D6F6E7468733A5B224A616E75617269222C224665627275617269222C224D61617274222C22417072696C222C224D656922';
wwv_flow_api.g_varchar2_table(5) := '2C224A756E69222C224A756C69222C224175677573747573222C2253657074656D626572222C224F6B746F626572222C224E6F76656D626572222C22446563656D626572225D7D2C6F292C733D21312C643D6E756C6C2C6D3D66756E6374696F6E28297B';
wwv_flow_api.g_varchar2_table(6) := '7472797B72657475726E2077696E646F772E73656C66213D3D77696E646F772E746F707D63617463682865297B72657475726E21307D7D28292C703D6D3F706172656E742E646F63756D656E743A646F63756D656E742C683D7428702E626F6479293B69';
wwv_flow_api.g_varchar2_table(7) := '66286D262621702E676574456C656D656E744279496428226D6F6E74685069636B6572506F7274616C4353532229297B76617220663D702E637265617465456C656D656E7428227374796C6522293B662E69643D226D6F6E74685069636B6572506F7274';
wwv_flow_api.g_varchar2_table(8) := '616C435353222C662E74657874436F6E74656E743D222E6D6F6E74682D7069636B65722D64726F70646F776E2E706F7274616C207B2020706F736974696F6E3A206162736F6C7574653B207A2D696E6465783A203131303030303B2077696474683A2061';
wwv_flow_api.g_varchar2_table(9) := '75746F3B20206261636B67726F756E643A2077686974653B20626F726465723A2031707820736F6C696420236464643B20626F726465722D7261646975733A203470783B2020626F782D736861646F773A2030203270782031307078207267626128302C';
wwv_flow_api.g_varchar2_table(10) := '302C302C302E31293B2070616464696E673A20313270783B2020666F6E742D66616D696C793A20417269616C2C2073616E732D73657269663B206D696E2D77696474683A2033303070783B2020616E696D6174696F6E3A2066616465496E20302E313573';
wwv_flow_api.g_varchar2_table(11) := '20656173652D6F75743B206F7061636974793A20313B207472616E73666F726D2D6F726967696E3A20746F70206C6566743B7D2E6D6F6E74682D7069636B65722D64726F70646F776E2E6F70656E732D757077617264207B207472616E73666F726D2D6F';
wwv_flow_api.g_varchar2_table(12) := '726967696E3A20626F74746F6D206C6566743B20626F782D736861646F773A2030202D3270782031307078207267626128302C302C302C302E31293B207D2E6D6F6E74682D7069636B65722D64726F70646F776E2E636C6F73696E67207B20616E696D61';
wwv_flow_api.g_varchar2_table(13) := '74696F6E3A20666164654F757420302E31357320656173652D696E3B207D2E6D6F6E74682D7069636B65722D79656172207B20646973706C61793A20666C65783B20616C69676E2D6974656D733A2063656E7465723B206A7573746966792D636F6E7465';
wwv_flow_api.g_varchar2_table(14) := '6E743A2073706163652D6265747765656E3B206D617267696E2D626F74746F6D3A20313270783B2070616464696E673A203870783B206261636B67726F756E643A20236635663566353B20626F726465722D7261646975733A203470783B207D2E6D6F6E';
wwv_flow_api.g_varchar2_table(15) := '74682D7069636B65722D796561722073656C656374207B2077696474683A2031323070783B20666F6E742D73697A653A20313470783B2070616464696E673A20347078203870783B207D2E6D6F6E74682D7069636B65722D6D6F6E746873207B20646973';
wwv_flow_api.g_varchar2_table(16) := '706C61793A20677269643B20677269642D74656D706C6174652D636F6C756D6E733A2072657065617428332C20316672293B206761703A203670783B207D2E6D6F6E74682D7069636B65722D6D6F6E7468207B2070616464696E673A2038707820313270';
wwv_flow_api.g_varchar2_table(17) := '783B20626F726465723A2031707820736F6C696420236464643B206261636B67726F756E643A2077686974653B20626F726465722D7261646975733A203470783B20637572736F723A20706F696E7465723B20666F6E742D73697A653A20313270783B20';
wwv_flow_api.g_varchar2_table(18) := '746578742D616C69676E3A2063656E7465723B207472616E736974696F6E3A20616C6C20302E327320656173653B207D2E6D6F6E74682D7069636B65722D6D6F6E74683A686F766572207B206261636B67726F756E643A20726762612832382C3131322C';
wwv_flow_api.g_varchar2_table(19) := '3131362C302E3235293B20626F726465722D636F6C6F723A20233163373037343B207D2E6D6F6E74682D7069636B65722D6D6F6E74682E73656C6563746564207B206261636B67726F756E643A20233163373037343B20636F6C6F723A2077686974653B';
wwv_flow_api.g_varchar2_table(20) := '20626F726465722D636F6C6F723A20233163373037343B207D2E6D6F6E74682D7069636B65722D6D6F6E74682E73656C65637465643A686F766572207B206261636B67726F756E643A20726762612832382C3131322C3131362C302E3735293B207D2E6D';
wwv_flow_api.g_varchar2_table(21) := '6F6E74682D7069636B65722D6D6F6E74682E64697361626C6564207B206F7061636974793A20302E343B20637572736F723A206E6F742D616C6C6F7765643B207D406B65796672616D65732066616465496E207B2066726F6D207B206F7061636974793A';
wwv_flow_api.g_varchar2_table(22) := '20303B207472616E73666F726D3A207363616C6528302E3938293B207D20746F207B206F7061636974793A20313B207472616E73666F726D3A207363616C652831293B207D207D406B65796672616D657320666164654F7574207B2066726F6D207B206F';
wwv_flow_api.g_varchar2_table(23) := '7061636974793A20313B207D20746F207B206F7061636974793A20303B207D207D222C702E686561642E617070656E644368696C642866292C636F6E736F6C652E6C6F6728224D6F6E7468207069636B65723A20696E6A65637465642043535320696E74';
wwv_flow_api.g_varchar2_table(24) := '6F20706172656E7420646F63756D656E7422297D66756E6374696F6E207528297B6966286E2E76616C2829297B76617220653D6E2E76616C28292E73706C697428222D22293B696628333D3D3D652E6C656E6774682972657475726E20633D7061727365';
wwv_flow_api.g_varchar2_table(25) := '496E7428655B315D2C3130292D312C613D7061727365496E7428655B305D2C3130292C21307D72657475726E20613D4D6174682E6D6178286C2E6D696E596561722C4D6174682E6D696E286C2E6D6178596561722C286E65772044617465292E67657446';
wwv_flow_api.g_varchar2_table(26) := '756C6C59656172282929292C633D766F696420302C21317D66756E6374696F6E206B28652C6F297B72657475726E2128653D3D3D6C2E6D696E5965617226266F2B313C6C2E6D696E4D6F6E74682926262128653D3D3D6C2E6D61785965617226266F2B31';
wwv_flow_api.g_varchar2_table(27) := '3E6C2E6D61784D6F6E7468297D66756E6374696F6E2067286F297B636F6E737420743D66756E6374696F6E286F297B636F6E737420743D646F63756D656E742E676574456C656D656E744279496428652B225F444953504C415922292E676574426F756E';
wwv_flow_api.g_varchar2_table(28) := '64696E67436C69656E745265637428292C6E3D6F2E6F7574657248656967687428293B76617220723D302C693D302C613D302C633D302C6C3D77696E646F772E696E6E65724865696768743B6966286D297472797B666F722876617220733D6E756C6C2C';
wwv_flow_api.g_varchar2_table(29) := '643D706172656E742E646F63756D656E742E676574456C656D656E747342795461674E616D652822696672616D6522292C703D303B703C642E6C656E6774683B702B2B29696628645B705D2E636F6E74656E7457696E646F773D3D3D77696E646F77297B';
wwv_flow_api.g_varchar2_table(30) := '733D645B705D3B627265616B7D69662873297B76617220683D732E676574426F756E64696E67436C69656E745265637428293B613D706172656E742E70616765594F66667365747C7C706172656E742E646F63756D656E742E646F63756D656E74456C65';
wwv_flow_api.g_varchar2_table(31) := '6D656E742E7363726F6C6C546F702C633D706172656E742E70616765584F66667365747C7C706172656E742E646F63756D656E742E646F63756D656E74456C656D656E742E7363726F6C6C4C6566742C723D682E746F702B612C693D682E6C6566742B63';
wwv_flow_api.g_varchar2_table(32) := '2C6C3D706172656E742E696E6E65724865696768747D7D63617463682865297B636F6E736F6C652E7761726E28224D6F6E7468207069636B65723A20636F756C64206E6F742064657465726D696E6520696672616D65206F6666736574222C65297D7661';
wwv_flow_api.g_varchar2_table(33) := '7220663D742E746F702B722C753D742E626F74746F6D2B722C6B3D742E6C6566742B693B696628216D297B76617220673D77696E646F772E70616765594F66667365747C7C646F63756D656E742E646F63756D656E74456C656D656E742E7363726F6C6C';
wwv_flow_api.g_varchar2_table(34) := '546F703B662B3D672C752B3D672C6B2B3D77696E646F772E70616765584F66667365747C7C646F63756D656E742E646F63756D656E74456C656D656E742E7363726F6C6C4C6566747D76617220773D6C2D28742E746F702B286D3F722D613A3029292D74';
wwv_flow_api.g_varchar2_table(35) := '2E6865696768742C783D742E746F702B286D3F722D613A30293B6C657420762C502C623D21313B773C6E2626783E6E3F28623D21302C763D662D6E2D32293A763D752B322C503D6B3B636F6E737420793D6F2E6F75746572576964746828292C5F3D6D3F';
wwv_flow_api.g_varchar2_table(36) := '706172656E742E696E6E657257696474683A77696E646F772E696E6E657257696474683B72657475726E20502B793E5F262628503D5F2D792D3130292C503C3130262628503D3130292C7B746F703A762C6C6566743A502C6F70656E5570776172643A62';
wwv_flow_api.g_varchar2_table(37) := '7D7D286F293B6F2E637373287B706F736974696F6E3A226162736F6C757465222C746F703A742E746F702B227078222C6C6566743A742E6C6566742B227078222C7A496E6465783A313165347D292C6F2E746F67676C65436C61737328226F70656E732D';
wwv_flow_api.g_varchar2_table(38) := '757077617264222C742E6F70656E557077617264292C636F6E736F6C652E6C6F672822506F736974696F6E65642064726F70646F776E3A222C74297D66756E6374696F6E207728297B642626732626672864297D66756E6374696F6E207828297B737C7C';
wwv_flow_api.g_varchar2_table(39) := '28742870292E66696E6428222E6D6F6E74682D7069636B65722D64726F70646F776E22292E72656D6F766528292C66756E6374696F6E28297B666F7228766172206F3D7428273C64697620636C6173733D226D6F6E74682D7069636B65722D64726F7064';
wwv_flow_api.g_varchar2_table(40) := '6F776E20706F7274616C223E27292C6E3D7428273C64697620636C6173733D226D6F6E74682D7069636B65722D79656172223E27292C723D7428273C6C6162656C20666F723D227965617253656C656374223E4A6161723C2F6C6162656C3E27292C693D';
wwv_flow_api.g_varchar2_table(41) := '7428273C73656C65637420636C6173733D22612D446174655069636B65722D7965617220617065782D6974656D2D73656C656374223E27292C733D6C2E6D696E596561723B733C3D6C2E6D6178596561723B732B2B297B766172206D3D7428223C6F7074';
wwv_flow_api.g_varchar2_table(42) := '696F6E3E22292E76616C2873292E746578742873293B733D3D3D6126266D2E70726F70282273656C6563746564222C2130292C692E617070656E64286D297D6E2E617070656E642872292C6E2E617070656E642869292C6F2E617070656E64286E293B66';
wwv_flow_api.g_varchar2_table(43) := '6F722876617220703D7428273C64697620636C6173733D226D6F6E74682D7069636B65722D6D6F6E746873223E27292C663D303B663C31323B662B2B297B76617220753D7428273C627574746F6E20747970653D22627574746F6E2220636C6173733D22';
wwv_flow_api.g_varchar2_table(44) := '6D6F6E74682D7069636B65722D6D6F6E74682220646174612D6D6F6E74683D22272B662B27223E27293B752E74657874286C2E6D6F6E7468735B665D292C633D3D3D662626613D3D3D7061727365496E7428692E76616C28292C3130292626752E616464';
wwv_flow_api.g_varchar2_table(45) := '436C617373282273656C656374656422292C702E617070656E642875297D66756E6374696F6E20772865297B636F6E736F6C652E6C6F6728225570646174696E67206D6F6E746820617661696C6162696C69747920666F7220796561723A222C652C2263';
wwv_flow_api.g_varchar2_table(46) := '6F6E73747261696E74733A222C7B6D696E596561723A6C2E6D696E596561722C6D6178596561723A6C2E6D6178596561722C6D696E4D6F6E74683A6C2E6D696E4D6F6E74682C6D61784D6F6E74683A6C2E6D61784D6F6E74687D292C702E66696E642822';
wwv_flow_api.g_varchar2_table(47) := '2E6D6F6E74682D7069636B65722D6D6F6E746822292E65616368282866756E6374696F6E28297B766172206F3D7061727365496E7428742874686973292E6461746128226D6F6E746822292C3130292C6E3D216B28652C6F293B636F6E736F6C652E6C6F';
wwv_flow_api.g_varchar2_table(48) := '6728224D6F6E7468222C6F2B312C22696E2079656172222C652C226973222C6E3F2264697361626C6564223A22656E61626C656422292C742874686973292E70726F70282264697361626C6564222C6E292C742874686973292E746F67676C65436C6173';
wwv_flow_api.g_varchar2_table(49) := '73282264697361626C6564222C6E297D29297D6F2E617070656E642870292C682E617070656E64286F292C67286F292C643D6F2C692E76616C2861292C772861292C692E6F6E28226368616E6765222C2866756E6374696F6E28297B766172206F3D7061';
wwv_flow_api.g_varchar2_table(50) := '727365496E7428742874686973292E76616C28292C3130293B636F6E736F6C652E6C6F67282259656172206368616E6765642066726F6D222C612C22746F222C6F292C613D6F2C636F6E736F6C652E6C6F672822436C656172696E67206D6F6E74682073';
wwv_flow_api.g_varchar2_table(51) := '656C656374696F6E2064756520746F2079656172206368616E676522292C633D766F696420302C702E66696E6428222E6D6F6E74682D7069636B65722D6D6F6E746822292E72656D6F7665436C617373282273656C656374656422292C617065782E6974';
wwv_flow_api.g_varchar2_table(52) := '656D2865292E73657456616C7565282222292C772861297D29292C702E6F6E2822636C69636B222C222E6D6F6E74682D7069636B65722D6D6F6E74683A6E6F74282E64697361626C656429222C2866756E6374696F6E286F297B6F2E70726576656E7444';
wwv_flow_api.g_varchar2_table(53) := '656661756C7428292C633D7061727365496E7428742874686973292E6461746128226D6F6E746822292C3130292C636F6E736F6C652E6C6F6728224D6F6E74682073656C65637465643A222C632B312C22666F7220796561723A222C61292C702E66696E';
wwv_flow_api.g_varchar2_table(54) := '6428222E6D6F6E74682D7069636B65722D6D6F6E746822292E72656D6F7665436C617373282273656C656374656422292C742874686973292E616464436C617373282273656C656374656422293B766172206E3D28632B31292E746F537472696E672829';
wwv_flow_api.g_varchar2_table(55) := '2E706164537461727428322C223022292C723D612B222D222B6E2B222D3031223B636F6E736F6C652E6C6F67282253657474696E672076616C75653A222C72292C617065782E6974656D2865292E73657456616C75652872292C7628297D29297D28292C';
wwv_flow_api.g_varchar2_table(56) := '733D21302C742877696E646F77292E6F6E28227363726F6C6C2E6D6F6E74685069636B65725F222B652B2220726573697A652E6D6F6E74685069636B65725F222B652C77292C6D26267428706172656E742E77696E646F77292E6F6E28227363726F6C6C';
wwv_flow_api.g_varchar2_table(57) := '2E6D6F6E74685069636B65725F222B652B2220726573697A652E6D6F6E74685069636B65725F222B652C77292C73657454696D656F7574282866756E6374696F6E28297B7428646F63756D656E74292E6F6E2822636C69636B2E6D6F6E74685069636B65';
wwv_flow_api.g_varchar2_table(58) := '725F222B652C2866756E6374696F6E2865297B7428652E746172676574292E636C6F7365737428222E6D6F6E74682D7069636B65722D7772617070657222292E6C656E6774687C7C7428652E746172676574292E636C6F7365737428222E6D6F6E74682D';
wwv_flow_api.g_varchar2_table(59) := '7069636B65722D64726F70646F776E22292E6C656E6774687C7C7628297D29292C6D2626742870292E6F6E2822636C69636B2E6D6F6E74685069636B65725F222B652C2866756E6374696F6E2865297B7428652E746172676574292E636C6F7365737428';
wwv_flow_api.g_varchar2_table(60) := '222E6D6F6E74682D7069636B65722D64726F70646F776E22292E6C656E6774687C7C7628297D29297D292C313029297D66756E6374696F6E207628297B69662873297B766172206F3D742870292E66696E6428222E6D6F6E74682D7069636B65722D6472';
wwv_flow_api.g_varchar2_table(61) := '6F70646F776E22293B6F2E616464436C6173732822636C6F73696E6722292C73657454696D656F7574282866756E6374696F6E28297B6F2E72656D6F766528292C643D6E756C6C7D292C313530292C742877696E646F77292E6F666628227363726F6C6C';
wwv_flow_api.g_varchar2_table(62) := '2E6D6F6E74685069636B65725F222B652B2220726573697A652E6D6F6E74685069636B65725F222B65292C7428646F63756D656E74292E6F66662822636C69636B2E6D6F6E74685069636B65725F222B65292C6D2626287428706172656E742E77696E64';
wwv_flow_api.g_varchar2_table(63) := '6F77292E6F666628227363726F6C6C2E6D6F6E74685069636B65725F222B652B2220726573697A652E6D6F6E74685069636B65725F222B65292C742870292E6F66662822636C69636B2E6D6F6E74685069636B65725F222B6529292C733D21317D7D6675';
wwv_flow_api.g_varchar2_table(64) := '6E6374696F6E205028297B76617220653D6E2E76616C28293B6966286526262222213D3D65297B696628636F6E736F6C652E6C6F6728224D6F6E7468207069636B65723A204E65772076616C75652064657465637465643A222C65292C75282926262828';
wwv_flow_api.g_varchar2_table(65) := '613C6C2E6D696E596561727C7C613E6C2E6D61785965617229262628613D4D6174682E6D6178286C2E6D696E596561722C4D6174682E6D696E286C2E6D6178596561722C612929292C766F696420303D3D3D637C7C6B28612C63297C7C28633D766F6964';
wwv_flow_api.g_varchar2_table(66) := '2030292C766F69642030213D3D6329297B766172206F3D6C2E6D6F6E7468735B635D2B2220222B613B692E76616C286F297D7D656C736520636F6E736F6C652E6C6F6728224D6F6E7468207069636B65723A2056616C756520636C65617265642C207570';
wwv_flow_api.g_varchar2_table(67) := '646174696E6720646973706C617922292C692E76616C282222292C613D4D6174682E6D6178286C2E6D696E596561722C4D6174682E6D696E286C2E6D6178596561722C286E65772044617465292E67657446756C6C59656172282929292C633D766F6964';
wwv_flow_api.g_varchar2_table(68) := '20307D636F6E736F6C652E6C6F6728224D6F6E7468207069636B65723A206973496E496672616D65203D222C6D292C7528292C28613C6C2E6D696E596561727C7C613E6C2E6D61785965617229262628613D4D6174682E6D6178286C2E6D696E59656172';
wwv_flow_api.g_varchar2_table(69) := '2C4D6174682E6D696E286C2E6D6178596561722C6129292C636F6E736F6C652E6C6F67282241646A75737465642073656C65637465645965617220746F2066697420636F6E73747261696E74733A222C6129292C692E6F6E2822636C69636B2E6D6F6E74';
wwv_flow_api.g_varchar2_table(70) := '685069636B65725F222B652B2220666F6375732E6D6F6E74685069636B65725F222B652C78292C722E6F6E2822636C69636B2E6D6F6E74685069636B65725F222B652C2866756E6374696F6E28297B733F7628293A7828297D29292C692E6F6E28226B65';
wwv_flow_api.g_varchar2_table(71) := '79646F776E2E6D6F6E74685069636B65725F222B652C2866756E6374696F6E2865297B32373D3D3D652E6B6579436F64653F7628293A31333D3D3D652E6B6579436F6465262628652E70726576656E7444656661756C7428292C782829297D29292C6E2E';
wwv_flow_api.g_varchar2_table(72) := '6F6E2822617065786166746572726566726573682E6D6F6E74685069636B65725F222B652C2866756E6374696F6E28297B636F6E736F6C652E6C6F6728224D6F6E7468207069636B65723A20617065786166746572726566726573682074726967676572';
wwv_flow_api.g_varchar2_table(73) := '656422292C5028297D29292C7428646F63756D656E74292E6F6E2822617065786265666F7265726566726573682E6D6F6E74685069636B65725F222B652C2223222B652C2866756E6374696F6E28297B636F6E736F6C652E6C6F6728224D6F6E74682070';
wwv_flow_api.g_varchar2_table(74) := '69636B65723A20617065786265666F7265726566726573682074726967676572656422297D29292C617065782E6974656D2E63726561746528652C7B6974656D5F747970653A224D4F4E54485F5049434B4552222C67657456616C75653A66756E637469';
wwv_flow_api.g_varchar2_table(75) := '6F6E28297B72657475726E206E2E76616C28297D2C73657456616C75653A66756E6374696F6E2865297B6E2E76616C28657C7C2222292C5028297D2C646973706C617956616C7565466F723A66756E6374696F6E2865297B69662821652972657475726E';
wwv_flow_api.g_varchar2_table(76) := '22223B766172206F3D537472696E672865292E73706C697428222D22293B69662833213D3D6F2E6C656E6774682972657475726E22223B76617220743D7061727365496E74286F5B315D2C3130292D313B72657475726E2069734E614E2874297C7C743C';
wwv_flow_api.g_varchar2_table(77) := '307C7C743E31313F22223A6C2E6D6F6E7468735B745D2B2220222B6F5B305D7D2C676574506F70757053656C6563746F723A66756E6374696F6E28297B72657475726E222E6D6F6E74682D7069636B65722D64726F70646F776E227D2C736574466F6375';
wwv_flow_api.g_varchar2_table(78) := '73546F3A697D292C77696E646F772E6D6F6E74685069636B6572496E7374616E6365735B655D3D7B64657374726F793A66756E6374696F6E28297B636F6E736F6C652E6C6F6728224D6F6E7468207069636B65723A2064657374726F79696E6720696E73';
wwv_flow_api.g_varchar2_table(79) := '74616E636520666F72222C65292C7628292C692E6F66662822636C69636B2E6D6F6E74685069636B65725F222B65292C692E6F66662822666F6375732E6D6F6E74685069636B65725F222B65292C692E6F666628226B6579646F776E2E6D6F6E74685069';
wwv_flow_api.g_varchar2_table(80) := '636B65725F222B65292C722E6F66662822636C69636B2E6D6F6E74685069636B65725F222B65292C6E2E6F66662822617065786166746572726566726573682E6D6F6E74685069636B65725F222B65292C7428646F63756D656E74292E6F666628226170';
wwv_flow_api.g_varchar2_table(81) := '65786265666F7265726566726573682E6D6F6E74685069636B65725F222B65292C7428646F63756D656E74292E6F66662822636C69636B2E6D6F6E74685069636B65725F222B65292C742877696E646F77292E6F666628227363726F6C6C2E6D6F6E7468';
wwv_flow_api.g_varchar2_table(82) := '5069636B65725F222B652B2220726573697A652E6D6F6E74685069636B65725F222B65292C6D2626287428706172656E742E77696E646F77292E6F666628227363726F6C6C2E6D6F6E74685069636B65725F222B652B2220726573697A652E6D6F6E7468';
wwv_flow_api.g_varchar2_table(83) := '5069636B65725F222B65292C742870292E6F66662822636C69636B2E6D6F6E74685069636B65725F222B6529292C742870292E66696E6428222E6D6F6E74682D7069636B65722D64726F70646F776E22292E72656D6F766528297D2C73657474696E6773';
wwv_flow_api.g_varchar2_table(84) := '3A6C2C6974656D49643A657D2C636F6E736F6C652E6C6F6728224D6F6E7468207069636B65723A20696E697469616C697A656420666F72222C652C22776974682073657474696E67733A222C6C297D77696E646F772E6D6F6E74685069636B6572496E73';
wwv_flow_api.g_varchar2_table(85) := '74616E6365733D77696E646F772E6D6F6E74685069636B6572496E7374616E6365737C7C7B7D3B';
null;
end;
/
begin
wwv_flow_api.create_plugin_file(
 p_id=>wwv_flow_api.id(227210135646586458)
,p_plugin_id=>wwv_flow_api.id(672020793900863158)
,p_file_name=>'month_picker_v4.min.js'
,p_mime_type=>'text/javascript'
,p_file_charset=>'utf-8'
,p_file_content=>wwv_flow_api.varchar2_to_blob(wwv_flow_api.g_varchar2_table)
);
end;
/
begin
wwv_flow_api.g_varchar2_table := wwv_flow_api.empty_varchar2_table;
wwv_flow_api.g_varchar2_table(1) := '2F2F20476C6F62616C20696E7374616E636520747261636B696E670D0A77696E646F772E6D6F6E74685069636B6572496E7374616E636573203D2077696E646F772E6D6F6E74685069636B6572496E7374616E636573207C7C207B7D3B0D0A0D0A66756E';
wwv_flow_api.g_varchar2_table(2) := '6374696F6E20696E69744D6F6E74685069636B6572286974656D49642C206F7074696F6E7329207B0D0A0D0A20202020636F6E736F6C652E6C6F6728224D6F6E7468205069636B6572204F7074696F6E733A222C206F7074696F6E73293B0D0A0D0A2020';
wwv_flow_api.g_varchar2_table(3) := '20207661722024203D20617065782E6A51756572793B0D0A202020207661722024696E707574203D202428272327202B206974656D4964293B202F2F2068696464656E20696E7075740D0A20202020766172202477726170706572203D2024696E707574';
wwv_flow_api.g_varchar2_table(4) := '2E636C6F7365737428272E6D6F6E74682D7069636B65722D7772617070657227293B0D0A202020207661722024627574746F6E54726967676572203D2024777261707065722E66696E6428272E612D427574746F6E2D2D63616C656E64617227293B0D0A';
wwv_flow_api.g_varchar2_table(5) := '202020207661722024646973706C6179203D202428272327202B206974656D4964202B20275F444953504C415927293B202F2F2076697369626C6520696E7075740D0A0D0A202020202F2F20436C65616E20757020616E79206578697374696E6720696E';
wwv_flow_api.g_varchar2_table(6) := '7374616E63650D0A202020206966202877696E646F772E6D6F6E74685069636B6572496E7374616E6365735B6974656D49645D29207B0D0A202020202020202077696E646F772E6D6F6E74685069636B6572496E7374616E6365735B6974656D49645D2E';
wwv_flow_api.g_varchar2_table(7) := '64657374726F7928293B0D0A202020207D0D0A0D0A202020207661722073657474696E6773203D20242E657874656E64287B0D0A20202020202020206D696E596561723A20313935302C0D0A20202020202020206D6178596561723A206E657720446174';
wwv_flow_api.g_varchar2_table(8) := '6528292E67657446756C6C596561722829202B2031302C0D0A20202020202020206D696E4D6F6E74683A20312C0D0A20202020202020206D61784D6F6E74683A2031322C0D0A20202020202020206D6F6E7468733A205B274A616E75617269272C202746';
wwv_flow_api.g_varchar2_table(9) := '65627275617269272C20274D61617274272C2027417072696C272C20274D6569272C20274A756E69272C0D0A2020202020202020202020202020202020274A756C69272C20274175677573747573272C202753657074656D626572272C20274F6B746F62';
wwv_flow_api.g_varchar2_table(10) := '6572272C20274E6F76656D626572272C2027446563656D626572275D0D0A202020207D2C206F7074696F6E73293B0D0A0D0A202020207661722069734F70656E203D2066616C73653B0D0A202020207661722073656C6563746564596561722C2073656C';
wwv_flow_api.g_varchar2_table(11) := '65637465644D6F6E74683B0D0A20202020766172202463757272656E745069636B6572203D206E756C6C3B0D0A0D0A202020202F2F20496672616D6520646574656374696F6E3A20696620776527726520696E7369646520616E2041504558206D6F6461';
wwv_flow_api.g_varchar2_table(12) := '6C206469616C6F6720696672616D652C0D0A202020202F2F207765206E65656420746F20617070656E64207468652064726F70646F776E20746F2074686520706172656E7420646F63756D656E7420746F2065736361706520636C697070696E670D0A20';
wwv_flow_api.g_varchar2_table(13) := '202020766172206973496E496672616D65203D202866756E6374696F6E2829207B0D0A2020202020202020747279207B2072657475726E2077696E646F772E73656C6620213D3D2077696E646F772E746F703B207D20636174636820286529207B207265';
wwv_flow_api.g_varchar2_table(14) := '7475726E20747275653B207D0D0A202020207D2928293B0D0A2020202076617220746172676574446F63203D206973496E496672616D65203F20706172656E742E646F63756D656E74203A20646F63756D656E743B0D0A20202020766172202474617267';
wwv_flow_api.g_varchar2_table(15) := '6574426F6479203D202428746172676574446F632E626F6479293B0D0A0D0A202020202F2F20496E6A656374206D6F6E74682D7069636B65722043535320696E746F2074686520706172656E7420646F63756D656E7420696620776527726520696E2061';
wwv_flow_api.g_varchar2_table(16) := '6E20696672616D650D0A202020202F2F202874686520706172656E7420646F65736E27742068617665206F757220706C7567696E20435353206C6F61646564290D0A20202020696620286973496E496672616D652026262021746172676574446F632E67';
wwv_flow_api.g_varchar2_table(17) := '6574456C656D656E744279496428276D6F6E74685069636B6572506F7274616C435353272929207B0D0A2020202020202020766172207374796C65456C203D20746172676574446F632E637265617465456C656D656E7428277374796C6527293B0D0A20';
wwv_flow_api.g_varchar2_table(18) := '202020202020207374796C65456C2E6964203D20276D6F6E74685069636B6572506F7274616C435353273B0D0A20202020202020207374796C65456C2E74657874436F6E74656E74203D0D0A202020202020202020202020272E6D6F6E74682D7069636B';
wwv_flow_api.g_varchar2_table(19) := '65722D64726F70646F776E2E706F7274616C207B27202B0D0A202020202020202020202020272020706F736974696F6E3A206162736F6C7574653B207A2D696E6465783A203131303030303B2077696474683A206175746F3B27202B0D0A202020202020';
wwv_flow_api.g_varchar2_table(20) := '2020202020202720206261636B67726F756E643A2077686974653B20626F726465723A2031707820736F6C696420236464643B20626F726465722D7261646975733A203470783B27202B0D0A202020202020202020202020272020626F782D736861646F';
wwv_flow_api.g_varchar2_table(21) := '773A2030203270782031307078207267626128302C302C302C302E31293B2070616464696E673A20313270783B27202B0D0A202020202020202020202020272020666F6E742D66616D696C793A20417269616C2C2073616E732D73657269663B206D696E';
wwv_flow_api.g_varchar2_table(22) := '2D77696474683A2033303070783B27202B0D0A202020202020202020202020272020616E696D6174696F6E3A2066616465496E20302E31357320656173652D6F75743B206F7061636974793A20313B207472616E73666F726D2D6F726967696E3A20746F';
wwv_flow_api.g_varchar2_table(23) := '70206C6566743B27202B0D0A202020202020202020202020277D27202B0D0A202020202020202020202020272E6D6F6E74682D7069636B65722D64726F70646F776E2E6F70656E732D757077617264207B207472616E73666F726D2D6F726967696E3A20';
wwv_flow_api.g_varchar2_table(24) := '626F74746F6D206C6566743B20626F782D736861646F773A2030202D3270782031307078207267626128302C302C302C302E31293B207D27202B0D0A202020202020202020202020272E6D6F6E74682D7069636B65722D64726F70646F776E2E636C6F73';
wwv_flow_api.g_varchar2_table(25) := '696E67207B20616E696D6174696F6E3A20666164654F757420302E31357320656173652D696E3B207D27202B0D0A202020202020202020202020272E6D6F6E74682D7069636B65722D79656172207B20646973706C61793A20666C65783B20616C69676E';
wwv_flow_api.g_varchar2_table(26) := '2D6974656D733A2063656E7465723B206A7573746966792D636F6E74656E743A2073706163652D6265747765656E3B206D617267696E2D626F74746F6D3A20313270783B2070616464696E673A203870783B206261636B67726F756E643A202366356635';
wwv_flow_api.g_varchar2_table(27) := '66353B20626F726465722D7261646975733A203470783B207D27202B0D0A202020202020202020202020272E6D6F6E74682D7069636B65722D796561722073656C656374207B2077696474683A2031323070783B20666F6E742D73697A653A2031347078';
wwv_flow_api.g_varchar2_table(28) := '3B2070616464696E673A20347078203870783B207D27202B0D0A202020202020202020202020272E6D6F6E74682D7069636B65722D6D6F6E746873207B20646973706C61793A20677269643B20677269642D74656D706C6174652D636F6C756D6E733A20';
wwv_flow_api.g_varchar2_table(29) := '72657065617428332C20316672293B206761703A203670783B207D27202B0D0A202020202020202020202020272E6D6F6E74682D7069636B65722D6D6F6E7468207B2070616464696E673A2038707820313270783B20626F726465723A2031707820736F';
wwv_flow_api.g_varchar2_table(30) := '6C696420236464643B206261636B67726F756E643A2077686974653B20626F726465722D7261646975733A203470783B20637572736F723A20706F696E7465723B20666F6E742D73697A653A20313270783B20746578742D616C69676E3A2063656E7465';
wwv_flow_api.g_varchar2_table(31) := '723B207472616E736974696F6E3A20616C6C20302E327320656173653B207D27202B0D0A202020202020202020202020272E6D6F6E74682D7069636B65722D6D6F6E74683A686F766572207B206261636B67726F756E643A20726762612832382C313132';
wwv_flow_api.g_varchar2_table(32) := '2C3131362C302E3235293B20626F726465722D636F6C6F723A20233163373037343B207D27202B0D0A202020202020202020202020272E6D6F6E74682D7069636B65722D6D6F6E74682E73656C6563746564207B206261636B67726F756E643A20233163';
wwv_flow_api.g_varchar2_table(33) := '373037343B20636F6C6F723A2077686974653B20626F726465722D636F6C6F723A20233163373037343B207D27202B0D0A202020202020202020202020272E6D6F6E74682D7069636B65722D6D6F6E74682E73656C65637465643A686F766572207B2062';
wwv_flow_api.g_varchar2_table(34) := '61636B67726F756E643A20726762612832382C3131322C3131362C302E3735293B207D27202B0D0A202020202020202020202020272E6D6F6E74682D7069636B65722D6D6F6E74682E64697361626C6564207B206F7061636974793A20302E343B206375';
wwv_flow_api.g_varchar2_table(35) := '72736F723A206E6F742D616C6C6F7765643B207D27202B0D0A20202020202020202020202027406B65796672616D65732066616465496E207B2066726F6D207B206F7061636974793A20303B207472616E73666F726D3A207363616C6528302E3938293B';
wwv_flow_api.g_varchar2_table(36) := '207D20746F207B206F7061636974793A20313B207472616E73666F726D3A207363616C652831293B207D207D27202B0D0A20202020202020202020202027406B65796672616D657320666164654F7574207B2066726F6D207B206F7061636974793A2031';
wwv_flow_api.g_varchar2_table(37) := '3B207D20746F207B206F7061636974793A20303B207D207D273B0D0A2020202020202020746172676574446F632E686561642E617070656E644368696C64287374796C65456C293B0D0A2020202020202020636F6E736F6C652E6C6F6728274D6F6E7468';
wwv_flow_api.g_varchar2_table(38) := '207069636B65723A20696E6A65637465642043535320696E746F20706172656E7420646F63756D656E7427293B0D0A202020207D0D0A0D0A20202020636F6E736F6C652E6C6F6728274D6F6E7468207069636B65723A206973496E496672616D65203D27';
wwv_flow_api.g_varchar2_table(39) := '2C206973496E496672616D65293B0D0A0D0A202020202F2F20506172736520696E697469616C2076616C75652028797979792D6D6D2D6464290D0A2020202066756E6374696F6E20706172736543757272656E7456616C75652829207B0D0A2020202020';
wwv_flow_api.g_varchar2_table(40) := '2020206966202824696E7075742E76616C282929207B0D0A202020202020202020202020766172207061727473203D2024696E7075742E76616C28292E73706C697428272D27293B0D0A2020202020202020202020206966202870617274732E6C656E67';
wwv_flow_api.g_varchar2_table(41) := '7468203D3D3D203329207B0D0A2020202020202020202020202020202073656C65637465644D6F6E7468203D207061727365496E742870617274735B315D2C20313029202D20313B0D0A2020202020202020202020202020202073656C65637465645965';
wwv_flow_api.g_varchar2_table(42) := '6172203D207061727365496E742870617274735B305D2C203130293B0D0A2020202020202020202020202020202072657475726E20747275653B0D0A2020202020202020202020207D0D0A20202020202020207D0D0A20202020202020202F2F20526573';
wwv_flow_api.g_varchar2_table(43) := '657420746F2064656661756C7473206966206E6F2076616C69642076616C7565202D2062757420656E7375726520697427732077697468696E20636F6E73747261696E74730D0A202020202020202073656C656374656459656172203D204D6174682E6D';
wwv_flow_api.g_varchar2_table(44) := '61782873657474696E67732E6D696E596561722C204D6174682E6D696E2873657474696E67732E6D6178596561722C206E6577204461746528292E67657446756C6C59656172282929293B0D0A202020202020202073656C65637465644D6F6E7468203D';
wwv_flow_api.g_varchar2_table(45) := '20756E646566696E65643B0D0A202020202020202072657475726E2066616C73653B0D0A202020207D0D0A0D0A202020202F2F2048656C7065722066756E6374696F6E20746F20636865636B206966206120796561722F6D6F6E746820636F6D62696E61';
wwv_flow_api.g_varchar2_table(46) := '74696F6E2069732076616C69640D0A2020202066756E6374696F6E20697356616C6964596561724D6F6E746828796561722C206D6F6E746829207B0D0A20202020202020202F2F20496620776527726520617420746865206D696E696D756D2079656172';
wwv_flow_api.g_varchar2_table(47) := '2C20636865636B206D696E696D756D206D6F6E74680D0A20202020202020206966202879656172203D3D3D2073657474696E67732E6D696E59656172202626206D6F6E7468202B2031203C2073657474696E67732E6D696E4D6F6E746829207B0D0A2020';
wwv_flow_api.g_varchar2_table(48) := '2020202020202020202072657475726E2066616C73653B0D0A20202020202020207D0D0A20202020202020202F2F20496620776527726520617420746865206D6178696D756D20796561722C20636865636B206D6178696D756D206D6F6E74680D0A2020';
wwv_flow_api.g_varchar2_table(49) := '2020202020206966202879656172203D3D3D2073657474696E67732E6D617859656172202626206D6F6E7468202B2031203E2073657474696E67732E6D61784D6F6E746829207B0D0A20202020202020202020202072657475726E2066616C73653B0D0A';
wwv_flow_api.g_varchar2_table(50) := '20202020202020207D0D0A202020202020202072657475726E20747275653B0D0A202020207D0D0A0D0A202020202F2F20496E697469616C2070617273650D0A20202020706172736543757272656E7456616C756528293B0D0A0D0A202020202F2F2045';
wwv_flow_api.g_varchar2_table(51) := '6E737572652073656C656374656420796561722069732077697468696E2076616C69642072616E67650D0A202020206966202873656C656374656459656172203C2073657474696E67732E6D696E59656172207C7C2073656C656374656459656172203E';
wwv_flow_api.g_varchar2_table(52) := '2073657474696E67732E6D61785965617229207B0D0A202020202020202073656C656374656459656172203D204D6174682E6D61782873657474696E67732E6D696E596561722C204D6174682E6D696E2873657474696E67732E6D6178596561722C2073';
wwv_flow_api.g_varchar2_table(53) := '656C65637465645965617229293B0D0A2020202020202020636F6E736F6C652E6C6F67282241646A75737465642073656C65637465645965617220746F2066697420636F6E73747261696E74733A222C2073656C656374656459656172293B0D0A202020';
wwv_flow_api.g_varchar2_table(54) := '207D0D0A0D0A202020202F2F2046756E6374696F6E20746F2063616C63756C617465206F7074696D616C20706F736974696F6E20666F72207468652064726F70646F776E0D0A2020202066756E6374696F6E2063616C63756C61746544726F70646F776E';
wwv_flow_api.g_varchar2_table(55) := '506F736974696F6E28247069636B657229207B0D0A2020202020202020636F6E737420696E707574203D20646F63756D656E742E676574456C656D656E7442794964286974656D4964202B20275F444953504C415927293B0D0A2020202020202020636F';
wwv_flow_api.g_varchar2_table(56) := '6E73742072656374203D20696E7075742E676574426F756E64696E67436C69656E745265637428293B0D0A2020202020202020636F6E7374207069636B6572486569676874203D20247069636B65722E6F7574657248656967687428293B0D0A0D0A2020';
wwv_flow_api.g_varchar2_table(57) := '2020202020202F2F205768656E20696E20616E20696672616D652C207765206E65656420746F207472616E736C61746520636F6F7264696E6174657320746F2074686520706172656E7420646F63756D656E742E0D0A20202020202020202F2F20726563';
wwv_flow_api.g_varchar2_table(58) := '7420676976657320757320706F736974696F6E2072656C617469766520746F2074686520696672616D652076696577706F72743B0D0A20202020202020202F2F207765206164642074686520696672616D6520656C656D656E742773206F776E206F6666';
wwv_flow_api.g_varchar2_table(59) := '73657420696E2074686520706172656E7420746F2067657420706172656E742D6162736F6C75746520636F6F7264732E0D0A202020202020202076617220696672616D654F6666736574546F70203D20302C20696672616D654F66667365744C65667420';
wwv_flow_api.g_varchar2_table(60) := '3D20303B0D0A202020202020202076617220706172656E745363726F6C6C546F70203D20302C20706172656E745363726F6C6C4C656674203D20303B0D0A20202020202020207661722065666665637469766556696577706F7274486569676874203D20';
wwv_flow_api.g_varchar2_table(61) := '77696E646F772E696E6E65724865696768743B0D0A0D0A2020202020202020696620286973496E496672616D6529207B0D0A202020202020202020202020747279207B0D0A202020202020202020202020202020202F2F2046696E64206F757220696672';
wwv_flow_api.g_varchar2_table(62) := '616D6520656C656D656E7420696E2074686520706172656E7420646F63756D656E740D0A2020202020202020202020202020202076617220696672616D65456C203D206E756C6C3B0D0A2020202020202020202020202020202076617220696672616D65';
wwv_flow_api.g_varchar2_table(63) := '73203D20706172656E742E646F63756D656E742E676574456C656D656E747342795461674E616D652827696672616D6527293B0D0A20202020202020202020202020202020666F7220287661722069203D20303B2069203C20696672616D65732E6C656E';
wwv_flow_api.g_varchar2_table(64) := '6774683B20692B2B29207B0D0A202020202020202020202020202020202020202069662028696672616D65735B695D2E636F6E74656E7457696E646F77203D3D3D2077696E646F7729207B0D0A2020202020202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(65) := '20696672616D65456C203D20696672616D65735B695D3B0D0A202020202020202020202020202020202020202020202020627265616B3B0D0A20202020202020202020202020202020202020207D0D0A202020202020202020202020202020207D0D0A20';
wwv_flow_api.g_varchar2_table(66) := '20202020202020202020202020202069662028696672616D65456C29207B0D0A202020202020202020202020202020202020202076617220696672616D6552656374203D20696672616D65456C2E676574426F756E64696E67436C69656E745265637428';
wwv_flow_api.g_varchar2_table(67) := '293B0D0A2020202020202020202020202020202020202020706172656E745363726F6C6C546F70203D20706172656E742E70616765594F6666736574207C7C20706172656E742E646F63756D656E742E646F63756D656E74456C656D656E742E7363726F';
wwv_flow_api.g_varchar2_table(68) := '6C6C546F703B0D0A2020202020202020202020202020202020202020706172656E745363726F6C6C4C656674203D20706172656E742E70616765584F6666736574207C7C20706172656E742E646F63756D656E742E646F63756D656E74456C656D656E74';
wwv_flow_api.g_varchar2_table(69) := '2E7363726F6C6C4C6566743B0D0A2020202020202020202020202020202020202020696672616D654F6666736574546F70203D20696672616D65526563742E746F70202B20706172656E745363726F6C6C546F703B0D0A20202020202020202020202020';
wwv_flow_api.g_varchar2_table(70) := '20202020202020696672616D654F66667365744C656674203D20696672616D65526563742E6C656674202B20706172656E745363726F6C6C4C6566743B0D0A20202020202020202020202020202020202020202F2F2055736520706172656E7420766965';
wwv_flow_api.g_varchar2_table(71) := '77706F727420666F722073706163652063616C63756C6174696F6E730D0A202020202020202020202020202020202020202065666665637469766556696577706F7274486569676874203D20706172656E742E696E6E65724865696768743B0D0A202020';
wwv_flow_api.g_varchar2_table(72) := '202020202020202020202020207D0D0A2020202020202020202020207D20636174636820286529207B0D0A20202020202020202020202020202020636F6E736F6C652E7761726E28274D6F6E7468207069636B65723A20636F756C64206E6F7420646574';
wwv_flow_api.g_varchar2_table(73) := '65726D696E6520696672616D65206F6666736574272C2065293B0D0A2020202020202020202020207D0D0A20202020202020207D0D0A0D0A20202020202020202F2F204162736F6C75746520706F736974696F6E20696E20746865207461726765742064';
wwv_flow_api.g_varchar2_table(74) := '6F63756D656E740D0A2020202020202020766172206162736F6C757465546F70203D20726563742E746F70202B20696672616D654F6666736574546F703B0D0A2020202020202020766172206162736F6C757465426F74746F6D203D20726563742E626F';
wwv_flow_api.g_varchar2_table(75) := '74746F6D202B20696672616D654F6666736574546F703B0D0A2020202020202020766172206162736F6C7574654C656674203D20726563742E6C656674202B20696672616D654F66667365744C6566743B0D0A0D0A20202020202020202F2F20466F7220';
wwv_flow_api.g_varchar2_table(76) := '6E6F6E2D696672616D6520636173652C207374696C6C206163636F756E7420666F72206C6F63616C207363726F6C6C0D0A202020202020202069662028216973496E496672616D6529207B0D0A202020202020202020202020766172207363726F6C6C54';
wwv_flow_api.g_varchar2_table(77) := '6F70203D2077696E646F772E70616765594F6666736574207C7C20646F63756D656E742E646F63756D656E74456C656D656E742E7363726F6C6C546F703B0D0A202020202020202020202020766172207363726F6C6C4C656674203D2077696E646F772E';
wwv_flow_api.g_varchar2_table(78) := '70616765584F6666736574207C7C20646F63756D656E742E646F63756D656E74456C656D656E742E7363726F6C6C4C6566743B0D0A2020202020202020202020206162736F6C757465546F70202B3D207363726F6C6C546F703B0D0A2020202020202020';
wwv_flow_api.g_varchar2_table(79) := '202020206162736F6C757465426F74746F6D202B3D207363726F6C6C546F703B0D0A2020202020202020202020206162736F6C7574654C656674202B3D207363726F6C6C4C6566743B0D0A20202020202020207D0D0A0D0A20202020202020202F2F2053';
wwv_flow_api.g_varchar2_table(80) := '706163652063616C63756C6174696F6E732072656C617469766520746F20746865206566666563746976652076696577706F72740D0A202020202020202076617220737061636542656C6F77203D2065666665637469766556696577706F727448656967';
wwv_flow_api.g_varchar2_table(81) := '6874202D2028726563742E746F70202B20286973496E496672616D65203F2028696672616D654F6666736574546F70202D20706172656E745363726F6C6C546F7029203A20302929202D20726563742E6865696768743B0D0A2020202020202020766172';
wwv_flow_api.g_varchar2_table(82) := '20737061636541626F7665203D20726563742E746F70202B20286973496E496672616D65203F2028696672616D654F6666736574546F70202D20706172656E745363726F6C6C546F7029203A2030293B0D0A0D0A20202020202020206C657420746F702C';
wwv_flow_api.g_varchar2_table(83) := '206C6566743B0D0A20202020202020206C6574206F70656E557077617264203D2066616C73653B0D0A0D0A202020202020202069662028737061636542656C6F77203C207069636B657248656967687420262620737061636541626F7665203E20706963';
wwv_flow_api.g_varchar2_table(84) := '6B657248656967687429207B0D0A2020202020202020202020206F70656E557077617264203D20747275653B0D0A202020202020202020202020746F70203D206162736F6C757465546F70202D207069636B6572486569676874202D20323B0D0A202020';
wwv_flow_api.g_varchar2_table(85) := '20202020207D20656C7365207B0D0A202020202020202020202020746F70203D206162736F6C757465426F74746F6D202B20323B0D0A20202020202020207D0D0A0D0A20202020202020206C656674203D206162736F6C7574654C6566743B0D0A0D0A20';
wwv_flow_api.g_varchar2_table(86) := '202020202020202F2F20426F756E6461727920636865636B7320616761696E737420706172656E742076696577706F72740D0A2020202020202020636F6E7374207069636B65725769647468203D20247069636B65722E6F75746572576964746828293B';
wwv_flow_api.g_varchar2_table(87) := '0D0A2020202020202020636F6E73742065666665637469766556696577706F72745769647468203D206973496E496672616D65203F20706172656E742E696E6E65725769647468203A2077696E646F772E696E6E657257696474683B0D0A202020202020';
wwv_flow_api.g_varchar2_table(88) := '2020696620286C656674202B207069636B65725769647468203E2065666665637469766556696577706F7274576964746829207B0D0A2020202020202020202020206C656674203D2065666665637469766556696577706F72745769647468202D207069';
wwv_flow_api.g_varchar2_table(89) := '636B65725769647468202D2031303B0D0A20202020202020207D0D0A2020202020202020696620286C656674203C20313029207B0D0A2020202020202020202020206C656674203D2031303B0D0A20202020202020207D0D0A0D0A202020202020202072';
wwv_flow_api.g_varchar2_table(90) := '657475726E207B0D0A202020202020202020202020746F703A20746F702C0D0A2020202020202020202020206C6566743A206C6566742C0D0A2020202020202020202020206F70656E5570776172643A206F70656E5570776172640D0A20202020202020';
wwv_flow_api.g_varchar2_table(91) := '207D3B0D0A202020207D0D0A0D0A202020202F2F2046756E6374696F6E20746F20706F736974696F6E207468652064726F70646F776E0D0A2020202066756E6374696F6E20706F736974696F6E44726F70646F776E28247069636B657229207B0D0A2020';
wwv_flow_api.g_varchar2_table(92) := '202020202020636F6E737420706F736974696F6E203D2063616C63756C61746544726F70646F776E506F736974696F6E28247069636B6572293B0D0A0D0A2020202020202020247069636B65722E637373287B0D0A202020202020202020202020706F73';
wwv_flow_api.g_varchar2_table(93) := '6974696F6E3A20276162736F6C757465272C0D0A202020202020202020202020746F703A20706F736974696F6E2E746F70202B20277078272C0D0A2020202020202020202020206C6566743A20706F736974696F6E2E6C656674202B20277078272C0D0A';
wwv_flow_api.g_varchar2_table(94) := '2020202020202020202020207A496E6465783A2031313030303020202F2F2041626F76652041504558206D6F64616C206469616C6F677320287E313030303030290D0A20202020202020207D293B0D0A0D0A20202020202020202F2F2041646420612063';
wwv_flow_api.g_varchar2_table(95) := '6C61737320746F20696E64696361746520646972656374696F6E20666F7220706F74656E7469616C207374796C696E670D0A2020202020202020247069636B65722E746F67676C65436C61737328276F70656E732D757077617264272C20706F73697469';
wwv_flow_api.g_varchar2_table(96) := '6F6E2E6F70656E557077617264293B0D0A0D0A2020202020202020636F6E736F6C652E6C6F672827506F736974696F6E65642064726F70646F776E3A272C20706F736974696F6E293B0D0A202020207D0D0A0D0A202020202F2F2046756E6374696F6E20';
wwv_flow_api.g_varchar2_table(97) := '746F207265706F736974696F6E2064726F70646F776E206F6E207363726F6C6C2F726573697A650D0A2020202066756E6374696F6E207265706F736974696F6E44726F70646F776E2829207B0D0A2020202020202020696620282463757272656E745069';
wwv_flow_api.g_varchar2_table(98) := '636B65722026262069734F70656E29207B0D0A202020202020202020202020706F736974696F6E44726F70646F776E282463757272656E745069636B6572293B0D0A20202020202020207D0D0A202020207D0D0A0D0A2020202066756E6374696F6E2063';
wwv_flow_api.g_varchar2_table(99) := '72656174655069636B65722829207B0D0A202020202020202076617220247069636B6572203D202428273C64697620636C6173733D226D6F6E74682D7069636B65722D64726F70646F776E20706F7274616C223E27293B0D0A0D0A20202020202020202F';
wwv_flow_api.g_varchar2_table(100) := '2F20596561722064726F70646F776E0D0A2020202020202020766172202479656172436F6E7461696E6572203D202428273C64697620636C6173733D226D6F6E74682D7069636B65722D79656172223E27293B0D0A0D0A20202020202020202F2F204164';
wwv_flow_api.g_varchar2_table(101) := '64206C6162656C20666F7220796561722064726F70646F776E0D0A20202020202020207661722024796561724C6162656C203D202428273C6C6162656C20666F723D227965617253656C656374223E4A6161723C2F6C6162656C3E27293B0D0A0D0A2020';
wwv_flow_api.g_varchar2_table(102) := '20202020202076617220247965617253656C656374203D202428273C73656C65637420636C6173733D22612D446174655069636B65722D7965617220617065782D6974656D2D73656C656374223E27293B0D0A0D0A2020202020202020666F7220287661';
wwv_flow_api.g_varchar2_table(103) := '722079203D2073657474696E67732E6D696E596561723B2079203C3D2073657474696E67732E6D6178596561723B20792B2B29207B0D0A20202020202020202020202076617220246F7074696F6E203D202428273C6F7074696F6E3E27292E76616C2879';
wwv_flow_api.g_varchar2_table(104) := '292E746578742879293B0D0A2020202020202020202020206966202879203D3D3D2073656C65637465645965617229207B0D0A20202020202020202020202020202020246F7074696F6E2E70726F70282773656C6563746564272C2074727565293B0D0A';
wwv_flow_api.g_varchar2_table(105) := '2020202020202020202020207D0D0A202020202020202020202020247965617253656C6563742E617070656E6428246F7074696F6E293B0D0A20202020202020207D0D0A0D0A20202020202020202479656172436F6E7461696E65722E617070656E6428';
wwv_flow_api.g_varchar2_table(106) := '24796561724C6162656C293B2020202F2F20417070656E64206C6162656C2066697273740D0A20202020202020202479656172436F6E7461696E65722E617070656E6428247965617253656C656374293B0D0A2020202020202020247069636B65722E61';
wwv_flow_api.g_varchar2_table(107) := '7070656E64282479656172436F6E7461696E6572293B0D0A0D0A20202020202020202F2F204D6F6E746820677269640D0A202020202020202076617220246D6F6E746847726964203D202428273C64697620636C6173733D226D6F6E74682D7069636B65';
wwv_flow_api.g_varchar2_table(108) := '722D6D6F6E746873223E27293B0D0A2020202020202020666F7220287661722069203D20303B2069203C2031323B20692B2B29207B0D0A20202020202020202020202076617220246D6F6E7468203D202428273C627574746F6E20747970653D22627574';
wwv_flow_api.g_varchar2_table(109) := '746F6E2220636C6173733D226D6F6E74682D7069636B65722D6D6F6E74682220646174612D6D6F6E74683D2227202B2069202B2027223E27293B0D0A202020202020202020202020246D6F6E74682E746578742873657474696E67732E6D6F6E7468735B';
wwv_flow_api.g_varchar2_table(110) := '695D293B0D0A0D0A2020202020202020202020206966202873656C65637465644D6F6E7468203D3D3D20692026262073656C656374656459656172203D3D3D207061727365496E7428247965617253656C6563742E76616C28292C2031302929207B0D0A';
wwv_flow_api.g_varchar2_table(111) := '20202020202020202020202020202020246D6F6E74682E616464436C617373282773656C656374656427293B0D0A2020202020202020202020207D0D0A0D0A202020202020202020202020246D6F6E7468477269642E617070656E6428246D6F6E746829';
wwv_flow_api.g_varchar2_table(112) := '3B0D0A20202020202020207D0D0A2020202020202020247069636B65722E617070656E6428246D6F6E746847726964293B0D0A0D0A20202020202020202F2F20417070656E6420746F2074617267657420626F64792028706172656E7420646F63756D65';
wwv_flow_api.g_varchar2_table(113) := '6E7420696620696E20696672616D652920736F2077652063616E206D6561737572652069740D0A202020202020202024746172676574426F64792E617070656E6428247069636B6572293B0D0A0D0A20202020202020202F2F20506F736974696F6E2074';
wwv_flow_api.g_varchar2_table(114) := '68652064726F70646F776E0D0A2020202020202020706F736974696F6E44726F70646F776E28247069636B6572293B0D0A0D0A20202020202020202F2F2053746F7265207265666572656E636520746F2063757272656E74207069636B65720D0A202020';
wwv_flow_api.g_varchar2_table(115) := '20202020202463757272656E745069636B6572203D20247069636B65723B0D0A0D0A202020202020202066756E6374696F6E207570646174654D6F6E7468417661696C6162696C697479287965617229207B0D0A202020202020202020202020636F6E73';
wwv_flow_api.g_varchar2_table(116) := '6F6C652E6C6F6728225570646174696E67206D6F6E746820617661696C6162696C69747920666F7220796561723A222C20796561722C2022636F6E73747261696E74733A222C207B0D0A202020202020202020202020202020206D696E596561723A2073';
wwv_flow_api.g_varchar2_table(117) := '657474696E67732E6D696E596561722C0D0A202020202020202020202020202020206D6178596561723A2073657474696E67732E6D6178596561722C0D0A202020202020202020202020202020206D696E4D6F6E74683A2073657474696E67732E6D696E';
wwv_flow_api.g_varchar2_table(118) := '4D6F6E74682C0D0A202020202020202020202020202020206D61784D6F6E74683A2073657474696E67732E6D61784D6F6E74680D0A2020202020202020202020207D293B0D0A0D0A202020202020202020202020246D6F6E7468477269642E66696E6428';
wwv_flow_api.g_varchar2_table(119) := '272E6D6F6E74682D7069636B65722D6D6F6E746827292E656163682866756E6374696F6E202829207B0D0A20202020202020202020202020202020766172206D6F6E7468203D207061727365496E7428242874686973292E6461746128276D6F6E746827';
wwv_flow_api.g_varchar2_table(120) := '292C203130293B0D0A2020202020202020202020202020202076617220697344697361626C6564203D2021697356616C6964596561724D6F6E746828796561722C206D6F6E7468293B0D0A0D0A20202020202020202020202020202020636F6E736F6C65';
wwv_flow_api.g_varchar2_table(121) := '2E6C6F6728224D6F6E7468222C206D6F6E7468202B20312C2022696E2079656172222C20796561722C20226973222C20697344697361626C6564203F202264697361626C656422203A2022656E61626C656422293B0D0A0D0A2020202020202020202020';
wwv_flow_api.g_varchar2_table(122) := '2020202020242874686973292E70726F70282764697361626C6564272C20697344697361626C6564293B0D0A20202020202020202020202020202020242874686973292E746F67676C65436C617373282764697361626C6564272C20697344697361626C';
wwv_flow_api.g_varchar2_table(123) := '6564293B0D0A2020202020202020202020207D293B0D0A20202020202020207D0D0A0D0A20202020202020202F2F205365742074686520796561722064726F70646F776E20746F2074686520636F7272656374207965617220616E642075706461746520';
wwv_flow_api.g_varchar2_table(124) := '73656C6563746564596561720D0A2020202020202020247965617253656C6563742E76616C2873656C656374656459656172293B0D0A0D0A20202020202020202F2F20496E697469616C2073746174650D0A20202020202020207570646174654D6F6E74';
wwv_flow_api.g_varchar2_table(125) := '68417661696C6162696C6974792873656C656374656459656172293B0D0A0D0A20202020202020202F2F204576656E742068616E646C6572730D0A2020202020202020247965617253656C6563742E6F6E28276368616E6765272C2066756E6374696F6E';
wwv_flow_api.g_varchar2_table(126) := '202829207B0D0A202020202020202020202020766172206E657759656172203D207061727365496E7428242874686973292E76616C28292C203130293B0D0A202020202020202020202020636F6E736F6C652E6C6F67282259656172206368616E676564';
wwv_flow_api.g_varchar2_table(127) := '2066726F6D222C2073656C6563746564596561722C2022746F222C206E657759656172293B0D0A20202020202020202020202073656C656374656459656172203D206E6577596561723B0D0A0D0A2020202020202020202020202F2F20416C7761797320';
wwv_flow_api.g_varchar2_table(128) := '636C656172206D6F6E74682073656C656374696F6E207768656E2079656172206368616E67657320E2809420666F726365207573657220746F2072652D73656C6563740D0A202020202020202020202020636F6E736F6C652E6C6F672822436C65617269';
wwv_flow_api.g_varchar2_table(129) := '6E67206D6F6E74682073656C656374696F6E2064756520746F2079656172206368616E676522293B0D0A20202020202020202020202073656C65637465644D6F6E7468203D20756E646566696E65643B0D0A202020202020202020202020246D6F6E7468';
wwv_flow_api.g_varchar2_table(130) := '477269642E66696E6428272E6D6F6E74682D7069636B65722D6D6F6E746827292E72656D6F7665436C617373282773656C656374656427293B0D0A0D0A2020202020202020202020202F2F20436C656172207468652068696464656E2076616C75652061';
wwv_flow_api.g_varchar2_table(131) := '6E6420646973706C617920736F206E6F207374616C6520646174652067657473207375626D69747465642E0D0A2020202020202020202020202F2F205669612073657456616C75652C207A6F646174204150455820686574206368616E67652D6576656E';
wwv_flow_api.g_varchar2_table(132) := '7420767575727420656E206D65656C756973746572656E64650D0A2020202020202020202020202F2F2064796E616D696320616374696F6E7320776574656E2064617420686574206974656D206C6565672069732E0D0A20202020202020202020202061';
wwv_flow_api.g_varchar2_table(133) := '7065782E6974656D286974656D4964292E73657456616C7565282727293B0D0A0D0A2020202020202020202020207570646174654D6F6E7468417661696C6162696C6974792873656C656374656459656172293B0D0A20202020202020207D293B0D0A0D';
wwv_flow_api.g_varchar2_table(134) := '0A2020202020202020246D6F6E7468477269642E6F6E2827636C69636B272C20272E6D6F6E74682D7069636B65722D6D6F6E74683A6E6F74282E64697361626C656429272C2066756E6374696F6E20286529207B0D0A202020202020202020202020652E';
wwv_flow_api.g_varchar2_table(135) := '70726576656E7444656661756C7428293B0D0A20202020202020202020202073656C65637465644D6F6E7468203D207061727365496E7428242874686973292E6461746128276D6F6E746827292C203130293B0D0A0D0A20202020202020202020202063';
wwv_flow_api.g_varchar2_table(136) := '6F6E736F6C652E6C6F6728224D6F6E74682073656C65637465643A222C2073656C65637465644D6F6E7468202B20312C2022666F7220796561723A222C2073656C656374656459656172293B0D0A0D0A202020202020202020202020246D6F6E74684772';
wwv_flow_api.g_varchar2_table(137) := '69642E66696E6428272E6D6F6E74682D7069636B65722D6D6F6E746827292E72656D6F7665436C617373282773656C656374656427293B0D0A202020202020202020202020242874686973292E616464436C617373282773656C656374656427293B0D0A';
wwv_flow_api.g_varchar2_table(138) := '0D0A202020202020202020202020766172206D6F6E7468537472203D202873656C65637465644D6F6E7468202B2031292E746F537472696E6728292E706164537461727428322C20273027293B0D0A202020202020202020202020766172206869646465';
wwv_flow_api.g_varchar2_table(139) := '6E56616C7565203D2073656C656374656459656172202B20272D27202B206D6F6E7468537472202B20272D3031273B0D0A0D0A202020202020202020202020636F6E736F6C652E6C6F67282253657474696E672076616C75653A222C2068696464656E56';
wwv_flow_api.g_varchar2_table(140) := '616C7565293B0D0A0D0A2020202020202020202020202F2F2045C3A96E20776567206E6161722062756974656E3A2073657456616C7565207A65742064652077616172646520656E20686574207A69636874626172652076656C642C0D0A202020202020';
wwv_flow_api.g_varchar2_table(141) := '2020202020202F2F2041504558207675757274207A656C6620686574206368616E67652D6576656E742E204465206F75646520636F64652064656564206461742064726965206B6565720D0A2020202020202020202020202F2F202876616C28292E7472';
wwv_flow_api.g_varchar2_table(142) := '69676765722C2024646973706C61792E76616C2C2073657456616C7565202B2072656672657368292C2077616172646F6F722065656E0D0A2020202020202020202020202F2F2064796E616D696320616374696F6E206F70206368616E67652064756262';
wwv_flow_api.g_varchar2_table(143) := '656C206B6F6E20767572656E2E0D0A202020202020202020202020617065782E6974656D286974656D4964292E73657456616C75652868696464656E56616C7565293B0D0A0D0A202020202020202020202020636C6F73655069636B657228293B0D0A20';
wwv_flow_api.g_varchar2_table(144) := '202020202020207D293B0D0A0D0A202020202020202072657475726E20247069636B65723B0D0A202020207D0D0A0D0A2020202066756E6374696F6E206F70656E5069636B65722829207B0D0A20202020202020206966202869734F70656E2920726574';
wwv_flow_api.g_varchar2_table(145) := '75726E3B0D0A20202020202020202F2F2052656D6F766520616E79206578697374696E672064726F70646F776E732066726F6D207468652074617267657420646F63756D656E740D0A20202020202020202428746172676574446F63292E66696E642827';
wwv_flow_api.g_varchar2_table(146) := '2E6D6F6E74682D7069636B65722D64726F70646F776E27292E72656D6F766528293B0D0A20202020202020206372656174655069636B657228293B0D0A202020202020202069734F70656E203D20747275653B0D0A0D0A20202020202020202F2F204164';
wwv_flow_api.g_varchar2_table(147) := '64207363726F6C6C20616E6420726573697A65206C697374656E657273206F6E20626F74682077696E646F777320666F72207265706F736974696F6E696E670D0A2020202020202020242877696E646F77292E6F6E28277363726F6C6C2E6D6F6E746850';
wwv_flow_api.g_varchar2_table(148) := '69636B65725F27202B206974656D4964202B202720726573697A652E6D6F6E74685069636B65725F27202B206974656D49642C207265706F736974696F6E44726F70646F776E293B0D0A2020202020202020696620286973496E496672616D6529207B0D';
wwv_flow_api.g_varchar2_table(149) := '0A2020202020202020202020202428706172656E742E77696E646F77292E6F6E28277363726F6C6C2E6D6F6E74685069636B65725F27202B206974656D4964202B202720726573697A652E6D6F6E74685069636B65725F27202B206974656D49642C2072';
wwv_flow_api.g_varchar2_table(150) := '65706F736974696F6E44726F70646F776E293B0D0A20202020202020207D0D0A0D0A202020202020202073657454696D656F75742866756E6374696F6E202829207B0D0A2020202020202020202020202F2F20436C69636B2D6F757473696465206C6973';
wwv_flow_api.g_varchar2_table(151) := '74656E6572206F6E2074686520696672616D65277320646F63756D656E740D0A2020202020202020202020202428646F63756D656E74292E6F6E2827636C69636B2E6D6F6E74685069636B65725F27202B206974656D49642C2066756E6374696F6E2028';
wwv_flow_api.g_varchar2_table(152) := '6529207B0D0A20202020202020202020202020202020696620280D0A2020202020202020202020202020202020202020212428652E746172676574292E636C6F7365737428272E6D6F6E74682D7069636B65722D7772617070657227292E6C656E677468';
wwv_flow_api.g_varchar2_table(153) := '2026260D0A2020202020202020202020202020202020202020212428652E746172676574292E636C6F7365737428272E6D6F6E74682D7069636B65722D64726F70646F776E27292E6C656E6774680D0A2020202020202020202020202020202029207B0D';
wwv_flow_api.g_varchar2_table(154) := '0A2020202020202020202020202020202020202020636C6F73655069636B657228293B0D0A202020202020202020202020202020207D0D0A2020202020202020202020207D293B0D0A2020202020202020202020202F2F20416C736F206C697374656E20';
wwv_flow_api.g_varchar2_table(155) := '6F6E2074686520706172656E7420646F63756D656E74202864726F70646F776E206C69766573207468657265207768656E20696E20696672616D65290D0A202020202020202020202020696620286973496E496672616D6529207B0D0A20202020202020';
wwv_flow_api.g_varchar2_table(156) := '2020202020202020202428746172676574446F63292E6F6E2827636C69636B2E6D6F6E74685069636B65725F27202B206974656D49642C2066756E6374696F6E20286529207B0D0A20202020202020202020202020202020202020206966202821242865';
wwv_flow_api.g_varchar2_table(157) := '2E746172676574292E636C6F7365737428272E6D6F6E74682D7069636B65722D64726F70646F776E27292E6C656E67746829207B0D0A202020202020202020202020202020202020202020202020636C6F73655069636B657228293B0D0A202020202020';
wwv_flow_api.g_varchar2_table(158) := '20202020202020202020202020207D0D0A202020202020202020202020202020207D293B0D0A2020202020202020202020207D0D0A20202020202020207D2C203130293B0D0A202020207D0D0A0D0A2020202066756E6374696F6E20636C6F7365506963';
wwv_flow_api.g_varchar2_table(159) := '6B65722829207B0D0A2020202020202020696620282169734F70656E292072657475726E3B0D0A0D0A202020202020202076617220247069636B6572203D202428746172676574446F63292E66696E6428272E6D6F6E74682D7069636B65722D64726F70';
wwv_flow_api.g_varchar2_table(160) := '646F776E27293B0D0A2020202020202020247069636B65722E616464436C6173732827636C6F73696E6727293B0D0A0D0A202020202020202073657454696D656F75742866756E6374696F6E202829207B0D0A202020202020202020202020247069636B';
wwv_flow_api.g_varchar2_table(161) := '65722E72656D6F766528293B0D0A2020202020202020202020202463757272656E745069636B6572203D206E756C6C3B0D0A20202020202020207D2C20313530293B0D0A0D0A20202020202020202F2F2052656D6F7665207363726F6C6C20616E642072';
wwv_flow_api.g_varchar2_table(162) := '6573697A65206C697374656E6572732066726F6D20626F74682077696E646F77730D0A2020202020202020242877696E646F77292E6F666628277363726F6C6C2E6D6F6E74685069636B65725F27202B206974656D4964202B202720726573697A652E6D';
wwv_flow_api.g_varchar2_table(163) := '6F6E74685069636B65725F27202B206974656D4964293B0D0A20202020202020202428646F63756D656E74292E6F66662827636C69636B2E6D6F6E74685069636B65725F27202B206974656D4964293B0D0A2020202020202020696620286973496E4966';
wwv_flow_api.g_varchar2_table(164) := '72616D6529207B0D0A2020202020202020202020202428706172656E742E77696E646F77292E6F666628277363726F6C6C2E6D6F6E74685069636B65725F27202B206974656D4964202B202720726573697A652E6D6F6E74685069636B65725F27202B20';
wwv_flow_api.g_varchar2_table(165) := '6974656D4964293B0D0A2020202020202020202020202428746172676574446F63292E6F66662827636C69636B2E6D6F6E74685069636B65725F27202B206974656D4964293B0D0A20202020202020207D0D0A202020202020202069734F70656E203D20';
wwv_flow_api.g_varchar2_table(166) := '66616C73653B0D0A202020207D0D0A0D0A202020202F2F20436C65616E75702066756E6374696F6E0D0A2020202066756E6374696F6E2064657374726F792829207B0D0A2020202020202020636F6E736F6C652E6C6F6728274D6F6E7468207069636B65';
wwv_flow_api.g_varchar2_table(167) := '723A2064657374726F79696E6720696E7374616E636520666F72272C206974656D4964293B0D0A2020202020202020636C6F73655069636B657228293B0D0A0D0A20202020202020202F2F2052656D6F766520616C6C206576656E74206C697374656E65';
wwv_flow_api.g_varchar2_table(168) := '72730D0A202020202020202024646973706C61792E6F66662827636C69636B2E6D6F6E74685069636B65725F27202B206974656D4964293B0D0A202020202020202024646973706C61792E6F66662827666F6375732E6D6F6E74685069636B65725F2720';
wwv_flow_api.g_varchar2_table(169) := '2B206974656D4964293B0D0A202020202020202024646973706C61792E6F666628276B6579646F776E2E6D6F6E74685069636B65725F27202B206974656D4964293B0D0A202020202020202024627574746F6E547269676765722E6F66662827636C6963';
wwv_flow_api.g_varchar2_table(170) := '6B2E6D6F6E74685069636B65725F27202B206974656D4964293B0D0A202020202020202024696E7075742E6F66662827617065786166746572726566726573682E6D6F6E74685069636B65725F27202B206974656D4964293B0D0A202020202020202024';
wwv_flow_api.g_varchar2_table(171) := '28646F63756D656E74292E6F66662827617065786265666F7265726566726573682E6D6F6E74685069636B65725F27202B206974656D4964293B0D0A20202020202020202428646F63756D656E74292E6F66662827636C69636B2E6D6F6E74685069636B';
wwv_flow_api.g_varchar2_table(172) := '65725F27202B206974656D4964293B0D0A2020202020202020242877696E646F77292E6F666628277363726F6C6C2E6D6F6E74685069636B65725F27202B206974656D4964202B202720726573697A652E6D6F6E74685069636B65725F27202B20697465';
wwv_flow_api.g_varchar2_table(173) := '6D4964293B0D0A2020202020202020696620286973496E496672616D6529207B0D0A2020202020202020202020202428706172656E742E77696E646F77292E6F666628277363726F6C6C2E6D6F6E74685069636B65725F27202B206974656D4964202B20';
wwv_flow_api.g_varchar2_table(174) := '2720726573697A652E6D6F6E74685069636B65725F27202B206974656D4964293B0D0A2020202020202020202020202428746172676574446F63292E6F66662827636C69636B2E6D6F6E74685069636B65725F27202B206974656D4964293B0D0A202020';
wwv_flow_api.g_varchar2_table(175) := '20202020207D0D0A0D0A20202020202020202F2F2052656D6F766520616E79206F70656E207069636B65722064726F70646F776E732066726F6D2074617267657420646F63756D656E740D0A20202020202020202428746172676574446F63292E66696E';
wwv_flow_api.g_varchar2_table(176) := '6428272E6D6F6E74682D7069636B65722D64726F70646F776E27292E72656D6F766528293B0D0A202020207D0D0A0D0A202020202F2F204576656E742062696E64696E67732077697468206E616D65737061636564206576656E747320666F7220636C65';
wwv_flow_api.g_varchar2_table(177) := '616E75700D0A2020202024646973706C61792E6F6E2827636C69636B2E6D6F6E74685069636B65725F27202B206974656D4964202B202720666F6375732E6D6F6E74685069636B65725F27202B206974656D49642C206F70656E5069636B6572293B0D0A';
wwv_flow_api.g_varchar2_table(178) := '2020202024627574746F6E547269676765722E6F6E2827636C69636B2E6D6F6E74685069636B65725F27202B206974656D49642C2066756E6374696F6E202829207B0D0A202020202020202069734F70656E203F20636C6F73655069636B65722829203A';
wwv_flow_api.g_varchar2_table(179) := '206F70656E5069636B657228293B0D0A202020207D293B0D0A0D0A2020202024646973706C61792E6F6E28276B6579646F776E2E6D6F6E74685069636B65725F27202B206974656D49642C2066756E6374696F6E20286529207B0D0A2020202020202020';
wwv_flow_api.g_varchar2_table(180) := '69662028652E6B6579436F6465203D3D3D2032372920636C6F73655069636B657228293B0D0A2020202020202020656C73652069662028652E6B6579436F6465203D3D3D20313329207B0D0A202020202020202020202020652E70726576656E74446566';
wwv_flow_api.g_varchar2_table(181) := '61756C7428293B0D0A2020202020202020202020206F70656E5069636B657228293B0D0A20202020202020207D0D0A202020207D293B0D0A0D0A202020202F2F2048616E646C6520415045582072656672657368206576656E74732077697468206E616D';
wwv_flow_api.g_varchar2_table(182) := '65737061636564206576656E74730D0A2020202024696E7075742E6F6E2827617065786166746572726566726573682E6D6F6E74685069636B65725F27202B206974656D49642C2066756E6374696F6E2829207B0D0A2020202020202020636F6E736F6C';
wwv_flow_api.g_varchar2_table(183) := '652E6C6F6728274D6F6E7468207069636B65723A20617065786166746572726566726573682074726967676572656427293B0D0A202020202020202068616E646C6556616C75654368616E676528293B0D0A202020207D293B0D0A0D0A202020202F2F20';
wwv_flow_api.g_varchar2_table(184) := '46756E6374696F6E20746F2068616E646C652076616C7565206368616E67657320616E642075706461746520646973706C61790D0A2020202066756E6374696F6E2068616E646C6556616C75654368616E67652829207B0D0A2020202020202020766172';
wwv_flow_api.g_varchar2_table(185) := '2063757272656E7456616C7565203D2024696E7075742E76616C28293B0D0A0D0A2020202020202020696620282163757272656E7456616C7565207C7C2063757272656E7456616C7565203D3D3D20272729207B0D0A2020202020202020202020202F2F';
wwv_flow_api.g_varchar2_table(186) := '2056616C75652077617320636C65617265640D0A202020202020202020202020636F6E736F6C652E6C6F6728274D6F6E7468207069636B65723A2056616C756520636C65617265642C207570646174696E6720646973706C617927293B0D0A2020202020';
wwv_flow_api.g_varchar2_table(187) := '2020202020202024646973706C61792E76616C282727293B0D0A20202020202020202020202073656C656374656459656172203D204D6174682E6D61782873657474696E67732E6D696E596561722C204D6174682E6D696E2873657474696E67732E6D61';
wwv_flow_api.g_varchar2_table(188) := '78596561722C206E6577204461746528292E67657446756C6C59656172282929293B0D0A20202020202020202020202073656C65637465644D6F6E7468203D20756E646566696E65643B0D0A20202020202020207D20656C7365207B0D0A202020202020';
wwv_flow_api.g_varchar2_table(189) := '2020202020202F2F2056616C7565207761732073657420746F20736F6D657468696E67206E65770D0A202020202020202020202020636F6E736F6C652E6C6F6728274D6F6E7468207069636B65723A204E65772076616C75652064657465637465643A27';
wwv_flow_api.g_varchar2_table(190) := '2C2063757272656E7456616C7565293B0D0A20202020202020202020202069662028706172736543757272656E7456616C7565282929207B0D0A202020202020202020202020202020202F2F2056616C696461746520746865207061727365642076616C';
wwv_flow_api.g_varchar2_table(191) := '756573206172652077697468696E20636F6E73747261696E74730D0A202020202020202020202020202020206966202873656C656374656459656172203C2073657474696E67732E6D696E59656172207C7C2073656C656374656459656172203E207365';
wwv_flow_api.g_varchar2_table(192) := '7474696E67732E6D61785965617229207B0D0A202020202020202020202020202020202020202073656C656374656459656172203D204D6174682E6D61782873657474696E67732E6D696E596561722C204D6174682E6D696E2873657474696E67732E6D';
wwv_flow_api.g_varchar2_table(193) := '6178596561722C2073656C65637465645965617229293B0D0A202020202020202020202020202020207D0D0A202020202020202020202020202020206966202873656C65637465644D6F6E746820213D3D20756E646566696E6564202626202169735661';
wwv_flow_api.g_varchar2_table(194) := '6C6964596561724D6F6E74682873656C6563746564596561722C2073656C65637465644D6F6E74682929207B0D0A202020202020202020202020202020202020202073656C65637465644D6F6E7468203D20756E646566696E65643B0D0A202020202020';
wwv_flow_api.g_varchar2_table(195) := '202020202020202020207D0D0A0D0A202020202020202020202020202020202F2F2055706461746520646973706C6179207769746820666F726D61747465642076616C75650D0A202020202020202020202020202020206966202873656C65637465644D';
wwv_flow_api.g_varchar2_table(196) := '6F6E746820213D3D20756E646566696E656429207B0D0A202020202020202020202020202020202020202076617220646973706C617956616C7565203D2073657474696E67732E6D6F6E7468735B73656C65637465644D6F6E74685D202B20272027202B';
wwv_flow_api.g_varchar2_table(197) := '2073656C6563746564596561723B0D0A202020202020202020202020202020202020202024646973706C61792E76616C28646973706C617956616C7565293B0D0A202020202020202020202020202020207D0D0A2020202020202020202020207D0D0A20';
wwv_flow_api.g_varchar2_table(198) := '202020202020207D0D0A202020207D0D0A0D0A202020202F2F204C697374656E20666F7220415045582064796E616D696320616374696F6E732074686174206D6967687420636C65617220746865206974656D0D0A202020202428646F63756D656E7429';
wwv_flow_api.g_varchar2_table(199) := '2E6F6E2827617065786265666F7265726566726573682E6D6F6E74685069636B65725F27202B206974656D49642C20272327202B206974656D49642C2066756E6374696F6E2829207B0D0A2020202020202020636F6E736F6C652E6C6F6728274D6F6E74';
wwv_flow_api.g_varchar2_table(200) := '68207069636B65723A20617065786265666F7265726566726573682074726967676572656427293B0D0A202020207D293B0D0A0D0A202020202F2F2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D';
wwv_flow_api.g_varchar2_table(201) := '2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D0D0A202020202F2F204974656D2D696E7465726661636520726567697374726572656E2E0D0A202020202F2F0D0A202020202F2F205A6F6E6465722064657A65207265';
wwv_flow_api.g_varchar2_table(202) := '67697374726174696520626568616E64656C742041504558206865742068696464656E20696E70757420616C732065656E206765776F6F6E0D0A202020202F2F2074656B737476656C643A2065656E2070726F6772616D6D617469736368652073657456';
wwv_flow_api.g_varchar2_table(203) := '616C7565207A65742064616E2077656C206465207761617264652C206D616172206E6965740D0A202020202F2F20686574207A69636874626172652076656C642E20446174207669656C206F702062696A2073657456616C7565206D6574206F6E646572';
wwv_flow_api.g_varchar2_table(204) := '6472756B74206368616E67652D6576656E742C0D0A202020202F2F2077616E7420646520706C7567696E2068696E67207A696A6E20646973706C61796C6F676963612061616E206461747A656C666465206576656E742E0D0A202020202F2F2D2D2D2D2D';
wwv_flow_api.g_varchar2_table(205) := '2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D2D0D0A20202020617065782E6974656D2E637265617465286974656D49642C20';
wwv_flow_api.g_varchar2_table(206) := '7B0D0A20202020202020206974656D5F747970653A20274D4F4E54485F5049434B4552272C0D0A0D0A202020202020202067657456616C75653A2066756E6374696F6E202829207B0D0A20202020202020202020202072657475726E2024696E7075742E';
wwv_flow_api.g_varchar2_table(207) := '76616C28293B0D0A20202020202020207D2C0D0A0D0A20202020202020202F2F20446520646572646520706172616D65746572202873757070726573734368616E67654576656E7429206E65676572656E207765206265777573743A20415045580D0A20';
wwv_flow_api.g_varchar2_table(208) := '202020202020202F2F20767575727420686574206368616E67652D6576656E74207A656C662C20766F6C67656E732064696520706172616D657465722E2057696A207A657474656E0D0A20202020202020202F2F20616C6C65656E206465207761617264';
wwv_flow_api.g_varchar2_table(209) := '6520656E206C6174656E2068616E646C6556616C75654368616E67652068657420646973706C61792062696A7765726B656E2E0D0A202020202020202073657456616C75653A2066756E6374696F6E20287056616C756529207B0D0A2020202020202020';
wwv_flow_api.g_varchar2_table(210) := '2020202024696E7075742E76616C287056616C7565207C7C202727293B0D0A20202020202020202020202068616E646C6556616C75654368616E676528293B0D0A20202020202020207D2C0D0A0D0A2020202020202020646973706C617956616C756546';
wwv_flow_api.g_varchar2_table(211) := '6F723A2066756E6374696F6E20287056616C756529207B0D0A20202020202020202020202069662028217056616C756529207B0D0A2020202020202020202020202020202072657475726E2027273B0D0A2020202020202020202020207D0D0A20202020';
wwv_flow_api.g_varchar2_table(212) := '20202020202020207661722064656C656E203D20537472696E67287056616C7565292E73706C697428272D27293B0D0A2020202020202020202020206966202864656C656E2E6C656E67746820213D3D203329207B0D0A20202020202020202020202020';
wwv_flow_api.g_varchar2_table(213) := '20202072657475726E2027273B0D0A2020202020202020202020207D0D0A202020202020202020202020766172206D61616E64496E646578203D207061727365496E742864656C656E5B315D2C20313029202D20313B0D0A202020202020202020202020';
wwv_flow_api.g_varchar2_table(214) := '6966202869734E614E286D61616E64496E64657829207C7C206D61616E64496E646578203C2030207C7C206D61616E64496E646578203E20313129207B0D0A2020202020202020202020202020202072657475726E2027273B0D0A202020202020202020';
wwv_flow_api.g_varchar2_table(215) := '2020207D0D0A20202020202020202020202072657475726E2073657474696E67732E6D6F6E7468735B6D61616E64496E6465785D202B20272027202B2064656C656E5B305D3B0D0A20202020202020207D2C0D0A0D0A20202020202020202F2F20446520';
wwv_flow_api.g_varchar2_table(216) := '64726F70646F776E2068616E6774206C6F7320696E20646520626F647920286F6620696E2068657420706172656E742D646F63756D656E742062696E6E656E0D0A20202020202020202F2F2065656E206D6F64616C292E2045656E20496E746572616374';
wwv_flow_api.g_varchar2_table(217) := '6976652047726964206D6F657420776574656E20776161722068696A207374616174206F6D2064650D0A20202020202020202F2F20666F63757320636F72726563742061662074652068616E64656C656E2E0D0A2020202020202020676574506F707570';
wwv_flow_api.g_varchar2_table(218) := '53656C6563746F723A2066756E6374696F6E202829207B0D0A20202020202020202020202072657475726E20272E6D6F6E74682D7069636B65722D64726F70646F776E273B0D0A20202020202020207D2C0D0A0D0A20202020202020202F2F20466F6375';
wwv_flow_api.g_varchar2_table(219) := '7320686F6F7274206E61617220686574207A69636874626172652076656C64207465206761616E2C206E696574206E616172206865742068696464656E0D0A20202020202020202F2F20696E707574206D6574206465206974656D6E61616D20616C7320';
wwv_flow_api.g_varchar2_table(220) := '69642E0D0A2020202020202020736574466F637573546F3A2024646973706C61790D0A202020207D293B0D0A0D0A202020202F2F2053746F726520696E7374616E636520666F7220636C65616E75700D0A2020202077696E646F772E6D6F6E7468506963';
wwv_flow_api.g_varchar2_table(221) := '6B6572496E7374616E6365735B6974656D49645D203D207B0D0A202020202020202064657374726F793A2064657374726F792C0D0A202020202020202073657474696E67733A2073657474696E67732C0D0A20202020202020206974656D49643A206974';
wwv_flow_api.g_varchar2_table(222) := '656D49640D0A202020207D3B0D0A0D0A20202020636F6E736F6C652E6C6F6728274D6F6E7468207069636B65723A20696E697469616C697A656420666F72272C206974656D49642C2027776974682073657474696E67733A272C2073657474696E677329';
wwv_flow_api.g_varchar2_table(223) := '3B0D0A7D';
null;
end;
/
begin
wwv_flow_api.create_plugin_file(
 p_id=>wwv_flow_api.id(672023869073883028)
,p_plugin_id=>wwv_flow_api.id(672020793900863158)
,p_file_name=>'month_picker_v4.js'
,p_mime_type=>'text/javascript'
,p_file_charset=>'utf-8'
,p_file_content=>wwv_flow_api.varchar2_to_blob(wwv_flow_api.g_varchar2_table)
);
end;
/
begin
wwv_flow_api.g_varchar2_table := wwv_flow_api.empty_varchar2_table;
wwv_flow_api.g_varchar2_table(1) := '2F2A206D6F6E74682D7069636B65722E637373202D20557064617465642076657273696F6E2077697468207363726F6C6C206265686176696F7220616E6420757077617264206F70656E696E67202A2F0D0A0D0A406B65796672616D6573206661646549';
wwv_flow_api.g_varchar2_table(2) := '6E207B0D0A2020202066726F6D207B206F7061636974793A20303B207472616E73666F726D3A207363616C6528302E3938293B207D0D0A20202020746F207B206F7061636974793A20313B207472616E73666F726D3A207363616C652831293B207D0D0A';
wwv_flow_api.g_varchar2_table(3) := '7D0D0A0D0A406B65796672616D657320666164654F7574207B0D0A2020202066726F6D207B206F7061636974793A20313B207472616E73666F726D3A207363616C652831293B207D0D0A20202020746F207B206F7061636974793A20303B207472616E73';
wwv_flow_api.g_varchar2_table(4) := '666F726D3A207363616C6528302E3938293B207D0D0A7D0D0A0D0A406B65796672616D65732066616465496E5570207B0D0A2020202066726F6D207B206F7061636974793A20303B207472616E73666F726D3A207363616C6528302E393829207472616E';
wwv_flow_api.g_varchar2_table(5) := '736C617465592831307078293B207D0D0A20202020746F207B206F7061636974793A20313B207472616E73666F726D3A207363616C65283129207472616E736C617465592830293B207D0D0A7D0D0A0D0A406B65796672616D657320666164654F757455';
wwv_flow_api.g_varchar2_table(6) := '70207B0D0A2020202066726F6D207B206F7061636974793A20313B207472616E73666F726D3A207363616C65283129207472616E736C617465592830293B207D0D0A20202020746F207B206F7061636974793A20303B207472616E73666F726D3A207363';
wwv_flow_api.g_varchar2_table(7) := '616C6528302E393829207472616E736C61746559282D31307078293B207D0D0A7D0D0A0D0A2E6D6F6E74682D7069636B65722D796561722073656C656374207B0D0A2020202077696474683A2031323070783B0D0A20202020666F6E742D73697A653A20';
wwv_flow_api.g_varchar2_table(8) := '313470783B0D0A2020202070616464696E673A20347078203870783B0D0A7D0D0A0D0A2E6D6F6E74682D7069636B65722D77726170706572207B0D0A20202020706F736974696F6E3A2072656C61746976653B0D0A20202020646973706C61793A20696E';
wwv_flow_api.g_varchar2_table(9) := '6C696E652D626C6F636B3B0D0A2020202077696474683A20313030253B0D0A7D0D0A0D0A2E6D6F6E74682D7069636B65722D696E707574207B0D0A2020202077696474683A2063616C632831303025202D2033307078293B0D0A2020202070616464696E';
wwv_flow_api.g_varchar2_table(10) := '672D72696768743A20333070783B0D0A20202020637572736F723A20706F696E7465723B0D0A7D0D0A0D0A2E6D6F6E74682D7069636B65722D74726967676572207B0D0A202020207472616E73666F726D3A207472616E736C61746559282D353025293B';
wwv_flow_api.g_varchar2_table(11) := '0D0A20202020637572736F723A20706F696E7465723B0D0A20202020666F6E742D73697A653A20313470783B0D0A20202020636F6C6F723A20233636363B0D0A20202020706F696E7465722D6576656E74733A206175746F3B0D0A7D0D0A0D0A2E6D6F6E';
wwv_flow_api.g_varchar2_table(12) := '74682D7069636B65722D64726F70646F776E207B0D0A202020206261636B67726F756E643A2077686974653B0D0A20202020626F726465723A2031707820736F6C696420236464643B0D0A20202020626F726465722D7261646975733A203470783B0D0A';
wwv_flow_api.g_varchar2_table(13) := '20202020626F782D736861646F773A2030203270782031307078207267626128302C20302C20302C20302E31293B0D0A2020202070616464696E673A20313270783B0D0A20202020666F6E742D66616D696C793A20417269616C2C2073616E732D736572';
wwv_flow_api.g_varchar2_table(14) := '69663B0D0A202020206D617267696E2D746F703A203270783B202020200D0A202020206D696E2D77696474683A2033303070783B0D0A20202020616E696D6174696F6E3A2066616465496E20302E31357320656173652D6F75743B0D0A202020206F7061';
wwv_flow_api.g_varchar2_table(15) := '636974793A20313B0D0A202020207472616E73666F726D2D6F726967696E3A20746F70206C6566743B0D0A7D0D0A0D0A2F2A20416E696D6174696F6E20666F7220757077617264206F70656E696E67202A2F0D0A2E6D6F6E74682D7069636B65722D6472';
wwv_flow_api.g_varchar2_table(16) := '6F70646F776E2E6F70656E732D757077617264207B0D0A202020207472616E73666F726D2D6F726967696E3A20626F74746F6D206C6566743B0D0A20202020616E696D6174696F6E3A2066616465496E557020302E31357320656173652D6F75743B0D0A';
wwv_flow_api.g_varchar2_table(17) := '7D0D0A0D0A2E6D6F6E74682D7069636B65722D64726F70646F776E2E636C6F73696E67207B0D0A20202020616E696D6174696F6E3A20666164654F757420302E31357320656173652D696E3B0D0A7D0D0A0D0A2E6D6F6E74682D7069636B65722D64726F';
wwv_flow_api.g_varchar2_table(18) := '70646F776E2E636C6F73696E672E6F70656E732D757077617264207B0D0A20202020616E696D6174696F6E3A20666164654F7574557020302E31357320656173652D696E3B0D0A7D0D0A0D0A2E6D6F6E74682D7069636B65722D64726F70646F776E2E70';
wwv_flow_api.g_varchar2_table(19) := '6F7274616C207B0D0A20202020706F736974696F6E3A206162736F6C7574653B0D0A202020207A2D696E6465783A203131303030303B20202F2A2041626F76652041504558206D6F64616C206469616C6F6773202A2F0D0A2020202077696474683A2061';
wwv_flow_api.g_varchar2_table(20) := '75746F3B0D0A7D0D0A0D0A2E6D6F6E74682D7069636B65722D79656172207B0D0A20202020646973706C61793A20666C65783B0D0A20202020616C69676E2D6974656D733A2063656E7465723B0D0A202020206A7573746966792D636F6E74656E743A20';
wwv_flow_api.g_varchar2_table(21) := '73706163652D6265747765656E3B0D0A202020206D617267696E2D626F74746F6D3A20313270783B0D0A2020202070616464696E673A203870783B0D0A202020206261636B67726F756E643A20236635663566353B0D0A20202020626F726465722D7261';
wwv_flow_api.g_varchar2_table(22) := '646975733A203470783B0D0A7D0D0A0D0A2E6D6F6E74682D7069636B65722D6E6176207B0D0A202020206261636B67726F756E643A20233163373037343B0D0A20202020636F6C6F723A2077686974653B0D0A20202020626F726465723A206E6F6E653B';
wwv_flow_api.g_varchar2_table(23) := '0D0A2020202077696474683A20323470783B0D0A202020206865696768743A20323470783B0D0A20202020626F726465722D7261646975733A203270783B0D0A20202020637572736F723A20706F696E7465723B0D0A20202020666F6E742D7765696768';
wwv_flow_api.g_varchar2_table(24) := '743A20626F6C643B0D0A20202020646973706C61793A20666C65783B0D0A20202020616C69676E2D6974656D733A2063656E7465723B0D0A202020206A7573746966792D636F6E74656E743A2063656E7465723B0D0A7D0D0A0D0A2E6D6F6E74682D7069';
wwv_flow_api.g_varchar2_table(25) := '636B65722D6D6F6E74682E64697361626C6564207B0D0A202020206F7061636974793A20302E343B0D0A20202020637572736F723A206E6F742D616C6C6F7765643B0D0A7D0D0A0D0A2E6D6F6E74682D7069636B65722D6E61763A686F766572207B0D0A';
wwv_flow_api.g_varchar2_table(26) := '202020206261636B67726F756E643A20726762612832382C203131322C203131362C20302E3735293B0D0A7D0D0A0D0A2E6D6F6E74682D7069636B65722D796561722D646973706C6179207B0D0A20202020666F6E742D7765696768743A20626F6C643B';
wwv_flow_api.g_varchar2_table(27) := '0D0A20202020666F6E742D73697A653A20313670783B0D0A20202020636F6C6F723A20233333333B0D0A7D0D0A0D0A2E6D6F6E74682D7069636B65722D6D6F6E746873207B0D0A20202020646973706C61793A20677269643B0D0A20202020677269642D';
wwv_flow_api.g_varchar2_table(28) := '74656D706C6174652D636F6C756D6E733A2072657065617428332C20316672293B0D0A202020206761703A203670783B0D0A7D0D0A0D0A2E6D6F6E74682D7069636B65722D6D6F6E7468207B0D0A2020202070616464696E673A2038707820313270783B';
wwv_flow_api.g_varchar2_table(29) := '0D0A20202020626F726465723A2031707820736F6C696420236464643B0D0A202020206261636B67726F756E643A2077686974653B0D0A20202020626F726465722D7261646975733A203470783B0D0A20202020637572736F723A20706F696E7465723B';
wwv_flow_api.g_varchar2_table(30) := '0D0A20202020666F6E742D73697A653A20313270783B0D0A20202020746578742D616C69676E3A2063656E7465723B0D0A202020207472616E736974696F6E3A20616C6C20302E327320656173653B0D0A7D0D0A0D0A2F2A204D61616E646B6E6F702068';
wwv_flow_api.g_varchar2_table(31) := '6F766572202A2F0D0A2E6D6F6E74682D7069636B65722D6D6F6E74683A686F766572207B200D0A202020202F2A2046616C6C6261636B206E6161722073656D692D7472616E73706172616E7420642E6D2E762E20636F6C6F722D6D6978206F66206F7061';
wwv_flow_api.g_varchar2_table(32) := '6369747920616C73206A65207472616E73706172616E7469652077696C74202A2F0D0A202020206261636B67726F756E643A20636F6C6F722D6D697828696E20737267622C20766172282D2D75742D666F6375732D6F75746C696E652D636F6C6F722C20';
wwv_flow_api.g_varchar2_table(33) := '2331633730373429203230252C207472616E73706172656E74293B200D0A20202020626F726465722D636F6C6F723A20766172282D2D75742D666F6375732D6F75746C696E652D636F6C6F722C2023316337303734293B200D0A7D0D0A0D0A2F2A204D61';
wwv_flow_api.g_varchar2_table(34) := '616E646B6E6F7020676573656C65637465657264202A2F0D0A2E6D6F6E74682D7069636B65722D6D6F6E74682E73656C6563746564207B200D0A202020206261636B67726F756E643A20766172282D2D75742D666F6375732D6F75746C696E652D636F6C';
wwv_flow_api.g_varchar2_table(35) := '6F722C2023316337303734293B200D0A20202020636F6C6F723A20236666663B200D0A20202020626F726465722D636F6C6F723A20766172282D2D75742D666F6375732D6F75746C696E652D636F6C6F722C2023316337303734293B200D0A7D0D0A0D0A';
wwv_flow_api.g_varchar2_table(36) := '2F2A204D61616E646B6E6F7020676573656C6563746565726420686F766572202A2F0D0A2E6D6F6E74682D7069636B65722D6D6F6E74682E73656C65637465643A686F766572207B200D0A202020206261636B67726F756E643A20636F6C6F722D6D6978';
wwv_flow_api.g_varchar2_table(37) := '28696E20737267622C20766172282D2D75742D666F6375732D6F75746C696E652D636F6C6F722C202331633730373429203835252C20626C61636B293B200D0A7D0D0A0D0A2F2A20526573706F6E736976652061646A7573746D656E7473202A2F0D0A40';
wwv_flow_api.g_varchar2_table(38) := '6D6564696120286D61782D77696474683A20343830707829207B0D0A202020202E6D6F6E74682D7069636B65722D64726F70646F776E207B0D0A20202020202020206D696E2D77696474683A2032303070783B0D0A202020202020202070616464696E67';
wwv_flow_api.g_varchar2_table(39) := '3A203870783B0D0A202020207D0D0A202020200D0A202020202E6D6F6E74682D7069636B65722D6D6F6E746873207B0D0A2020202020202020677269642D74656D706C6174652D636F6C756D6E733A2072657065617428322C20316672293B0D0A202020';
wwv_flow_api.g_varchar2_table(40) := '207D0D0A202020200D0A202020202E6D6F6E74682D7069636B65722D6D6F6E7468207B0D0A202020202020202070616464696E673A20367078203870783B0D0A2020202020202020666F6E742D73697A653A20313170783B0D0A202020207D0D0A7D0D0A';
wwv_flow_api.g_varchar2_table(41) := '0D0A2F2A2041504558205468656D6520696E746567726174696F6E202D20466F726365207669736962696C697479202A2F0D0A2E742D466F726D2D6669656C64436F6E7461696E6572202E6D6F6E74682D7069636B65722D77726170706572207B0D0A20';
wwv_flow_api.g_varchar2_table(42) := '20202077696474683A20313030253B0D0A202020206F766572666C6F773A2076697369626C652021696D706F7274616E743B202F2A20466F726365207669736962696C697479202A2F0D0A7D0D0A0D0A2E742D466F726D2D696E707574436F6E7461696E';
wwv_flow_api.g_varchar2_table(43) := '6572207B0D0A202020206F766572666C6F773A2076697369626C652021696D706F7274616E743B202F2A20456E737572652064726F70646F776E2069736E277420636C6970706564202A2F0D0A7D0D0A0D0A2E742D466F726D2D696E707574436F6E7461';
wwv_flow_api.g_varchar2_table(44) := '696E6572202E6D6F6E74682D7069636B65722D696E707574207B0D0A202020206865696768743A206175746F3B0D0A7D0D0A0D0A2F2A204150455820556E6976657273616C205468656D65207370656369666963206669786573202A2F0D0A2E742D5265';
wwv_flow_api.g_varchar2_table(45) := '67696F6E2D626F6479207B0D0A202020206F766572666C6F773A2076697369626C652021696D706F7274616E743B0D0A7D0D0A0D0A2E742D466F726D202E6D6F6E74682D7069636B65722D77726170706572207B0D0A202020206F766572666C6F773A20';
wwv_flow_api.g_varchar2_table(46) := '76697369626C652021696D706F7274616E743B0D0A7D0D0A0D0A2F2A204164646974696F6E616C204150455820636F6E7461696E6572206F7665727269646573202A2F0D0A2E617065782D6974656D2D777261707065722C0D0A2E617065782D6974656D';
wwv_flow_api.g_varchar2_table(47) := '2D67726F75702C0D0A2E742D466F726D2D6669656C64436F6E7461696E65722C0D0A2E742D466F726D2D6974656D57726170706572207B0D0A202020206F766572666C6F773A2076697369626C652021696D706F7274616E743B0D0A7D0D0A0D0A2F2A20';
wwv_flow_api.g_varchar2_table(48) := '41504558206D6F64616C206469616C6F67206F7665727269646573202D2070726576656E7420636C697070696E67206F6620706F7274616C2064726F70646F776E202A2F0D0A2E75692D6469616C6F67202E75692D6469616C6F672D636F6E74656E742C';
wwv_flow_api.g_varchar2_table(49) := '0D0A2E742D4469616C6F672D626F64792C0D0A2E742D4469616C6F67526567696F6E2D626F64792C0D0A2E742D4469616C6F672D77726170207B0D0A202020206F766572666C6F773A2076697369626C652021696D706F7274616E743B0D0A7D0D0A0D0A';
wwv_flow_api.g_varchar2_table(50) := '2F2A20456E68616E636564207374796C657320666F7220757077617264206F70656E696E67202A2F0D0A2E6D6F6E74682D7069636B65722D64726F70646F776E2E6F70656E732D757077617264207B0D0A20202020626F782D736861646F773A2030202D';
wwv_flow_api.g_varchar2_table(51) := '3270782031307078207267626128302C20302C20302C20302E31293B0D0A7D0D0A0D0A2F2A20496D70726F76656420706F736974696F6E696E6720616E642076697375616C20666565646261636B202A2F0D0A2E6D6F6E74682D7069636B65722D64726F';
wwv_flow_api.g_varchar2_table(52) := '70646F776E2E706F7274616C207B0D0A202020202F2A20456E7375726520736D6F6F7468207472616E736974696F6E73207768656E207265706F736974696F6E696E67202A2F0D0A202020207472616E736974696F6E3A206E6F6E653B202F2A20446973';
wwv_flow_api.g_varchar2_table(53) := '61626C65207472616E736974696F6E7320647572696E67207265706F736974696F6E696E67202A2F0D0A7D';
null;
end;
/
begin
wwv_flow_api.create_plugin_file(
 p_id=>wwv_flow_api.id(672024199789883537)
,p_plugin_id=>wwv_flow_api.id(672020793900863158)
,p_file_name=>'month_picker_v4.css'
,p_mime_type=>'text/css'
,p_file_charset=>'utf-8'
,p_file_content=>wwv_flow_api.varchar2_to_blob(wwv_flow_api.g_varchar2_table)
);
end;
/
begin
wwv_flow_api.g_varchar2_table := wwv_flow_api.empty_varchar2_table;
wwv_flow_api.g_varchar2_table(1) := '406B65796672616D65732066616465496E7B30257B6F7061636974793A303B7472616E73666F726D3A7363616C65282E3938297D746F7B6F7061636974793A313B7472616E73666F726D3A7363616C652831297D7D406B65796672616D65732066616465';
wwv_flow_api.g_varchar2_table(2) := '4F75747B30257B6F7061636974793A313B7472616E73666F726D3A7363616C652831297D746F7B6F7061636974793A303B7472616E73666F726D3A7363616C65282E3938297D7D406B65796672616D65732066616465496E55707B30257B6F7061636974';
wwv_flow_api.g_varchar2_table(3) := '793A303B7472616E73666F726D3A7363616C65282E393829207472616E736C617465592831307078297D746F7B6F7061636974793A313B7472616E73666F726D3A7363616C65283129207472616E736C617465592830297D7D406B65796672616D657320';
wwv_flow_api.g_varchar2_table(4) := '666164654F757455707B30257B6F7061636974793A313B7472616E73666F726D3A7363616C65283129207472616E736C617465592830297D746F7B6F7061636974793A303B7472616E73666F726D3A7363616C65282E393829207472616E736C61746559';
wwv_flow_api.g_varchar2_table(5) := '282D31307078297D7D2E6D6F6E74682D7069636B65722D796561722073656C6563747B77696474683A31323070783B666F6E742D73697A653A313470783B70616464696E673A347078203870787D2E6D6F6E74682D7069636B65722D777261707065727B';
wwv_flow_api.g_varchar2_table(6) := '706F736974696F6E3A72656C61746976653B646973706C61793A696E6C696E652D626C6F636B3B77696474683A313030257D2E6D6F6E74682D7069636B65722D696E7075747B77696474683A63616C632831303025202D2033307078293B70616464696E';
wwv_flow_api.g_varchar2_table(7) := '672D72696768743A333070783B637572736F723A706F696E7465727D2E6D6F6E74682D7069636B65722D747269676765727B7472616E73666F726D3A7472616E736C61746559282D353025293B637572736F723A706F696E7465723B666F6E742D73697A';
wwv_flow_api.g_varchar2_table(8) := '653A313470783B636F6C6F723A233636363B706F696E7465722D6576656E74733A6175746F7D2E6D6F6E74682D7069636B65722D64726F70646F776E7B6261636B67726F756E643A236666663B626F726465723A31707820736F6C696420236464643B62';
wwv_flow_api.g_varchar2_table(9) := '6F726465722D7261646975733A3470783B626F782D736861646F773A30203270782031307078207267626128302C302C302C2E31293B70616464696E673A313270783B666F6E742D66616D696C793A417269616C2C73616E732D73657269663B6D617267';
wwv_flow_api.g_varchar2_table(10) := '696E2D746F703A3270783B6D696E2D77696474683A33303070783B616E696D6174696F6E3A66616465496E202E31357320656173652D6F75743B6F7061636974793A313B7472616E73666F726D2D6F726967696E3A746F70206C6566747D2E6D6F6E7468';
wwv_flow_api.g_varchar2_table(11) := '2D7069636B65722D64726F70646F776E2E6F70656E732D7570776172647B7472616E73666F726D2D6F726967696E3A626F74746F6D206C6566743B616E696D6174696F6E3A66616465496E5570202E31357320656173652D6F75747D2E6D6F6E74682D70';
wwv_flow_api.g_varchar2_table(12) := '69636B65722D64726F70646F776E2E636C6F73696E677B616E696D6174696F6E3A666164654F7574202E31357320656173652D696E7D2E6D6F6E74682D7069636B65722D64726F70646F776E2E636C6F73696E672E6F70656E732D7570776172647B616E';
wwv_flow_api.g_varchar2_table(13) := '696D6174696F6E3A666164654F75745570202E31357320656173652D696E7D2E6D6F6E74682D7069636B65722D64726F70646F776E2E706F7274616C7B706F736974696F6E3A6162736F6C7574653B7A2D696E6465783A3131303030303B77696474683A';
wwv_flow_api.g_varchar2_table(14) := '6175746F7D2E6D6F6E74682D7069636B65722D796561727B646973706C61793A666C65783B616C69676E2D6974656D733A63656E7465723B6A7573746966792D636F6E74656E743A73706163652D6265747765656E3B6D617267696E2D626F74746F6D3A';
wwv_flow_api.g_varchar2_table(15) := '313270783B70616464696E673A3870783B6261636B67726F756E643A236635663566353B626F726465722D7261646975733A3470787D2E6D6F6E74682D7069636B65722D6E61767B6261636B67726F756E643A233163373037343B636F6C6F723A236666';
wwv_flow_api.g_varchar2_table(16) := '663B626F726465723A303B77696474683A323470783B6865696768743A323470783B626F726465722D7261646975733A3270783B637572736F723A706F696E7465723B666F6E742D7765696768743A3730303B646973706C61793A666C65783B616C6967';
wwv_flow_api.g_varchar2_table(17) := '6E2D6974656D733A63656E7465723B6A7573746966792D636F6E74656E743A63656E7465727D2E6D6F6E74682D7069636B65722D6D6F6E74682E64697361626C65647B6F7061636974793A2E343B637572736F723A6E6F742D616C6C6F7765647D2E6D6F';
wwv_flow_api.g_varchar2_table(18) := '6E74682D7069636B65722D6E61763A686F7665727B6261636B67726F756E643A726762612832382C3131322C3131362C2E3735297D2E6D6F6E74682D7069636B65722D796561722D646973706C61797B666F6E742D7765696768743A3730303B666F6E74';
wwv_flow_api.g_varchar2_table(19) := '2D73697A653A313670783B636F6C6F723A233333337D2E6D6F6E74682D7069636B65722D6D6F6E7468737B646973706C61793A677269643B677269642D74656D706C6174652D636F6C756D6E733A72657065617428332C316672293B6761703A3670787D';
wwv_flow_api.g_varchar2_table(20) := '2E6D6F6E74682D7069636B65722D6D6F6E74687B70616464696E673A38707820313270783B626F726465723A31707820736F6C696420236464643B6261636B67726F756E643A236666663B626F726465722D7261646975733A3470783B637572736F723A';
wwv_flow_api.g_varchar2_table(21) := '706F696E7465723B666F6E742D73697A653A313270783B746578742D616C69676E3A63656E7465723B7472616E736974696F6E3A616C6C202E327320656173657D2E6D6F6E74682D7069636B65722D6D6F6E74683A686F7665727B6261636B67726F756E';
wwv_flow_api.g_varchar2_table(22) := '643A636F6C6F722D6D697828696E20737267622C766172282D2D75742D666F6375732D6F75746C696E652D636F6C6F722C202331633730373429203230252C7472616E73706172656E74293B626F726465722D636F6C6F723A766172282D2D75742D666F';
wwv_flow_api.g_varchar2_table(23) := '6375732D6F75746C696E652D636F6C6F722C2023316337303734297D2E6D6F6E74682D7069636B65722D6D6F6E74682E73656C65637465647B6261636B67726F756E643A766172282D2D75742D666F6375732D6F75746C696E652D636F6C6F722C202331';
wwv_flow_api.g_varchar2_table(24) := '6337303734293B636F6C6F723A236666663B626F726465722D636F6C6F723A766172282D2D75742D666F6375732D6F75746C696E652D636F6C6F722C2023316337303734297D2E6D6F6E74682D7069636B65722D6D6F6E74682E73656C65637465643A68';
wwv_flow_api.g_varchar2_table(25) := '6F7665727B6261636B67726F756E643A636F6C6F722D6D697828696E20737267622C766172282D2D75742D666F6375732D6F75746C696E652D636F6C6F722C202331633730373429203835252C626C61636B297D406D6564696120286D61782D77696474';
wwv_flow_api.g_varchar2_table(26) := '683A3438307078297B2E6D6F6E74682D7069636B65722D64726F70646F776E7B6D696E2D77696474683A32303070783B70616464696E673A3870787D2E6D6F6E74682D7069636B65722D6D6F6E7468737B677269642D74656D706C6174652D636F6C756D';
wwv_flow_api.g_varchar2_table(27) := '6E733A72657065617428322C316672297D2E6D6F6E74682D7069636B65722D6D6F6E74687B70616464696E673A367078203870783B666F6E742D73697A653A313170787D7D2E742D466F726D2D6669656C64436F6E7461696E6572202E6D6F6E74682D70';
wwv_flow_api.g_varchar2_table(28) := '69636B65722D777261707065727B77696474683A313030253B6F766572666C6F773A76697369626C6521696D706F7274616E747D2E742D466F726D2D696E707574436F6E7461696E6572202E6D6F6E74682D7069636B65722D696E7075747B6865696768';
wwv_flow_api.g_varchar2_table(29) := '743A6175746F7D2E617065782D6974656D2D67726F75702C2E617065782D6974656D2D777261707065722C2E742D4469616C6F672D626F64792C2E742D4469616C6F672D777261702C2E742D4469616C6F67526567696F6E2D626F64792C2E742D466F72';
wwv_flow_api.g_varchar2_table(30) := '6D202E6D6F6E74682D7069636B65722D777261707065722C2E742D466F726D2D6669656C64436F6E7461696E65722C2E742D466F726D2D696E707574436F6E7461696E65722C2E742D466F726D2D6974656D577261707065722C2E742D526567696F6E2D';
wwv_flow_api.g_varchar2_table(31) := '626F64792C2E75692D6469616C6F67202E75692D6469616C6F672D636F6E74656E747B6F766572666C6F773A76697369626C6521696D706F7274616E747D2E6D6F6E74682D7069636B65722D64726F70646F776E2E6F70656E732D7570776172647B626F';
wwv_flow_api.g_varchar2_table(32) := '782D736861646F773A30202D3270782031307078207267626128302C302C302C2E31297D2E6D6F6E74682D7069636B65722D64726F70646F776E2E706F7274616C7B7472616E736974696F6E3A6E6F6E657D';
null;
end;
/
begin
wwv_flow_api.create_plugin_file(
 p_id=>wwv_flow_api.id(672529876001210876)
,p_plugin_id=>wwv_flow_api.id(672020793900863158)
,p_file_name=>'month_picker_v4.min.css'
,p_mime_type=>'text/css'
,p_file_charset=>'utf-8'
,p_file_content=>wwv_flow_api.varchar2_to_blob(wwv_flow_api.g_varchar2_table)
);
end;
/
prompt --application/end_environment
begin
wwv_flow_api.import_end(p_auto_install_sup_obj => nvl(wwv_flow_application_install.get_auto_install_sup_obj, false));
commit;
end;
/
set verify on feedback on define on
prompt  ...done
