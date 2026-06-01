({
    onSubmit : function(component, event, helper) {
        let button = event.getSource();
        button.set('v.disabled', true); 
        helper.quickConvertLEX(component);

    },
    onCancel : function(component, event, helper) {
       $A.get("e.force:closeQuickAction").fire();
 
    } 
       
})