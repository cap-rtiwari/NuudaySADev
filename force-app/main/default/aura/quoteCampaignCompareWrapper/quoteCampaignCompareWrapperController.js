({
    myAction : function(component, event, helper) {

    }
})

({
    refresh: function (component, event, helper) {
        $A.get('e.force:refreshView').fire();
    }
})