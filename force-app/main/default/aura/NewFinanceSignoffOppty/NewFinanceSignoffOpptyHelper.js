({
   // This function calls the fetchRecordTypeValues from LEXBase. 
   // On success callback, goes to getRecordTypeSuccess 
   getRecordTypes : function(component, param){
        component.find("lexbase").callServer(component, "c.fetchRecordTypeValues", param, this.getRecordTypesSuccess);
    },
    // This function handles the successful response from controller
    // populates the picklist with records types for finance sign-off object
    getRecordTypesSuccess : function(component, returnValue){
        var mapOfRecordTypes = returnValue;
        component.set("v.mapofrecordtype", returnValue);
        var recordTypeList = [];
        for(var key in mapOfRecordTypes){// Iterates over returned recordTypes and populates map used for picklist 
            recordTypeList.push(mapOfRecordTypes[key]);
        }
        if(recordTypeList.length === 0){// Object does not have any record types
            helper.closeModal();
            helper.showCreateRecordModal(component, "", "Finance_Sign_off__c");
        } else{
            component.set("v.lstofrecordtype", recordTypeList);
        }
    },
    // This function raises a standard createRecordEvent and parses the selected recordTypeId
    // RecordId and AccountId as prepopulated values. 
    // Uses default recordType if none has been selected 
    showCreateRecordModal : function(component, recordTypeId, entityApiName){
        var createRecordEvent = $A.get("e.force:createRecord");
        var accId = component.get("v.simplerecord.AccountId");
        var actualCreditMax = component.get("v.simplerecord.Account.Actual_Max_Credit_Limit_Amount_Granted__c");
        var totalExposureOnAccount = component.get("v.simplerecord.Account.Total_Open_Exposure_on_Account__c");
        var availableCreditLimitOnAccount = component.get("v.simplerecord.Account.Available_Credit_Limit__c");

        if(createRecordEvent){// checking if the event is supported
            if(recordTypeId){// if recordTypeId is supplied, then set recordTypeId parameter
                createRecordEvent.setParams({
                    "entityApiName": entityApiName,
                    "recordTypeId": recordTypeId,
                    "defaultFieldValues":{
                        "Opportunity__c": component.get("v.recordId"),
                        "Account__c": accId,
                        "Actual_Max_Credit_Limit_Amount_Granted__c": actualCreditMax,
                        "Total_Open_Exposure_on_Account__c": totalExposureOnAccount,
                        "Available_Credit_Limit__c": availableCreditLimitOnAccount
                    }
                });
            } else{// else create record under master recordType
                createRecordEvent.setParams({
                    "entityApiName": entityApiName,
                    "defaultFieldValues":{
                        "Opportunity__c": component.get("v.recordId"),
                        "Account__c": accId
                    }
                });
            }
            createRecordEvent.fire();
        } else{// Throws error toast message if the event is not supported
            component.find("lexbase").fireToast(component, "Error", 'This event is not supported', "error", "sticky");
        }
    },
    // This function raises a standard closeQuickAction event. Small hack to get rid of the
    // modal box created when launching a component via a Lightning Quick Action. 
    closeModal : function(component){
        var closeEvent = $A.get("e.force:closeQuickAction");
        if(closeEvent){
        closeEvent.fire();
        } else{
            component.find("lexbase").fireToast(component, "Error", 'force:closeQuickAction event is not supported in this Ligthning Context', "error", "sticky");
        }
    },
})