({
    openDealToolHelper: function(component, returnValue) {
        
        if( returnValue === undefined || returnValue.length == 0){
            component.find("LEXBase").fireToast("Error", $A.get("$Label.c.Insufficint_rights"), "error", "sticky");
        }else{
            console.log('returnValue::::' + returnValue);
            
            var link = document.createElement("a");
            //link.setAttribute('download','abcd');
            link.href = returnValue;//uri;
            //set the visibility hidden so it will not effect on your web-layout
            link.style = "visibility:hidden";
            //this part will append the anchor tag and remove it after automatic click
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        }
    },
    saveChildrenHelper: function(component, returnValue) {
        if(returnValue === undefined || returnValue.length == 0 || returnValue ==false){
            console.log('no returnValue....');
            //component.find("LEXBase").fireToast("Error in loading", $A.get("$Label.c.Insufficint_rights"), "error", "dismissible");
        }
    },      
    buttonDisabledHelper: function(component,event,helper){
        console.log('inside buttonDisabledAction ========');
        let button = event.getSource();
        button.set('v.disabled',true);       
    },
    showSuccessToast : function(component, event, helper) {
        console.log('Inside Show Toast');
        var toastEvent = $A.get('e.force:showToast');
        toastEvent.setParams({
            type:'success',
            mode: 'dismissible',
            duration: 10000, 
            title: 'Success',
            message: 'Excel er ved at starte op...'
        });
        toastEvent.fire();
    },
    showErrorToast : function(component, event, helper) {
        console.log('Inside Show Toast');
        var toastEvent = $A.get('e.force:showToast');
        toastEvent.setParams({
            type:'Error',
            mode: 'dismissable',
            title: 'Error',
            duration: 10000, 
            message: 'Fejl - hvis det gentager sig tage kontakt til supporten.'
        });
        toastEvent.fire();
    }
})