({
	doActionOnSuccess : function(component, returnValue){
        $A.get('e.force:refreshView').fire();
    }
})