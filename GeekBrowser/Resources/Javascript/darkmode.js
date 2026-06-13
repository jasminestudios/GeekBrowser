class SBDarkMode {
    constructor() {
        this.styleElement = null;
        this.invertedBackgroundImageElements = null;
        
        // Create a `MutationObserver` that checks for new elements
        // added that have a `background-image` in their `style`
        // property/attribute.
        this.observer = new MutationObserver(function(mutations) {
                                             mutations.forEach(function(mutation) {
                                                               mutation.addedNodes.forEach(function(node) {
                                                                                           if (node.nodeType === Node.ELEMENT_NODE) {
                                                                                           sbDarkMode.applyInvertFilterToChildBackgroundImageElements(node);
                                                                                           }
                                                                                           });
                                                               });
                                             });
        
        this.NIGHT_MODE_INVERT_FILTER_CSS = "brightness(80%) invert(100%) hue-rotate(180deg)";
        this.NIGHT_MODE_STYLESHEET =
        `html {
            -webkit-filter: hue-rotate(180deg) invert(100%) !important;
        }
        iframe,img,video {
            -webkit-filter: ${this.NIGHT_MODE_INVERT_FILTER_CSS} !important;
        }`;
    }
    
    getStyleElement() {
        if (this.styleElement) {
            return this.styleElement;
        }
        
        this.styleElement = document.createElement("style");
        this.styleElement.type = "text/css";
        this.styleElement.appendChild(document.createTextNode(this.NIGHT_MODE_STYLESHEET));
        
        return this.styleElement;
    }
    
    applyInvertFilterToChildBackgroundImageElements(parentNode) {
        parentNode.querySelectorAll("[style*=\"background\"]").forEach(function(el) {
                                                                       if ((el.style.backgroundImage || "").startsWith("url")) {
                                                                       applyInvertFilterToElement(el);
                                                                       }
                                                                       });
    }
    
    applyInvertFilterToElement(el) {
        this.invertedBackgroundImageElements.push(el);
        el.__firefox__NightMode_originalFilter = el.style.webkitFilter;
        el.style.webkitFilter = NIGHT_MODE_INVERT_FILTER_CSS;
    }
    
    removeInvertFilterFromElement(el) {
        el.style.webkitFilter = el.__firefox__NightMode_originalFilter;
        delete el.__firefox__NightMode_originalFilter;
    }
    
    darkMode() {
        var styleElement = this.getStyleElement();
        
        if (true) {
            this.invertedBackgroundImageElements = [];
            
            // Apply the NightMode CSS to the document.
            document.documentElement.appendChild(styleElement);
            
            // Add the "invert" CSS class name to all elements with a
            // `background-image` in their `style` property/attribute.
            this.applyInvertFilterToChildBackgroundImageElements(document);
            
            // Observe for future elements in the document containing
            // `background-image` in their `style` property/attribute
            // so that we can also apply the "invert" CSS class name
            // to them as they are added.
            this.observer.observe(document.documentElement, {
                             childList: true,
                             subtree: true
                             });
            return;
        }
        
        // Stop observing for future elements in the document.
        this.observer.disconnect();
        
        // Remove the "invert" CSS class name from all elements
        // it was previously applied to.
        this.invertedBackgroundImageElements.forEach(removeInvertFilterFromElement);
        
        // Remove the NightMode CSS from the document.
        var styleElementParentNode = styleElement.parentNode;
        if (styleElementParentNode) {
            styleElementParentNode.removeChild(styleElement);
        }
        
        this.invertedBackgroundImageElements = null;
        
        // Workaround for Bug 1424243 where turning Night Mode *off*
        // in some cases has no effect on the background color for
        // web pages that do not specify a background color.
        var computedBackgroundColor = getComputedStyle(document.documentElement)["background-color"];
        if (computedBackgroundColor === "rgba(0, 0, 0, 0)") {
            document.documentElement.style.backgroundColor = "#fff";
        }
    }
}

const sbDarkMode = new SBDarkMode();
sbDarkMode.darkMode();
