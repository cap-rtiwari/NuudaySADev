({
    // This method gets the Order Request case record type ID as a string
    fetchOrderRequestRecordTypeId : function(component, event, helper) {
        // We are going to call this apex method
        var action = component.get("c.fetchOrderRequestRecordTypeId");
        
        // We set the parameters for the apex method
        action.setParams({"objectApiName" : "case", "developerName" : "Order_Request"});
        
        // Then we define the callback to the apex method
        action.setCallback(this, function(response) {
            // This part will only get executed after we have enqueued the action
            // We check the state, and if the reply is successful we set the component attribute
            // Else we fire an error.
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.orderRequestRecordTypeId", response.getReturnValue());
                
                // We then fire "this" file's method, showCaseCreateRecord
                this.showCaseCreateRecord(component, component.get("v.orderRequestRecordTypeId"));
            } else {
                if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            alert("Error message: " + errors[0].message);
                        }
                    } else {
                        alert("Unknown error");
                    }
                }
            }
        });
        
        $A.enqueueAction(action);
    },
 
    showCaseCreateRecord : function(component, recordTypeId) {
        // First we prepare the create record event
        var createRecordEvent = $A.get("e.force:createRecord");
        
        // Then we set the parameters
        createRecordEvent.setParams({
            "entityApiName": "Case",
            "defaultFieldValues": {
                'Administartive_Task__c' : true,
                'RecordTypeId' : recordTypeId,
                'AccountCampaignMember__c' : component.get("v.recordId"),
                'AccountId' : component.get("v.acmRecord.Account__c")
            },
            // When the record is created, we navigate to the new case.
            "panelOnDestroyCallback": function(event) {
            	$A.get("e.force:navigateToSObject").setParams({
            		recordId: component.get("v.recordId"),
            		slideDevName: "detail"
        		}).fire();
    		}
        });
        
        // Then we open the case record form
        createRecordEvent.fire();
        
        // We remember to close the opened modal from the quick action on the originating ACM record
        $A.get("e.force:closeQuickAction").fire();
    }
})