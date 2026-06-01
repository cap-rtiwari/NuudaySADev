({
    refreshView : function(component, event, helper) {
        console.log('inside refreshView');
        $A.get('e.force:refreshView').fire();
        console.log('event fired');
    }
})