({
    handleCopy : function(component, event, helper) {
        var text = component.get("v.textToCopy");
        
        // Create a temporary hidden text element to select the text
        var hiddenInput = document.createElement("textarea");
        hiddenInput.value = text;
        document.body.appendChild(hiddenInput);
        hiddenInput.select();
        
        // Execute the copy command
        document.execCommand("copy");
        document.body.removeChild(hiddenInput);
        
        // Show a success toast message
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success",
            "message": "Copied to clipboard!",
            "type": "success"
        });
        toastEvent.fire();
    }
})