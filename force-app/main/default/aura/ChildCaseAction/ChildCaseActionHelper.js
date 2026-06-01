({
    fetchListOfRecordTypes: function(component, event, helper) {
        var action = component.get("c.fetchRecordTypeValuesByUser");
        //pass the object name here for which you want to fetch record types
        action.setParams({"objectName" : "case"});
        action.setCallback(this, function(response) {
            var mapOfRecordTypes = response.getReturnValue();
            component.set("v.mapOfRecordType", mapOfRecordTypes);           
            var recordTypeList = [];
            
            //Creating recordTypeList from retrieved Map
            for (var key in mapOfRecordTypes){
                recordTypeList.push(mapOfRecordTypes[key]);
            }            
            component.set("v.lstOfRecordType", recordTypeList); 
            component.set("v.FirstlstOfRecordType", recordTypeList[0]);
        });
        $A.enqueueAction(action);
    },
    
    showCreateRecordFormWithDefaultValues : function(component, recordTypeId, entityApiName) {
      
        var str = component.get("v.jsonStrings");
        var JSONstring = JSON.parse(str);
        // Adds ParentId property to related record to ensure child relation to parent
        JSONstring.ParentId = component.get("v.recordId");
		
        if(JSONstring.RecordTypeId != recordTypeId) {
            JSONstring.Department__c = '';
            JSONstring.Project_type__c = '';
        }
        JSONstring.RecordTypeId = recordTypeId;
        // Do not copy these fields from the parent case
        JSONstring.Case_Submission_Date__c = undefined;
        JSONstring.Case_Sub_Date__c = undefined;
        JSONstring.SVL_Arrival_CurrentPool_DateTime__c = undefined;
        JSONstring.Resum_Date__c = undefined;

        if(component.get("v.selectedRecordTypeName").startsWith('Customer Care')) {
            JSONstring.Case_Comment__c = '';
        }
        if(component.get("v.selectedRecordTypeName").startsWith('Customer Care Service Request')) {
            JSONstring.Administartive_Task__c  = false;
            JSONstring.Description_guidance__c = '';
            JSONstring.Closed_Counter__c = 0;
            JSONstring.Days_Opened__c  = 0;
            JSONstring.Exemption_for_specific_fees__c = false;
            JSONstring.Expected_Date_to_Restart__c = '';
            JSONstring.Has_Ticket_Case__c  = false;
            JSONstring.Immediate_Credit__c = false;
            JSONstring.In_Progress_Counter__c = 0;
            JSONstring.New_Counter__c = 0;
            JSONstring.Number_of_Inbound_Emails__c = 0;
            JSONstring.Open_Ticket_Count__c  = 0;
            JSONstring.Original_Pool__c = '';
            JSONstring.On_Hold_Counter__c = 0;
            JSONstring.On_Hold_Expired_counter__c = 0;
            JSONstring.Order_Handling_Pool2__c = '';
            JSONstring.Order_Responsible__c = false;
            JSONstring.Pending_Counter__c = 0;
            JSONstring.Pending_Expired_counter__c = 0;
            JSONstring.Prevent_Status_Change_to_Ready_for_Work__c  = false;
            JSONstring.Reservation_Notes__c = '';
            JSONstring.Origin = 'Manual';
            JSONstring.SVL_Arrival_CurrentPool_DateTime__c = '';
            JSONstring.SVL_Business_Hours_SubmissionToClosed_PB__c = '';
            JSONstring.SVL_BusinessHours_CurrentPoolToClosed_PB__c = '';
            JSONstring.SVL_BusinessHours_CurrentPoolToHold_PB__c = '';
            JSONstring.SVL_Latest_OnHold_Timestamp__c = '';
            JSONstring.SVL_Pool_Change_Counter__c = 0;
            JSONstring.SVL_Target_TEXT__c = '';
            JSONstring.SVL_Total_OnHold_Time_Calc__c = 0;
            JSONstring.SVL_Total_Pool_On_Hold_Time_Calc__c = 0;
        }
        // Open the create record form
        var createRecordEvent = $A.get("e.force:createRecord");

        // Safeguarding: If somehow the record type ID was not set, we go with the master record type
        if (createRecordEvent){ //checking if the event is supported
            if (recordTypeId){ // if recordTypeId is supplied, then set recordTypeId parameter
                createRecordEvent.setParams({
                    "entityApiName": "Case",
                    "recordTypeId": recordTypeId,
                    "defaultFieldValues": JSONstring,
                    "panelOnDestroyCallback": function(event) {
                        $A.get("e.force:navigateToSObject").setParams({
                            recordId: component.get("v.recordId"),
                            slideDevName: "detail"
                        }).fire();
                    }  
                });
            } else {
                createRecordEvent.setParams({
                    "entityApiName": entityApiName,
                    "defaultFieldValues": { "defaultFieldValues": JSONstring}
                }); 
            }
            createRecordEvent.fire();
        }
        else{
            alert('This event is not supported');
        }
    },
        
    formObjectRecordFieldsAsJSON: function(component, event, helper){
        // First we get the JSON from the backend controller
        var action = component.get("c.fetchObjectRecordFieldsAsJSON");
        
        // Pass the object record ID here for which you want to fetch record types
        action.setParams({"recordId" :  component.get("v.recordId")});      
        action.setCallback(this, function(response) {
            var jsonString = response.getReturnValue();
            component.set("v.jsonStrings", jsonString);             
        });            
        $A.enqueueAction(action);
    }
})