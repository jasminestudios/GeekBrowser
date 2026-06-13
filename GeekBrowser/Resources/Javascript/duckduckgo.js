class SBDuckDuckGo {
    constructor() {
        this.links = new Array();
        this.elements = new Map();
    }
    
    openLink(index) {
        window.webkit.messageHandlers.console.postMessage("open link: " + index);

        if (index >= 0 && index < this.links.length) {
            var item = this.links[index];
            var element = this.elements.get(item);
            element.click();
            
            return true;
        } else {
            return false;
        }
    }
    
    run() {
        var elements = document.getElementsByClassName("result__a js-result-title-link");
        for (var i=0; i<elements.length; i++) {
            var result = new Object();
            
            var a = elements[i];
            if (a != null && a.tagName == "A") {
                result.url = a.href;
                result.title = a.textContent;
                result.urlText = a.href;

                this.elements.set(result, a);
            }
            
            var h2 = a.parentElement;
            if (h2 != null) {
                var nextDiv = h2.nextElementSibling;
                if (nextDiv != null) {
                    var divDesc = nextDiv.nextElementSibling;
                    if (divDesc != null) {
                        var text = divDesc.textContent;
                        result.description = text;
                    }
                }
            }
            
            if (result.description != null && result.description != "" && result.urlText != null && result.urlText != "" && result.url != null && result.url != "") {
                this.links.push(result);
            }
        }
        
        var json = JSON.stringify(this.links);
        window.webkit.messageHandlers.searchEngine.postMessage(json);
    }
}

const sbDuckDuckGo = new SBDuckDuckGo();

setTimeout(function() {
        sbDuckDuckGo.run();
           }, 1000);
