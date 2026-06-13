class SBGoogle {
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
        var elements = document.getElementsByTagName("h3");
        for (var i=0; i<elements.length; i++) {
            var result = new Object();
            
            var h3 = elements[i];
            var a = h3.parentElement;
            if (a != null && a.tagName == "A") {
                result.url = a.href;
                result.title = h3.textContent;
                var cite = a.getElementsByTagName('cite')
                if (cite.length > 0) {
                    result.urlText = cite[0].textContent;
                }
                this.elements.set(result, a);
            }
            
            var div = a.parentElement;
            if (div != null) {
                var nextDiv = div.nextElementSibling;
                if (nextDiv != null) {
                    var div1 = nextDiv.firstElementChild;
                    if (div1 != null) {
                        var div2 = div1.firstElementChild;
                        if (div2 != null) {
                            var text = div2.textContent;
                            result.description = text;
                        }
                    }
                    
//                    var st = nextDiv.getElementsByClassName('st');
//                    if (st.length > 0) {
//                        var text = st[0].textContent;
//                        result.description = text;
//                    }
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

const sbGoogle = new SBGoogle();

setTimeout(function() {
           sbGoogle.run();
           }, 1000);
