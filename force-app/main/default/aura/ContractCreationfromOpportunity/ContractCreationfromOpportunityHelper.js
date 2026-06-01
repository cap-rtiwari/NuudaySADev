({
    fetchListOfRecordTypes : function(component, param){
        // Call aura method from LEXBase
        component.find("lexbase").callServer(component, "c.fetchRecordTypeValues", param, this.fetchListOfRecordTypesSuccess);
    },
    
    fetchListOfRecordTypesSuccessNew : function(component, returnValue){
        
        if (returnValue && returnValue !== 'null' && returnValue !== 'undefined'){
            var mapOfRecordTypes = returnValue;
            var recordTypeList = [];
            component.set("v.mapOfRecordType", returnValue);
            
            for (var key in mapOfRecordTypes){
                recordTypeList.push(mapOfRecordTypes[key]);
            }
            
            component.set("v.lstOfRecordType", recordTypeList);
        } else {
            if (component.get("v.recordId") == null){
                // It is contract list view page
                component.find("lexbase").fireToast(component, $A.get("$Label.c.ComponentContract_CreationError"), "Cannot create contract", "Error", "pester");
                var urlEvent = $A.get("e.force:navigateToURL");
                
                urlEvent.setParams({
                    "url" : "/800/o"
                });
                urlEvent.fire();
            } else {
                // It is Opportunity detail page
                var urlEvent = $A.get("e.force:navigateToSObject");
                urlEvent.setParams({
                    "recordId" : component.get("v.recordId")
                });
            }
        }
    },
    
    fetchListOfRecordTypesSuccess : function(component, returnValue){
        var mapOfRecordTypes = returnValue;
        var recordTypeList = [];
        component.set("v.mapOfRecordType", returnValue);
        
        for (var key in mapOfRecordTypes){
            recordTypeList.push(mapOfRecordTypes[key]);
        }
        
        //Check if object has any record types
        if (recordTypeList.length == 0){
            helper.closeModal();
            helper.showCreateRecordModal(component, "", "Contract");
        } else {
            component.set("v.lstOfRecordType", recordTypeList);
        }
    },
    
    showCreateRecordModal : function(component, recordTypeId, entityApiName) {
        var createRecordEvent = $A.get("e.force:createRecord");
        // Checking if the event is supported
        if (createRecordEvent){
            
            // If recordTypeId is supplied, then set parameters for creating the record
            if (recordTypeId){
                // If the TCV is null, then we don't set the default field value
                if (component.get("v.simpleRecord.TCV__c") === null){
                    createRecordEvent.setParams({
                        "entityApiName" : entityApiName,
                        "recordTypeId" : recordTypeId,
                        "defaultFieldValues": {
                            "Status" : "Draft",
                            "AccountId" : component.get("v.simpleRecord.AccountId"),
                            "CompanySignedId" : component.get("v.simpleRecord.OwnerId"),
                            "SourceOpportunity__c" : component.get("v.simpleRecord.Opportunity_Number__c"),
                            "SBQQ__Opportunity__c" :component.get("v.recordId"),
                            "ContractTerm" : component.get("v.simpleRecord.Duration__c")
                        }
                    });
                } else {
                    // If the TCV is populated, then we set the default field value
                    createRecordEvent.setParams({
                        "entityApiName" : entityApiName,
                        "recordTypeId" : recordTypeId,
                        "defaultFieldValues": {
                            "Status" : "Draft",
                            "AccountId" : component.get("v.simpleRecord.AccountId"),
                            "CompanySignedId" : component.get("v.simpleRecord.OwnerId"),
                            "SourceOpportunity__c" : component.get("v.simpleRecord.Opportunity_Number__c"),
                            "Total_Contract_Value__c" : component.get("v.simpleRecord.TCV__c"),
                            "SBQQ__Opportunity__c" :component.get("v.recordId"),
                            "ContractTerm" : component.get("v.simpleRecord.Duration__c")
                        }
                    });
                }
            } else {
                // Else create record with master recordType
                createRecordEvent.setParams({
                    "entityApiName" : entityApiName,
                    "defaultFieldValues" : {
                        "AccountId" : component.get("v.simpleRecord.AccountId"),
                        "SBQQ__Opportunity__c" :component.get("v.recordId"),
                        "Status" :"Draft"
                    }
                });
            }
            
            createRecordEvent.fire();
        } else {
            component.find("lexbase").fireToast(component, "Error", 'This event is not supported', "Error", "sticky");
        }
    },
    
    closeModal : function(component){
        var closeEvent = $A.get("e.force:closeQuickAction");
        if (closeEvent){
            closeEvent.fire();
        } else {
            component.find("lexbase").fireToast(component, "Error", 'force:closeQuickAction event is not supported in this Ligthning Context', "error", "sticky");
        }
    },
    // Check if the Opportunity duration is added. If not, close the Contract creation model.
    // Check if the Oppotunity type is Renegotiation. If so, add a warning to ensure that user
    // is not creating a new Contract on Renegotiation Opportunity and Extending the old Contract as well.
     validateOppDetailsOnContractCreation : function(component, returnValue){
         if (!returnValue.durationRequired){
             component.find("lexbase").fireToast(component,$A.get("$Label.c.X1_Opportunity_Duration_should_be_entered_before_creating_a_Contract"), "Please fill the duration before Contract creating ", "Error", "pester");
             var closeEvent = $A.get("e.force:closeQuickAction");
                if (closeEvent){
                    closeEvent.fire();
                }    
         } else if(returnValue.isRenegotiation){
             component.find("lexbase").fireToast(component,$A.get("$Label.c.WarningMessageOnDuplicateContracts"), "Dont duplicate contracts", "Warning", "sticky"); 
         } else if (returnValue.TCVRequired){
             component.find("lexbase").fireToast(component,$A.get("$Label.c.TCVMandatoryForOldOpportunity"), "Please fill Total Contract value", "Error", "sticky"); 
         	 var closeEvent = $A.get("e.force:closeQuickAction");
             if (closeEvent){
                 closeEvent.fire();
             }  
         }
         
    }
    
})