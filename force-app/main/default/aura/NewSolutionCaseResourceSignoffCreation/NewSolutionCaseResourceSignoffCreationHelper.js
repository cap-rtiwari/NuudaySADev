({
    createCaseOnRecordType : function(component, param){
        //call aura method from LEXBase:
        component.find("lexbase").callServer(component, "c.fetchRecordTypeValues", param, this.createCaseOnRecordTypeSuccess);
    },
    
    createCaseOnRecordTypeSuccess : function(component, returnValue){
        var mapOfRecordTypes = returnValue;
        var accId = component.get("v.simpleRecord.AccountId");
        var oppId = component.get("v.simpleRecord.Opportunity__c");
        var parentId = component.get("v.simpleRecord.Id");
        component.set("v.mapOfRecordType", returnValue);
        var result=component.get("v.mapOfRecordType");
        var existingRecordTypeID=component.get("v.simpleRecord.RecordTypeId");
        var createRecordEvent = $A.get("e.force:createRecord");
        var NewCaseRecordTypeID;
        var NewCaseRecordType='NetDesign Request';
        for(var key in mapOfRecordTypes){
            // Match existing recordType ID to fetch recordTypeName and set the NewCaseRecordType value.
            if(key===existingRecordTypeID && mapOfRecordTypes[key]==='Solution Design Handling' ){
                var ParentRecordName=  mapOfRecordTypes[key];
                NewCaseRecordType='Solution Design Request';
            }
        }
        // Fetches the RecordTypeID for the derived CaseRecordType to be created.
        for(var key in mapOfRecordTypes){
            console.log("new Record type :::",NewCaseRecordType);
            if(mapOfRecordTypes[key]===NewCaseRecordType){
                NewCaseRecordTypeID=key;
                console.log("in IF in 2nd FOR:::");
            }
        }
        if(createRecordEvent){ //checking if the event is supported
            if(NewCaseRecordTypeID){
                //Creates a case record of recordID returned from Apex call.
                createRecordEvent.setParams({
                    "entityApiName": "Case",
                    "recordTypeId": NewCaseRecordTypeID,
                    "defaultFieldValues":{
                        "AccountId": accId,
                        "Opportunity__c": oppId,
                        "Priority": "Medium",
                        "ParentId": parentId
                    },
                });   
            } else{//else create record under master recordType
                createRecordEvent.setParams({
                    "entityApiName":  "Case",
                    "defaultFieldValues":{
                        "AccountId": accId,
                        "Opportunity__c": oppId,
                        "Priority": "Medium",
                        "ParentId": parentId
                    }
                });
            }
            createRecordEvent.fire();
        } else{
            component.find("lexbase").fireToast(component, "Error", 'This event is not supported', "error", "sticky"); 
        }
        
        
    },
    
})