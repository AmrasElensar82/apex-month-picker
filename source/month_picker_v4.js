// Global instance tracking
window.monthPickerInstances = window.monthPickerInstances || {};

function initMonthPicker(itemId, options) {

    console.log("Month Picker Options:", options);

    var $ = apex.jQuery;
    var $input = $('#' + itemId); // hidden input
    var $wrapper = $input.closest('.month-picker-wrapper');
    var $buttonTrigger = $wrapper.find('.a-Button--calendar');
    var $display = $('#' + itemId + '_DISPLAY'); // visible input

    // Clean up any existing instance
    if (window.monthPickerInstances[itemId]) {
        window.monthPickerInstances[itemId].destroy();
    }

    var settings = $.extend({
        minYear: 1950,
        maxYear: new Date().getFullYear() + 10,
        minMonth: 1,
        maxMonth: 12,
        months: ['Januari', 'Februari', 'Maart', 'April', 'Mei', 'Juni',
                 'Juli', 'Augustus', 'September', 'Oktober', 'November', 'December']
    }, options);

    var isOpen = false;
    var selectedYear, selectedMonth;
    var $currentPicker = null;

    // Iframe detection: if we're inside an APEX modal dialog iframe,
    // we need to append the dropdown to the parent document to escape clipping
    var isInIframe = (function() {
        try { return window.self !== window.top; } catch (e) { return true; }
    })();
    var targetDoc = isInIframe ? parent.document : document;
    var $targetBody = $(targetDoc.body);

    // Inject month-picker CSS into the parent document if we're in an iframe
    // (the parent doesn't have our plugin CSS loaded)
    if (isInIframe && !targetDoc.getElementById('monthPickerPortalCSS')) {
        var styleEl = targetDoc.createElement('style');
        styleEl.id = 'monthPickerPortalCSS';
        styleEl.textContent =
            '.month-picker-dropdown.portal {' +
            '  position: absolute; z-index: 110000; width: auto;' +
            '  background: white; border: 1px solid #ddd; border-radius: 4px;' +
            '  box-shadow: 0 2px 10px rgba(0,0,0,0.1); padding: 12px;' +
            '  font-family: Arial, sans-serif; min-width: 300px;' +
            '  animation: fadeIn 0.15s ease-out; opacity: 1; transform-origin: top left;' +
            '}' +
            '.month-picker-dropdown.opens-upward { transform-origin: bottom left; box-shadow: 0 -2px 10px rgba(0,0,0,0.1); }' +
            '.month-picker-dropdown.closing { animation: fadeOut 0.15s ease-in; }' +
            '.month-picker-year { display: flex; align-items: center; justify-content: space-between; margin-bottom: 12px; padding: 8px; background: #f5f5f5; border-radius: 4px; }' +
            '.month-picker-year select { width: 120px; font-size: 14px; padding: 4px 8px; }' +
            '.month-picker-months { display: grid; grid-template-columns: repeat(3, 1fr); gap: 6px; }' +
            '.month-picker-month { padding: 8px 12px; border: 1px solid #ddd; background: white; border-radius: 4px; cursor: pointer; font-size: 12px; text-align: center; transition: all 0.2s ease; }' +
            '.month-picker-month:hover { background: rgba(28,112,116,0.25); border-color: #1c7074; }' +
            '.month-picker-month.selected { background: #1c7074; color: white; border-color: #1c7074; }' +
            '.month-picker-month.selected:hover { background: rgba(28,112,116,0.75); }' +
            '.month-picker-month.disabled { opacity: 0.4; cursor: not-allowed; }' +
            '@keyframes fadeIn { from { opacity: 0; transform: scale(0.98); } to { opacity: 1; transform: scale(1); } }' +
            '@keyframes fadeOut { from { opacity: 1; } to { opacity: 0; } }';
        targetDoc.head.appendChild(styleEl);
        console.log('Month picker: injected CSS into parent document');
    }

    console.log('Month picker: isInIframe =', isInIframe);

    // Parse initial value (yyyy-mm-dd)
    function parseCurrentValue() {
        if ($input.val()) {
            var parts = $input.val().split('-');
            if (parts.length === 3) {
                selectedMonth = parseInt(parts[1], 10) - 1;
                selectedYear = parseInt(parts[0], 10);
                return true;
            }
        }
        // Reset to defaults if no valid value - but ensure it's within constraints
        selectedYear = Math.max(settings.minYear, Math.min(settings.maxYear, new Date().getFullYear()));
        selectedMonth = undefined;
        return false;
    }

    // Helper function to check if a year/month combination is valid
    function isValidYearMonth(year, month) {
        // If we're at the minimum year, check minimum month
        if (year === settings.minYear && month + 1 < settings.minMonth) {
            return false;
        }
        // If we're at the maximum year, check maximum month
        if (year === settings.maxYear && month + 1 > settings.maxMonth) {
            return false;
        }
        return true;
    }

    // Initial parse
    parseCurrentValue();

    // Ensure selected year is within valid range
    if (selectedYear < settings.minYear || selectedYear > settings.maxYear) {
        selectedYear = Math.max(settings.minYear, Math.min(settings.maxYear, selectedYear));
        console.log("Adjusted selectedYear to fit constraints:", selectedYear);
    }

    // Function to calculate optimal position for the dropdown
    function calculateDropdownPosition($picker) {
        const input = document.getElementById(itemId + '_DISPLAY');
        const rect = input.getBoundingClientRect();
        const pickerHeight = $picker.outerHeight();

        // When in an iframe, we need to translate coordinates to the parent document.
        // rect gives us position relative to the iframe viewport;
        // we add the iframe element's own offset in the parent to get parent-absolute coords.
        var iframeOffsetTop = 0, iframeOffsetLeft = 0;
        var parentScrollTop = 0, parentScrollLeft = 0;
        var effectiveViewportHeight = window.innerHeight;

        if (isInIframe) {
            try {
                // Find our iframe element in the parent document
                var iframeEl = null;
                var iframes = parent.document.getElementsByTagName('iframe');
                for (var i = 0; i < iframes.length; i++) {
                    if (iframes[i].contentWindow === window) {
                        iframeEl = iframes[i];
                        break;
                    }
                }
                if (iframeEl) {
                    var iframeRect = iframeEl.getBoundingClientRect();
                    parentScrollTop = parent.pageYOffset || parent.document.documentElement.scrollTop;
                    parentScrollLeft = parent.pageXOffset || parent.document.documentElement.scrollLeft;
                    iframeOffsetTop = iframeRect.top + parentScrollTop;
                    iframeOffsetLeft = iframeRect.left + parentScrollLeft;
                    // Use parent viewport for space calculations
                    effectiveViewportHeight = parent.innerHeight;
                }
            } catch (e) {
                console.warn('Month picker: could not determine iframe offset', e);
            }
        }

        // Absolute position in the target document
        var absoluteTop = rect.top + iframeOffsetTop;
        var absoluteBottom = rect.bottom + iframeOffsetTop;
        var absoluteLeft = rect.left + iframeOffsetLeft;

        // For non-iframe case, still account for local scroll
        if (!isInIframe) {
            var scrollTop = window.pageYOffset || document.documentElement.scrollTop;
            var scrollLeft = window.pageXOffset || document.documentElement.scrollLeft;
            absoluteTop += scrollTop;
            absoluteBottom += scrollTop;
            absoluteLeft += scrollLeft;
        }

        // Space calculations relative to the effective viewport
        var spaceBelow = effectiveViewportHeight - (rect.top + (isInIframe ? (iframeOffsetTop - parentScrollTop) : 0)) - rect.height;
        var spaceAbove = rect.top + (isInIframe ? (iframeOffsetTop - parentScrollTop) : 0);

        let top, left;
        let openUpward = false;

        if (spaceBelow < pickerHeight && spaceAbove > pickerHeight) {
            openUpward = true;
            top = absoluteTop - pickerHeight - 2;
        } else {
            top = absoluteBottom + 2;
        }

        left = absoluteLeft;

        // Boundary checks against parent viewport
        const pickerWidth = $picker.outerWidth();
        const effectiveViewportWidth = isInIframe ? parent.innerWidth : window.innerWidth;
        if (left + pickerWidth > effectiveViewportWidth) {
            left = effectiveViewportWidth - pickerWidth - 10;
        }
        if (left < 10) {
            left = 10;
        }

        return {
            top: top,
            left: left,
            openUpward: openUpward
        };
    }

    // Function to position the dropdown
    function positionDropdown($picker) {
        const position = calculateDropdownPosition($picker);

        $picker.css({
            position: 'absolute',
            top: position.top + 'px',
            left: position.left + 'px',
            zIndex: 110000  // Above APEX modal dialogs (~100000)
        });

        // Add a class to indicate direction for potential styling
        $picker.toggleClass('opens-upward', position.openUpward);

        console.log('Positioned dropdown:', position);
    }

    // Function to reposition dropdown on scroll/resize
    function repositionDropdown() {
        if ($currentPicker && isOpen) {
            positionDropdown($currentPicker);
        }
    }

    function createPicker() {
        var $picker = $('<div class="month-picker-dropdown portal">');

        // Year dropdown
        var $yearContainer = $('<div class="month-picker-year">');

        // Add label for year dropdown
        var $yearLabel = $('<label for="yearSelect">Jaar</label>');

        var $yearSelect = $('<select class="a-DatePicker-year apex-item-select">');

        for (var y = settings.minYear; y <= settings.maxYear; y++) {
            var $option = $('<option>').val(y).text(y);
            if (y === selectedYear) {
                $option.prop('selected', true);
            }
            $yearSelect.append($option);
        }

        $yearContainer.append($yearLabel);   // Append label first
        $yearContainer.append($yearSelect);
        $picker.append($yearContainer);

        // Month grid
        var $monthGrid = $('<div class="month-picker-months">');
        for (var i = 0; i < 12; i++) {
            var $month = $('<button type="button" class="month-picker-month" data-month="' + i + '">');
            $month.text(settings.months[i]);

            if (selectedMonth === i && selectedYear === parseInt($yearSelect.val(), 10)) {
                $month.addClass('selected');
            }

            $monthGrid.append($month);
        }
        $picker.append($monthGrid);

        // Append to target body (parent document if in iframe) so we can measure it
        $targetBody.append($picker);

        // Position the dropdown
        positionDropdown($picker);

        // Store reference to current picker
        $currentPicker = $picker;

        function updateMonthAvailability(year) {
            console.log("Updating month availability for year:", year, "constraints:", {
                minYear: settings.minYear,
                maxYear: settings.maxYear,
                minMonth: settings.minMonth,
                maxMonth: settings.maxMonth
            });

            $monthGrid.find('.month-picker-month').each(function () {
                var month = parseInt($(this).data('month'), 10);
                var isDisabled = !isValidYearMonth(year, month);

                console.log("Month", month + 1, "in year", year, "is", isDisabled ? "disabled" : "enabled");

                $(this).prop('disabled', isDisabled);
                $(this).toggleClass('disabled', isDisabled);
            });
        }

        // Set the year dropdown to the correct year and update selectedYear
        $yearSelect.val(selectedYear);

        // Initial state
        updateMonthAvailability(selectedYear);

        // Event handlers
        $yearSelect.on('change', function () {
            var newYear = parseInt($(this).val(), 10);
            console.log("Year changed from", selectedYear, "to", newYear);
            selectedYear = newYear;

            // Always clear month selection when year changes — force user to re-select
            console.log("Clearing month selection due to year change");
            selectedMonth = undefined;
            $monthGrid.find('.month-picker-month').removeClass('selected');

            // Clear the hidden value and display so no stale date gets submitted.
            // Via setValue, zodat APEX het change-event vuurt en meeluisterende
            // dynamic actions weten dat het item leeg is.
            apex.item(itemId).setValue('');

            updateMonthAvailability(selectedYear);
        });

        $monthGrid.on('click', '.month-picker-month:not(.disabled)', function (e) {
            e.preventDefault();
            selectedMonth = parseInt($(this).data('month'), 10);

            console.log("Month selected:", selectedMonth + 1, "for year:", selectedYear);

            $monthGrid.find('.month-picker-month').removeClass('selected');
            $(this).addClass('selected');

            var monthStr = (selectedMonth + 1).toString().padStart(2, '0');
            var hiddenValue = selectedYear + '-' + monthStr + '-01';

            console.log("Setting value:", hiddenValue);

            // Eén weg naar buiten: setValue zet de waarde en het zichtbare veld,
            // APEX vuurt zelf het change-event. De oude code deed dat drie keer
            // (val().trigger, $display.val, setValue + refresh), waardoor een
            // dynamic action op change dubbel kon vuren.
            apex.item(itemId).setValue(hiddenValue);

            closePicker();
        });

        return $picker;
    }

    function openPicker() {
        if (isOpen) return;
        // Remove any existing dropdowns from the target document
        $(targetDoc).find('.month-picker-dropdown').remove();
        createPicker();
        isOpen = true;

        // Add scroll and resize listeners on both windows for repositioning
        $(window).on('scroll.monthPicker_' + itemId + ' resize.monthPicker_' + itemId, repositionDropdown);
        if (isInIframe) {
            $(parent.window).on('scroll.monthPicker_' + itemId + ' resize.monthPicker_' + itemId, repositionDropdown);
        }

        setTimeout(function () {
            // Click-outside listener on the iframe's document
            $(document).on('click.monthPicker_' + itemId, function (e) {
                if (
                    !$(e.target).closest('.month-picker-wrapper').length &&
                    !$(e.target).closest('.month-picker-dropdown').length
                ) {
                    closePicker();
                }
            });
            // Also listen on the parent document (dropdown lives there when in iframe)
            if (isInIframe) {
                $(targetDoc).on('click.monthPicker_' + itemId, function (e) {
                    if (!$(e.target).closest('.month-picker-dropdown').length) {
                        closePicker();
                    }
                });
            }
        }, 10);
    }

    function closePicker() {
        if (!isOpen) return;

        var $picker = $(targetDoc).find('.month-picker-dropdown');
        $picker.addClass('closing');

        setTimeout(function () {
            $picker.remove();
            $currentPicker = null;
        }, 150);

        // Remove scroll and resize listeners from both windows
        $(window).off('scroll.monthPicker_' + itemId + ' resize.monthPicker_' + itemId);
        $(document).off('click.monthPicker_' + itemId);
        if (isInIframe) {
            $(parent.window).off('scroll.monthPicker_' + itemId + ' resize.monthPicker_' + itemId);
            $(targetDoc).off('click.monthPicker_' + itemId);
        }
        isOpen = false;
    }

    // Cleanup function
    function destroy() {
        console.log('Month picker: destroying instance for', itemId);
        closePicker();

        // Remove all event listeners
        $display.off('click.monthPicker_' + itemId);
        $display.off('focus.monthPicker_' + itemId);
        $display.off('keydown.monthPicker_' + itemId);
        $buttonTrigger.off('click.monthPicker_' + itemId);
        $input.off('apexafterrefresh.monthPicker_' + itemId);
        $(document).off('apexbeforerefresh.monthPicker_' + itemId);
        $(document).off('click.monthPicker_' + itemId);
        $(window).off('scroll.monthPicker_' + itemId + ' resize.monthPicker_' + itemId);
        if (isInIframe) {
            $(parent.window).off('scroll.monthPicker_' + itemId + ' resize.monthPicker_' + itemId);
            $(targetDoc).off('click.monthPicker_' + itemId);
        }

        // Remove any open picker dropdowns from target document
        $(targetDoc).find('.month-picker-dropdown').remove();
    }

    // Event bindings with namespaced events for cleanup
    $display.on('click.monthPicker_' + itemId + ' focus.monthPicker_' + itemId, openPicker);
    $buttonTrigger.on('click.monthPicker_' + itemId, function () {
        isOpen ? closePicker() : openPicker();
    });

    $display.on('keydown.monthPicker_' + itemId, function (e) {
        if (e.keyCode === 27) closePicker();
        else if (e.keyCode === 13) {
            e.preventDefault();
            openPicker();
        }
    });

    // Handle APEX refresh events with namespaced events
    $input.on('apexafterrefresh.monthPicker_' + itemId, function() {
        console.log('Month picker: apexafterrefresh triggered');
        handleValueChange();
    });

    // Function to handle value changes and update display
    function handleValueChange() {
        var currentValue = $input.val();

        if (!currentValue || currentValue === '') {
            // Value was cleared
            console.log('Month picker: Value cleared, updating display');
            $display.val('');
            selectedYear = Math.max(settings.minYear, Math.min(settings.maxYear, new Date().getFullYear()));
            selectedMonth = undefined;
        } else {
            // Value was set to something new
            console.log('Month picker: New value detected:', currentValue);
            if (parseCurrentValue()) {
                // Validate the parsed values are within constraints
                if (selectedYear < settings.minYear || selectedYear > settings.maxYear) {
                    selectedYear = Math.max(settings.minYear, Math.min(settings.maxYear, selectedYear));
                }
                if (selectedMonth !== undefined && !isValidYearMonth(selectedYear, selectedMonth)) {
                    selectedMonth = undefined;
                }

                // Update display with formatted value
                if (selectedMonth !== undefined) {
                    var displayValue = settings.months[selectedMonth] + ' ' + selectedYear;
                    $display.val(displayValue);
                }
            }
        }
    }

    // Listen for APEX dynamic actions that might clear the item
    $(document).on('apexbeforerefresh.monthPicker_' + itemId, '#' + itemId, function() {
        console.log('Month picker: apexbeforerefresh triggered');
    });

    //--------------------------------------------------------------------------
    // Item-interface registreren.
    //
    // Zonder deze registratie behandelt APEX het hidden input als een gewoon
    // tekstveld: een programmatische setValue zet dan wel de waarde, maar niet
    // het zichtbare veld. Dat viel op bij setValue met onderdrukt change-event,
    // want de plugin hing zijn displaylogica aan datzelfde event.
    //--------------------------------------------------------------------------
    apex.item.create(itemId, {
        item_type: 'MONTH_PICKER',

        getValue: function () {
            return $input.val();
        },

        // De derde parameter (suppressChangeEvent) negeren we bewust: APEX
        // vuurt het change-event zelf, volgens die parameter. Wij zetten
        // alleen de waarde en laten handleValueChange het display bijwerken.
        setValue: function (pValue) {
            $input.val(pValue || '');
            handleValueChange();
        },

        displayValueFor: function (pValue) {
            if (!pValue) {
                return '';
            }
            var delen = String(pValue).split('-');
            if (delen.length !== 3) {
                return '';
            }
            var maandIndex = parseInt(delen[1], 10) - 1;
            if (isNaN(maandIndex) || maandIndex < 0 || maandIndex > 11) {
                return '';
            }
            return settings.months[maandIndex] + ' ' + delen[0];
        },

        // De dropdown hangt los in de body (of in het parent-document binnen
        // een modal). Een Interactive Grid moet weten waar hij staat om de
        // focus correct af te handelen.
        getPopupSelector: function () {
            return '.month-picker-dropdown';
        },

        // Focus hoort naar het zichtbare veld te gaan, niet naar het hidden
        // input met de itemnaam als id.
        setFocusTo: $display
    });

    // Store instance for cleanup
    window.monthPickerInstances[itemId] = {
        destroy: destroy,
        settings: settings,
        itemId: itemId
    };

    console.log('Month picker: initialized for', itemId, 'with settings:', settings);
}