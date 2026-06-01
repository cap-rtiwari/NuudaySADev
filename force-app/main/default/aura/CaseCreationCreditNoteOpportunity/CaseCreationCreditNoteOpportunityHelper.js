({
	createCaseOnRecordType : function(component){
        var oppBusinessArea = component.get("v.simpleRecord.Business_Area__c ");
        if (oppBusinessArea == 'Operator' || oppBusinessArea == 'Cloud Solution'){
            var param = {"objectName" : "Case","RecordType":"Order_Request"};
        }else
        {  var param = {"objectName" : "Case","RecordType":"Order_Request_SH"};
        }
        //Fetches the Record ID for a given RecordType Name.
       component.find("lexbase").callServer(component, "c.fetchRecordID", param, this.createCaseonRecordTypeSuccess);
       },
    
    createCaseonRecordTypeSuccess : function(component, returnValue){
        $A.get("e.force:closeQuickAction").fire();
        component.set("v.Record_ID", returnValue);
        var RecordID2 = component.get("v.Record_ID");
        var oppBusinessArea = component.get("v.simpleRecord.Business_Area__c ");
        var accId = component.get("v.simpleRecord.AccountId");
        var oppId = component.get("v.simpleRecord.Id");
        var object = component.get("v.objectName");                 
        var RecordID = component.get("v.Record_ID");
        var createRecordEvent = $A.get("e.force:createRecord");
         if(createRecordEvent){ //checking if the event is supported
         if(RecordID){
         //Creates a case record of recordID returned from Apex call.
        createRecordEvent.setParams({
                "entityApiName": "Case",
                "recordTypeId": RecordID,
                "defaultFieldValues":{
                    "AccountId": accId,
                    "Opportunity__c": oppId
                    
                },
            }); 
         }
        else{//else create record under master recordType
                createRecordEvent.setParams({
                "entityApiName": "Case",
                "defaultFieldValues":{
                    "AccountId": accId,
                    "Opportunity__c": oppId
                    
                },
            });   
            }
            createRecordEvent.fire();
        } else{
            component.find("lexbase").fireToast(component, "Error", 'This event is not supported', "error", "sticky"); 
        }
      
  },
})