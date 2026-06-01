({
    createSubsidywithRecordID : function(component){
        $A.get("e.force:closeQuickAction").fire();
        var flag=false;
        var accHeadSegment = component.get("v.simpleRecord.Head_Segment__c");
        var accSegmentLevel2 = component.get("v.simpleRecord.Account_Segment_Level_2__c");//holds the segement level 2 field from Opportunity which intern come from Account
        var accSegmentType = component.get("v.simpleRecord.Current_Segment_Type__c");
        var accId = component.get("v.simpleRecord.AccountId");
        var oppId = component.get("v.simpleRecord.Id");	
        var message="Error in Subsidy Creation";
        //if (accHeadSegment== 'Business Solutions' && (accSegmentType.startsWith('BA') || accSegmentType.startsWith('BN'))){
        if (accSegmentLevel2== 'B' && (accSegmentType.startsWith('BA') || accSegmentType.startsWith('BN'))){
            var param = {"objectName" : "Subsidy__c","RecordType":"Subsidy_Medium_Customers"};
            flag=true;
        }
        //else if ((accHeadSegment== 'Business Solutions' && (!accSegmentType.startsWith('BA') || !accSegmentType.startsWith('BN'))) || accSegmentLevel2== 'SEL') {
        else if ((accSegmentLevel2== 'B' && (!accSegmentType.startsWith('BA') || !accSegmentType.startsWith('BN'))) || accSegmentLevel2== 'SEL') {
            var param = {"objectName" : "Subsidy__c","RecordType":"Subsidy_Small_Customers"};
            flag=true;
        } 
        /*else if (accHeadSegment== 'SMB - Small Medium Business' ) {
            console.debug("inside SMB - Small Medium Busines")
            var param = {"objectName" : "Subsidy__c","RecordType":"Subsidy_Small_Customers"};
            flag=true;
        }*/ 
       //else if (accHeadSegment=='Enterprise Solutions') {
        else if (accSegmentLevel2=='KA') {
           // var param = {"objectName" : "Subsidy__c","RecordType":"Subsidy Small Customers"};
            message="You can create subsidies on enterprise customers only from bid intelligence cases.";
        } 
        if (flag){
        //Fetches the Record ID for a given RecordType Name.
        component.find("lexbase").callServer(component, "c.fetchRecordID", param, this.CreateSubsidywithRecordIDSuccess);
        }else
        {
       	//show toast to display error message.
 			component.find("lexbase").fireToast(component, message, 'Error', "error", "sticky"); 
        }
    }, 
    
    CreateSubsidywithRecordIDSuccess : function(component, returnValue){
        $A.get("e.force:closeQuickAction").fire();
        component.set("v.Record_ID", returnValue);
        var oppBusinessArea = component.get("v.simpleRecord.Business_Area__c ");
        var accId = component.get("v.simpleRecord.AccountId");
        var oppId = component.get("v.simpleRecord.Id");
        var RecordID = component.get("v.Record_ID");
        var createRecordEvent = $A.get("e.force:createRecord");
        if(createRecordEvent){ //checking if the event is supported
            if(RecordID){
                //Creates a case record of recordID returned from Apex call.
                createRecordEvent.setParams({
                    "entityApiName": "Subsidy__c",
                    "recordTypeId": RecordID,
                    "defaultFieldValues":{
                        "Account_Name__c": accId,
                        "Opportunity__c": oppId,
                    },
                });
            }
            else{//else create record under master recordType
                createRecordEvent.setParams({
                    "entityApiName":  "Subsidy__c",
                    "defaultFieldValues": {
                        "Account_Name__c": accId,
                        "Opportunity__c": oppId,
                    }
                });
            }
            createRecordEvent.fire();
        } else{
            component.find("lexbase").fireToast(component, "Error", 'This event is not supported', "error", "sticky"); 
        }
        
    },
    
})