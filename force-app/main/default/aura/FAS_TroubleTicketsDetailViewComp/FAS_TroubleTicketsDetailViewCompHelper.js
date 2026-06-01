({
    //Method initializes the individual FASO details by calling the apex controller method
	initHelper : function(component) {
        console.log('in initHelper');
		var action = component.get("c.fetchDetails");
        action.setParams({ fasoId : component.get("v.fasId")});
        action.setCallback(this, function(response) {
            var state = response.getState();
            
            if (state === "SUCCESS") {
                //var result = ;
                console.log('result::::::'+response.getReturnValue());
                if(response.getReturnValue() == null || response.getReturnValue() =='null'){
                    component.set("v.Message", $A.get("$Label.c.FAS_Server_Down_Error_Message"));
                }else{
                    component.set("v.ttWrapper", response.getReturnValue());  
                }
                this.hideSpinner(component);
            }
            else if (state === "ERROR") {
                $A.log("Errors", response.getError());
            }
        });
        $A.enqueueAction(action);
	},
    showSpinner : function (component, event) {
         console.log('showing....');
        component.set("v.IsSpinner",true);
    },
    hideSpinner : function (component, event) {
         console.log('hiding....');
        component.set("v.IsSpinner",false);
    }
})