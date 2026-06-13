class SBConsole {
    constructor() {
    }
    
    log(message) {
        window.webkit.messageHandlers.console.postMessage(message);
    }
    
    error(message) {
        window.webkit.messageHandlers.console.postMessage("Error: " + message);
    }
}

const sbConsole = new SBConsole();
sbConsole.log("Javascript console initialized")
