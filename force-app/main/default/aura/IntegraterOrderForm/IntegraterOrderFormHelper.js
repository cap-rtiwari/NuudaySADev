({
    fetchListOfRecordTypes : function(component, param){
        // Get list of record types, via LEXBase component, from apex controller:
        component.find("lexbase").callServer(component, "c.fetchRecordTypeValues", param, this.fetchListOfRecordTypesSuccess);
    },
    
    fetchListOfRecordTypesSuccess : function(component, returnValue){
        var mapOfRecordTypes = returnValue;
        component.set("v.mapOfRecordType", returnValue);
        var recordTypeList = [];
        for (var key in mapOfRecordTypes){
            recordTypeList.push(mapOfRecordTypes[key]);
        }
        
        // If object does not have any record types, just show create record form with default (master)
        if (recordTypeList.length == 0){
            helper.closeModal();
            helper.showCreateRecordModal(component, "", "Integrator_Order_Form__c");
        } else{
            component.set("v.lstOfRecordType", recordTypeList);
        }
    },
    
    showCreateRecordModal : function(component, recordTypeId, entityApiName) {
        var createRecordEvent = $A.get("e.force:createRecord");
        
        // Check if the event is supported
        if (createRecordEvent){
            // Check if recordTypeId is supplied, then set recordTypeId parameter
            if (recordTypeId){
                createRecordEvent.setParams({
                    "entityApiName": entityApiName,
                    "recordTypeId": recordTypeId,
                    "defaultFieldValues": {
                        "Opportunity__c": component.get("v.recordId"),
                    }
                });
            }
            // Else create record with object's master record type
            else {
                createRecordEvent.setParams({
                    "entityApiName": entityApiName,
                    "defaultFieldValues": {
                        "OpportunityId": component.get("v.recordId")
                    }
                });
            }
            
            createRecordEvent.fire();
        }
        // If createRecordEvent is not supported, throw error
        else {
            component.find("lexbase").fireToast(component, "Error", 'This event is not supported', "error", "sticky");
        }
    },
    
    closeModal : function(component){
        var closeEvent = $A.get("e.force:closeQuickAction");
        
        // Check if closeEvent is supported
        if (closeEvent){
            closeEvent.fire();
        } 
        // If createRecordEvent is not supported, throw error
        else {
            component.find("lexbase").fireToast(component, "Error", 'force:closeQuickAction event is not supported in this Ligthning Context', "error", "sticky");
        }
    }
})