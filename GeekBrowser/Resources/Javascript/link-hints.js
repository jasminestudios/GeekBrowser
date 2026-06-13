var selectedTextBox = null;
var selectedMarker = -1;
var linkObjects = [];
var lastSelectedMarkerObject = null;

// Previous marker to restore the style
var swiftBrowser_previousMarker = new Object();
swiftBrowser_previousMarker.object = null;
swiftBrowser_previousMarker.backgroundColor = null;
swiftBrowser_previousMarker.borderRadius = null;
swiftBrowser_previousMarker.color = null;

var hintMarkers = [];
var hintMarkerContainingDiv = null;
// The characters that were typed in while in "link hints" mode.
var hintKeystrokeQueue = [];
var linkHintsModeActivated = false;
var shouldOpenLinkHintInNewTab = false;
var shouldOpenLinkHintWithQueue = false;
// Whether link hint's "open in current/new tab" setting is currently toggled 
var openLinkModeToggle = false;
// Whether we have added to the page the CSS needed to display link hints.
var linkHintsCssAdded = false;

function activateLinkHintsModeWithQueue() { activateLinkHintsMode(true, true); }

function activateLinkHintsMode(openInNewTab, withQueue) {
    selectedMarker = -1
    
    if (!linkHintsCssAdded)
        addCssToPage(linkHintCss); // linkHintCss is declared by vimiumFrontend.js
    linkHintCssAdded = true;
    linkHintsModeActivated = true;
    setOpenLinkMode(openInNewTab, withQueue);
    buildLinkHints();
    
    sbConsole.log("activateLinkHintsMode")
}

function setOpenLinkMode(openInNewTab, withQueue) {
    shouldOpenLinkHintInNewTab = openInNewTab;
    shouldOpenLinkHintWithQueue = withQueue;
    return;
}

function eventFire(el, etype) {
    if (el.fireEvent) {
        el.fireEvent('on' + etype);
    } else {
        var evObj = document.createEvent('Events');
        evObj.initEvent(etype, true, false);
        el.dispatchEvent(evObj);
    }
}

function simulateClick(link) {
    if (shouldOpenLinkHintInNewTab && link.href != null) {
        window.open(link.href, "_blank");
    } else {
        eventFire(link, 'click');
    }
}

/*
 * Builds and displays link hints for every visible clickable item on the page.
 */
function buildLinkHints() {
    var visibleElements = getVisibleClickableElements();
    
    // Initialize the number used to generate the character hints to be as many digits as we need to
    // highlight all the links on the page; we don't want some link hints to have more chars than others.
    var digitsNeeded = Math.ceil(logXOfBase(visibleElements.length, settings.linkHintCharacters.length));
    var linkHintNumber = 0;
    for (var i = 0; i < visibleElements.length; i++) {
        hintMarkers.push(createMarkerFor(visibleElements[i], linkHintNumber, digitsNeeded));
        linkHintNumber++;
    }
    // Note(philc): Append these markers as top level children instead of as child nodes to the link itself,
    // because some clickable elements cannot contain children, e.g. submit buttons. This has the caveat
    // that if you scroll the page and the link has position=fixed, the marker will not stay fixed.
    // Also note that adding these nodes to document.body all at once is significantly faster than one-by-one.
    hintMarkerContainingDiv = document.createElement("div");
    hintMarkerContainingDiv.id = "vimiumHintMarkerContainer";
    hintMarkerContainingDiv.className = "vimiumReset";
    for (var i = 0; i < hintMarkers.length; i++)
        hintMarkerContainingDiv.appendChild(hintMarkers[i]);
    document.body.appendChild(hintMarkerContainingDiv);
}

function logXOfBase(x, base) { return Math.log(x) / Math.log(base); }

/*
 * Returns all clickable elements that are not hidden and are in the current viewport.
 * We prune invisible elements partly for performance reasons, but moreso it's to decrease the number
 * of digits needed to enumerate all of the links on screen.
 */
function getVisibleClickableElements() {
    // Get all clickable elements.
    var elements = getClickableElements();
    
    // Get those that are visible too.
    var visibleElements = [];
    
    for (var i = 0; i < elements.length; i++) {
        var element = elements[i];
        
        var selectedRect = getFirstVisibleRect(element);
        if (selectedRect) {
            visibleElements.push(selectedRect);
        }
    }
    
    return visibleElements;
}

function getClickableElements() {
    var elements = document.getElementsByTagName('*');
    var clickableElements = [];
    for (var i = 0; i < elements.length; i++) {
        var element = elements[i];
        if (isClickable(element))
            clickableElements.push(element);
    }
    
    return clickableElements;
}

function isClickable(element) {
    var name = element.nodeName.toLowerCase();
    var role = element.getAttribute('role');
    
    var size = element.offsetWidth * element.offsetHeight;
    
    if (size < 300) {
        if (element.textContent != null) {
            var text = element.textContent;
            if (isNaN(text) == false || text == "") {
                return false;
            }
        }
    }
    
    return (
            // normal html elements that can be clicked
            name === 'a' ||
            name === 'button' ||
            name === 'input' && element.getAttribute('type') !== 'hidden' ||
            name === 'select' ||
            name === 'textarea' ||
            // elements having an ARIA role implying clickability
            // (see http://www.w3.org/TR/wai-aria/roles#widget_roles)
            role === 'button' ||
            role === 'checkbox' ||
            role === 'combobox' ||
            role === 'link' ||
            role === 'menuitem' ||
            role === 'menuitemcheckbox' ||
            role === 'menuitemradio' ||
            role === 'radio' ||
//            role === 'tab' ||
            role === 'textbox' ||
            // other ways by which we can know an element is clickable
            element.hasAttribute('onclick') ||
            settings.detectByCursorStyle && window.getComputedStyle(element).cursor === 'pointer' &&
            (!element.parentNode ||
             window.getComputedStyle(element.parentNode).cursor !== 'pointer')
            );
}

/*
 * Get firs visible rect under an element.
 *
 * Inline elements can have more than one rect.
 * Block elemens only have one rect.
 * So, in general, add element's first visible rect, if any.
 * If element does not have any visible rect,
 * it can still be wrapping other visible children.
 * So, in that case, recurse to get the first visible rect
 * of the first child that has one.
 */
function getFirstVisibleRect(element) {
    // find visible clientRect of element itself
    var clientRects = element.getClientRects();
    for (var i = 0; i < clientRects.length; i++) {
        var clientRect = clientRects[i];
        if (isVisible(element, clientRect)) {
            return {element: element, rect: clientRect};
        }
    }
    // Only iterate over elements with a children property. This is mainly to
    // avoid issues with SVG elements, as Safari doesn't expose a children
    // property on them.
    if (element.children) {
        // find visible clientRect of child
        for (var j = 0; j < element.children.length; j++) {
            var childClientRect = getFirstVisibleRect(element.children[j]);
            if (childClientRect) {
                return childClientRect;
            }
        }
    }
    return null;
}

/*
 * Returns true if element is visible.
 */
function isVisible(element, clientRect) {
    // Exclude links which have just a few pixels on screen, because the link hints won't show for them anyway.
    var zoomFactor = currentZoomLevel / 100.0;
    if (!clientRect || clientRect.top < 0 || clientRect.top * zoomFactor >= window.innerHeight - 4 ||
        clientRect.left < 0 || clientRect.left * zoomFactor >= window.innerWidth - 4)
        return false;
    
    if (clientRect.width < 3 || clientRect.height < 3)
        return false;
    
    // eliminate invisible elements (see test_harnesses/visibility_test.html)
    var computedStyle = window.getComputedStyle(element, null);
    if (computedStyle.getPropertyValue('visibility') !== 'visible' ||
        computedStyle.getPropertyValue('display') === 'none')
        return false;
    
    // Eliminate elements hidden by another overlapping element.
    // To do that, get topmost element at some offset from upper-left corner of clientRect
    // and check whether it is the element itself or one of its descendants.
    // The offset is needed to account for coordinates truncation and elements with rounded borders.
    //
    // Coordinates truncation occcurs when using zoom. In that case, clientRect coords should be float,
    // but we get integers instead. That makes so that elementFromPoint(clientRect.left, clientRect.top)
    // sometimes returns an element different from the one clientRect was obtained from.
    // So we introduce an offset to make sure elementFromPoint hits the right element.
    //
    // For elements with a rounded topleft border, the upper left corner lies outside the element.
    // Then, we need an offset to get to the point nearest to the upper left corner, but within border.
    var coordTruncationOffset = 2, // A value of 1 has been observed not to be enough,
    // so we heuristically choose 2, which seems to work well.
    // We know a value of 2 is still safe (lies within the element) because,
    // from the code above, widht & height are >= 3.
    radius = parseFloat(computedStyle.borderTopLeftRadius),
    roundedBorderOffset = Math.ceil(radius * (1 - Math.sin(Math.PI / 4))),
    offset = Math.max(coordTruncationOffset, roundedBorderOffset);
    if (offset >= clientRect.width || offset >= clientRect.height)
        return false;
    var el = document.elementFromPoint(clientRect.left + offset, clientRect.top + offset);
    while (el && el !== element)
        el = el.parentNode;
    if (!el)
        return false;
    
    return true;
}

// Type link hint character in Swift Browser
function typeLinkHint(keyChar) {
    sbConsole.log("typeLinkHint: " + keyChar);

    var browserMode = "link";
    if (settings.linkHintCharacters.indexOf(keyChar) >= 0) {
        hintKeystrokeQueue.push(keyChar);
        browserMode = updateLinkHints();
    }
    
    sbConsole.log("browserMode: " + browserMode);

    return browserMode;
}

// Delete one link hint character in Swift Browser
function deleteLinkHint() {
    if (hintKeystrokeQueue.length != 0) {
        hintKeystrokeQueue.pop();
        updateLinkHints();
    }
}

// Focus on selected textbox in Swift Browser
function focusSelectedTextBox() {
    if (selectedTextBox != null) {
        selectedTextBox.focus();
        // When focusing a textbox, put the selection caret at the end of the textbox's contents.
        selectedTextBox.setSelectionRange(selectedTextBox.value.length, selectedTextBox.value.length);
        deactivateLinkHintsMode();
        
        return selectedTextBox.tagName;
    } else {
        return "Error"
    }
}

/*
 * Selectable means the element has a text caret; this is not the same as "focusable".
 */
function isSelectable(element) {
    var selectableTypes = ["search", "text", "password"];
    return (element.tagName === "INPUT" && selectableTypes.indexOf(element.type) >= 0) ||
    element.tagName === "TEXTAREA";
}

/*
 * Hides link hints which do not match the given search string. To allow the backspace key to work, this
 * will also show link hints which do match but were previously hidden.
 */
function highlightLinkMatches(searchString) {
    var linksMatched = [];
    for (var i = 0; i < hintMarkers.length; i++) {
        var linkMarker = hintMarkers[i];
        if (linkMarker.getAttribute("hintString").indexOf(searchString) === 0) {
            if (linkMarker.style.display === "none")
                linkMarker.style.display = "";
            for (var j = 0; j < linkMarker.childNodes.length; j++)
                linkMarker.childNodes[j].className = (j >= searchString.length) ? "" : "matchingCharacter";
            linksMatched.push(linkMarker.clickableItem);
        } else {
            linkMarker.style.display = "none";
        }
    }
    return linksMatched;
}

/*
 * Converts a number like "8" into a hint string like "JK". This is used to sequentially generate all of
 * the hint text. The hint string will be "padded with zeroes" to ensure its length is equal to numHintDigits.
 */
function numberToHintString(number, numHintDigits) {
    var base = settings.linkHintCharacters.length;
    var hintString = [];
    var remainder = 0;
    do {
        remainder = number % base;
        hintString.unshift(settings.linkHintCharacters[remainder]);
        number -= remainder;
        number /= Math.floor(base);
    } while (number > 0);
    
    // Pad the hint string we're returning so that it matches numHintDigits.
    var hintStringLength = hintString.length;
    for (var i = 0; i < numHintDigits - hintStringLength; i++)
        hintString.unshift(settings.linkHintCharacters[0]);
    return hintString.join("");
}

function deactivateLinkHintsMode() {
    restorePreviousMarkerObject();
    
    if (hintMarkerContainingDiv)
        hintMarkerContainingDiv.parentNode.removeChild(hintMarkerContainingDiv);
    hintMarkerContainingDiv = null;
    hintMarkers = [];
    hintKeystrokeQueue = [];
    linkHintsModeActivated = false;
}

function resetLinkHintsMode(direction) {
    if (selectedMarker >= 0 && selectedMarker < hintMarkers.length) {
        lastSelectedMarkerObject = hintMarkers[selectedMarker];
    }
    
    deactivateLinkHintsMode();
    activateLinkHintsModeWithQueue();

    for (var i=0; i<hintMarkers.length; i++) {
        if (lastSelectedMarkerObject != null && hintMarkers[i].clickableItem == lastSelectedMarkerObject.clickableItem) {
            selectedMarker = i;
            highlightMarker(hintMarkers[selectedMarker]);

            return;
        }
    }
}

/*
 * Creates a link marker for the given link.
 */
function createMarkerFor(link, linkHintNumber, linkHintDigits) {
    var hintString = numberToHintString(linkHintNumber, linkHintDigits);
    var marker = document.createElement("div");
    marker.className = "internalVimiumHintMarker vimiumReset";
    var innerHTML = [];
    // Make each hint character a span, so that we can highlight the typed characters as you type them.
    for (var i = 0; i < hintString.length; i++)
        innerHTML.push('<span class="vimiumReset">' + hintString[i].toLowerCase() + '</span>');
    marker.innerHTML = innerHTML.join("");
    marker.setAttribute("hintString", hintString);
    
    // Note: this call will be expensive if we modify the DOM in between calls.
    var clientRect = link.rect;
    // The coordinates given by the window do not have the zoom factor included since the zoom is set only on
    // the document node.
    var zoomFactor = currentZoomLevel / 100.0;
    
    var left = clientRect.left + window.scrollX / zoomFactor;
    var top = clientRect.top  + window.scrollY / zoomFactor;
    
    if (left >= 10) left = left - 10;
    if (top >= 10) top = top - 10;
    
    marker.style.left = left + "px";
    marker.style.top = top + "px";
    
    marker.clickableItem = link.element;
    return marker;
}

function restorePreviousMarkerObject() {
    swiftBrowser_previousMarker.object.style.borderRadius = swiftBrowser_previousMarker.borderRadius;
    swiftBrowser_previousMarker.object.style.color = swiftBrowser_previousMarker.color;
    swiftBrowser_previousMarker.object.style.backgroundColor = swiftBrowser_previousMarker.backgroundColor;
}

function savePreviousMarkerObject(object) {
    swiftBrowser_previousMarker.object = object
    swiftBrowser_previousMarker.borderRadius = object.style.borderRadius;
    swiftBrowser_previousMarker.color = object.style.color;
    swiftBrowser_previousMarker.backgroundColor = object.style.backgroundColor;
}

function selectNextMaker() {
    if (selectedMarker != -1) {
        hintMarkers[selectedMarker].className = "internalVimiumHintMarker vimiumReset";
        restorePreviousMarkerObject();
    }
    
    if (selectedMarker < hintMarkers.length - 1) {
        selectedMarker = selectedMarker + 1;
    } else {
        selectedMarker = 0;
    }
    
    var marker = hintMarkers[selectedMarker];
    highlightMarker(marker);
}

function selectPrevMaker() {
    if (selectedMarker != -1) {
        hintMarkers[selectedMarker].className = "internalVimiumHintMarker vimiumReset";
        restorePreviousMarkerObject();
    }
    
    if (selectedMarker > 0) {
        selectedMarker = selectedMarker - 1;
    } else {
        selectedMarker = hintMarkers.length - 1;
    }
    
    var marker = hintMarkers[selectedMarker];
    highlightMarker(marker);
}

function highlightMarker(marker) {
    marker.className = "selectedInternalVimiumHintMarker vimiumReset";
    savePreviousMarkerObject(marker.clickableItem);
    
    marker.clickableItem.style.borderRadius = "5px";
//    marker.clickableItem.style.color = "rgba(83, 69, 46, 1.0)";
    marker.clickableItem.style.color = "rgba(217, 17, 69, 1.0)";

//    marker.clickableItem.style.color = "rgba(0, 122, 255, 1.0)";

//    marker.clickableItem.style.backgroundColor = "rgba(254, 218, 49, 0.4)";
//    marker.clickableItem.style.backgroundColor = "rgba(196, 196, 196, 0.4)";
    marker.clickableItem.style.backgroundColor = "rgba(217, 17, 69, 0.1)";
//        marker.clickableItem.style.backgroundColor = "rgba(0, 122, 255, 0.2)";

}

function openSelectedMarker() {
    var browserMode = "link";
    
    if (selectedMarker != -1) {
        restorePreviousMarkerObject();

        var matchedLink = hintMarkers[selectedMarker].clickableItem;
        if (isSelectable(matchedLink)) {
            selectedTextBox = matchedLink;
            browserMode = "edit";
            deactivateLinkHintsMode();
        } else {
            // When we're opening the link in the current tab, don't navigate to the selected link immediately;
            // we want to give the user some feedback depicting which link they've selected by focusing it.

            if (shouldOpenLinkHintWithQueue) {
                simulateClick(matchedLink);
                resetLinkHintsMode();
                deactivateLinkHintsMode();
            } else if (shouldOpenLinkHintInNewTab) {
                simulateClick(matchedLink);
//                matchedLink.focus();
                deactivateLinkHintsMode();
            } else {
                var previousColor = matchedLink.style.color;
                var previousBackgroundColor = matchedLink.style.backgroundColor;
                
                matchedLink.style.color = "rgba(83, 69, 46, 1.0)";//"#53452e";
                matchedLink.style.backgroundColor = "rgba(254, 218, 49, 1.0)";//"#feda31";
                simulateClick(matchedLink);

                setTimeout(function() {
                           matchedLink.style.color = previousColor;
                           matchedLink.style.backgroundColor = previousBackgroundColor;
                           }, 400);
                
//                matchedLink.focus();
                deactivateLinkHintsMode();
            }
            browserMode = "view";
        }
    }
    
    return browserMode;
}

function updateLinkHints() {
    var browserMode = "link";
    
    var matchString = hintKeystrokeQueue.join("");
    var linksMatched = highlightLinkMatches(matchString);
    if (linksMatched.length === 0) {
        deactivateLinkHintsMode();
        browserMode = "view"
    } else if (linksMatched.length === 1) {
        var matchedLink = linksMatched[0];
        if (isSelectable(matchedLink)) {
            selectedTextBox = matchedLink;
            //      matchedLink.focus();
            // When focusing a textbox, put the selection caret at the end of the textbox's contents.
            //      matchedLink.setSelectionRange(matchedLink.value.length, matchedLink.value.length);
            //      deactivateLinkHintsMode();
            browserMode = "edit";
        } else {
            // When we're opening the link in the current tab, don't navigate to the selected link immediately;
            // we want to give the user some feedback depicting which link they've selected by focusing it.
            if (shouldOpenLinkHintWithQueue) {
                simulateClick(matchedLink);
                resetLinkHintsMode();
            } else if (shouldOpenLinkHintInNewTab) {
                simulateClick(matchedLink);
//                matchedLink.focus();
                deactivateLinkHintsMode();
            } else {
                restorePreviousMarkerObject();

                var previousColor = matchedLink.style.color;
                var previousBackgroundColor = matchedLink.style.backgroundColor;
                
                matchedLink.style.color = "rgba(83, 69, 46, 1.0)";//"#53452e";
                matchedLink.style.backgroundColor = "rgba(254, 218, 49, 1.0)";//"#feda31";
                simulateClick(matchedLink);

                setTimeout(function() {
                           matchedLink.style.color = previousColor;
                           matchedLink.style.backgroundColor = previousBackgroundColor;
                           }, 400);
                
//                matchedLink.focus();
                deactivateLinkHintsMode();
            }
            browserMode = "view";
        }
    }
    
    return browserMode;
}

function openSelectedMarkerInNewTab() {
    if (selectedMarker != -1) {
        restorePreviousMarkerObject();

        var matchedLink = hintMarkers[selectedMarker].clickableItem;
        if (!isSelectable(matchedLink)) {
            var previousColor = matchedLink.style.color;
            var previousBackgroundColor = matchedLink.style.backgroundColor;

            matchedLink.style.color = "rgba(83, 69, 46, 1.0)";//"#53452e";
            matchedLink.style.backgroundColor = "rgba(254, 218, 49, 1.0)";//"#feda31";
            setTimeout(function() {
                       matchedLink.style.color = previousColor;
                       matchedLink.style.backgroundColor = previousBackgroundColor;
                       }, 400);

            return matchedLink.href;
        }
    }
    
    return "";
}

function getAllLinks() {
    var result = "";
    linkObjects = [];
    
    if (selectedMarker != -1) {
        var matchedLink = hintMarkers[selectedMarker].clickableItem;
        if (!isSelectable(matchedLink)) {
            result = matchedLink.href;
        }
        
        for (var i = 0; i < hintMarkers.length; i++) {
            var linkMarker = hintMarkers[i].clickableItem;
            
            if (!isSelectable(linkMarker)) {
                result = result + " " + linkMarker.href;
                linkObjects.push(linkMarker);
            }
        }
    }
    
    return result;
}

function highlightLinks(links) {
    restorePreviousMarkerObject();

    var results = new Array();
    
    for (var i = 0; i < linkObjects.length; i++) {
        var linkMarker = linkObjects[i];
        
        if (!isSelectable(linkMarker)) {
            if (links.includes(linkMarker.href)) {
                results.push(linkMarker);
            }
        }
    }
    
    blinkLink(results, 0, null, null);
}

function blinkLink(objects, i, previousColor, previousBackgroundColor) {
    if (i > 0) {
        var previousObject = objects[i-1];
        previousObject.style.color = previousColor;
        previousObject.style.backgroundColor = previousBackgroundColor;
    }
    
    if (i < objects.length) {
        var object = objects[i];

        var previousColor = object.style.color;
        var previousBackgroundColor = object.style.backgroundColor;
        
        object.style.color = "rgba(83, 69, 46, 1.0)";
        object.style.backgroundColor = "rgba(254, 218, 49, 1.0)";
        
        setTimeout(function() {
                   blinkLink(objects, i+1, previousColor, previousBackgroundColor);
                   }, 50);
    }
}
