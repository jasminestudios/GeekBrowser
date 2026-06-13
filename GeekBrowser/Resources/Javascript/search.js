class SBSearch {
    constructor() {
        this.searchResultCount = 0;
        this.currentIndex = 0;
    }
    
    highlightAll(element, keyword) {
        if (element) {
            if (element.nodeType == 3) {        // Text node
                var count = 0;
                var elementTmp = element;
                while (true) {
                    var value = elementTmp.nodeValue;  // Search for keyword in text node
                    var idx = value.toLowerCase().indexOf(keyword);
                    
                    if (idx < 0) break;
                    
                    count++;
                    elementTmp = document.createTextNode(value.substr(idx+keyword.length));
                }
                
                this.searchResultCount += count;
                
                var index = this.searchResultCount;
                while (true) {
                    var value = element.nodeValue;  // Search for keyword in text node
                    var idx = value.toLowerCase().indexOf(keyword);
                    
                    if (idx < 0) break;             // not found, abort
                    
                    //we create a SPAN element for every parts of matched keywords
                    var span = document.createElement("span");
                    var text = document.createTextNode(value.substr(idx,keyword.length));
                    span.appendChild(text);
                    
                    span.setAttribute("class","sb_searchHighlight");
                    span.style.backgroundColor="rgba(0, 0, 0, 0.1)";
                    span.style.border="rgba(0, 0, 0, 0.3)";
                    span.style.color="black";
                    
                    index--;
                    span.setAttribute("id", "SEARCH WORD"+(index));
                    //span.setAttribute("id", "SEARCH WORD"+this.searchResultCount);
                    
                    //element.parentNode.setAttribute("id", "SEARCH WORD"+this.searchResultCount);
                    
                    //this.searchResultCount++;    // update the counter
                    
                    text = document.createTextNode(value.substr(idx+keyword.length));
                    element.deleteData(idx, value.length - idx);
                    
                    var next = element.nextSibling;
                    element.parentNode.insertBefore(span, next);
                    element.parentNode.insertBefore(text, next);
                    element = text;
                }
            } else if (element.nodeType == 1) { // Element node
                if (element.style.display != "none" && element.nodeName.toLowerCase() != 'select' && element.style.visibility != 'visible' && window.getComputedStyle(element).display != "none") {
                    for (var i=element.childNodes.length-1; i>=0; i--) {
                        this.highlightAll(element.childNodes[i],keyword);
                    }
                }
            }
        }
        
        this.currentIndex = this.searchResultCount
    }
    
    // the main entry point to start the search
    search(keyword) {
        sbConsole.log("search: " + keyword);

        this.removeAllHighlights();
        
        if (keyword != "") {
            this.highlightAll(document.body, keyword.toLowerCase());
        }
    }
    
    // helper function, recursively removes the highlights in elements and their childs
    removeHighlight(element) {
        if (element) {
            if (element.nodeType == 1) {
                if (element.getAttribute("class") == "sb_searchHighlight") {
                    var text = element.removeChild(element.firstChild);
                    element.parentNode.insertBefore(text,element);
                    element.parentNode.removeChild(element);
                    return true;
                } else {
                    var normalize = false;
                    for (var i=element.childNodes.length-1; i>=0; i--) {
                        if (this.removeHighlight(element.childNodes[i])) {
                            normalize = true;
                        }
                    }
                    if (normalize) {
                        element.normalize();
                    }
                }
            }
        }
        return false;
    }
    
    // the main entry point to remove the highlights
    removeAllHighlights() {
        this.searchResultCount = 0;
        this.removeHighlight(document.body);
    }
    
    scrollTo(idx) {
        var scrollTo = document.getElementById("SEARCH WORD" + idx);
        if (scrollTo) {
            scrollTo.scrollIntoView(false);
            
            window.scrollBy(0, 100);//window.screen.availHeight / 2);
            scrollTo.style.backgroundColor="rgba(254, 218, 49, 0.7)";//"#42c5f4";
            scrollTo.style.color="rgba(83, 69, 46, 1.0)";
            scrollTo.style.border="2px solid rgba(254, 218, 49, 0.7)";
        }
    }
    
    restore(idx) {
        var scrollTo = document.getElementById("SEARCH WORD" + idx);
        if (scrollTo) {
            scrollTo.style.backgroundColor="rgba(0, 0, 0, 0.1)";
            scrollTo.style.color="black";
            scrollTo.style.border="0px none";//"#fae35d";
        }
    }
    
    searchPrev() {
        this.restore(this.currentIndex);
        
        if (this.currentIndex < this.searchResultCount - 1) {
            this.currentIndex = this.currentIndex + 1;
        } else {
            this.currentIndex = 0;
        }
        
        this.scrollTo(this.currentIndex);
    }
    
    searchNext() {
        this.restore(this.currentIndex);
        
        if (this.currentIndex > 0) {
            this.currentIndex = this.currentIndex - 1;
        } else {
            this.currentIndex = this.searchResultCount - 1;
        }
        
        this.scrollTo(this.currentIndex);
    }
    
    
    openLink() {
        sbConsole.log("openLink");

        var el = document.getElementById("SEARCH WORD" + this.currentIndex);
        
        while (el != null) {
            if (el.nodeType == 1 && el.nodeName == "A") {
                var href = el.getAttribute("href");
                if (href != null) {
                    el.style.backgroundColor="rgba(255, 0, 0, 0.3)";//"#fae35d";
                    el.style.border="1px solid rgba(255, 0, 0, 0.3)";//"#fae35d";
                    
                    setTimeout(function() {this.removeAllHighlights(); }, 200);
                    setTimeout(function() {window.open(href, "_self"); }, 400);
                }
                break;
            }
            
            el = el.parentNode;
        }
    }
    
    isHidden(elem) {
        return (el.offsetParent === null)
    }
}

const sbSearch = new SBSearch();
