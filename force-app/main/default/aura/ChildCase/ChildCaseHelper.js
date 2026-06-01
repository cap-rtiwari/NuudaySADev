({
	getCaseDetails : function(component, param) {  
     //gets all fields and values from controller    
	 component.find("lexbase").callServer(component, "c.CloneSingleRecord", param, this.getCaseDetailsSuccess); 
    }, 
    
     getCaseDetailsSuccess : function(component, returnValue, event) {  
		//parses result from controller into JSON
        var JSONstring = JSON.parse(returnValue);
        //Adds ParentId property to related record
        JSONstring.ParentId = component.get("v.recordId");
        //deletes Id from JSON to avoid duplicates
        delete JSONstring.Id; 
        //raises standard createdRecordEvent - uses JSON to prepopulate fields
        //navigates back to parent record if user closes window - uses hidden attribute panelOnDestroyCallback
        var createRecordEvent = $A.get("e.force:createRecord");
        if(createRecordEvent){ //checking if the event is supported
               	createRecordEvent.setParams({
                  "entityApiName": "Case",
                  "defaultFieldValues": JSONstring,
                  "panelOnDestroyCallback": function(event) {
                  $A.get("e.force:navigateToSObject").setParams({
                    recordId: component.get("v.recordId"),
                    slideDevName: "detail"
                }).fire();
            }  
             });  
              createRecordEvent.fire();
        } else{
            component.find("lexbase").fireToast(component, "Error", 'This event is not supported', "Error", "sticky"); 
        }  
    }
    
})