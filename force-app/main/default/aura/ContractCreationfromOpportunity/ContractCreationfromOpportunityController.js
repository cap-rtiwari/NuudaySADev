({
    verify_fetchListOfRecordTypes : function(component, event, helper) {
        var contract = component.get("v.simpleRecord.Contract");
        
        var oppId = component.get("v.recordId");
       
        
        if (contract == null){
            // Create a new contract only if the opportunity doesn't have an existing contract.
            // Sets parameters for callout
            var param = '';
               var params = '';
            
            if (component.get("v.recordId") == null){
                // Context is contract list view
                param = {
                    "objectName" : "Contract",
                    "verifyPermission" : true
                };
            } else {
                // Context is opportunity detail page
                  params = {
                    "OppyId" : oppId
                    };
                  component.find("lexbase").callServer(component, "c.validateOppDetailsOnContractCreation", params, helper.validateOppDetailsOnContractCreation);
                  param = {
                    "objectName" : "Contract",
                    "verifyPermission" : false
                  };
            } 
            
            component.find("lexbase").callServer(component, "c.verifyPermissionSetAndFetchRecordTypes", param, helper.fetchListOfRecordTypesSuccessNew);
        }
    },
    
    createRecord : function(component, event, helper) {
        var selectedRecordTypeName = component.find("recordTypePickList").get("v.value");
        var oppId = component.get("v.recordId");
        
        if (selectedRecordTypeName != ""){
            if (oppId != null){
                // For all contracts that need to be created from Opportunity.
                var selectedRecordTypeMap = component.get("v.mapOfRecordType");
                var selectedRecordTypeId;
                
                for (var key in selectedRecordTypeMap){
                    if (selectedRecordTypeName == selectedRecordTypeMap[key]){
                        selectedRecordTypeId = key;
                        break;
                    }
                }
                
                helper.showCreateRecordModal(component, selectedRecordTypeId, "Contract");
                helper.closeModal();
            }
            
            else {
                var selectedRecordTypeMap = component.get("v.mapOfRecordType");
                var selectedRecordTypeId;
                
                for (var key in selectedRecordTypeMap){
                    if (selectedRecordTypeName == selectedRecordTypeMap[key]){
                        selectedRecordTypeId = key;
                        break;
                    }
                }
                
                helper.closeModal();
                helper.showCreateRecordModal(component, selectedRecordTypeId, "Contract");
            }
        } else {
            // Throw error, since the record type name was not selected
            var errorHeader = $A.get("$Label.c.Err");
            var errorMessage = $A.get("$Label.c.Err_MissingRecordType");
            component.find("lexbase").fireToast(errorHeader, errorMessage, "error", "pester");
        }
    },
    
    closeModal : function(component, event, helper){
        var oppId = component.get("v.recordId");
        
        if (oppId != null){
            helper.closeModal();
        }
        
        if (oppId == null){
            var homeEvt = $A.get("e.force:navigateToObjectHome");
            
            homeEvt.setParams({
                "scope": "Contract"
            });
            
            homeEvt.fire();
        }
    }
})