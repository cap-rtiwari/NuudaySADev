({
    init : function (component, event, helper) {
        
        var action = component.get("c.countContactUnderAccount");
        var recordId = component.get("v.recordId");
        
        var inputVariables = [{
            name: "recordId",
            type: "String",
            value: component.get("v.recordId")
        }];
        
        
        action.setParams({"recordId": recordId});
        action.setCallback(this, function(response) {
         	var state = response.getState();
            if(state == "SUCCESS"){
         		var responseValue = response.getReturnValue();
                if(responseValue>1) {
                    console.log('Open Flow');
                    component.set('v.isOpen', true);
                    var flow = component.find('flow');
                    flow.startFlow('Contract_Status_Update_Reminder_Modal', inputVariables);
                }
            }
        });
        
        
        $A.enqueueAction(action);     
       	
    },
    openModal : function(component, event, helper) {
        component.set("v.isModalOpen", true);
        console.log('open modal');
    },
    closeFlowModal : function(component, event, helper) {
        component.set("v.isOpen", false);
        var action = component.get("c.setIsReminderVisible");
        var recordId = component.get("v.recordId");
        console.log('recordId 29', recordId);
        console.log('action 30', action);
        console.log(JSON.stringify(component.get("c.setIsReminderVisible")));
        action.setParams({"recordId": recordId});

        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('state: ', state);
            if(component.isValid() && state == "SUCCESS"){
                var c = response.getReturnValue();
                component.set("v.recordId", c);
                $A.get('e.force:refreshView').fire();
            } else {
                console.log('There was a problem : ' + response.getError());
            }
        });
        $A.enqueueAction(action);
    },

    closeModalOnFinish : function(component, event, helper) {
            if(event.getParam('status') === "FINISHED") {
                component.set("v.isOpen", false);
                $A.get('e.force:refreshView').fire();
            }
    }
})