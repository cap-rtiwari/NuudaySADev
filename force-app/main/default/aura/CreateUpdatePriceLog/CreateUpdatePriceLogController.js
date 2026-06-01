({
	verify_fetchListOfRecordTypes: function(component, event, helper) {
       
           var validateUser = component.get("c.validateAccess");
        	validateUser.setCallback(this, function(response) {
                if(response.getReturnValue()){
                    var param = '';
                    
            if(component.get("v.recordId") == null){//context is pricelog list view
                param = {"objectName" : "Price_Log__c","verifyPermission":true};
            }else{//Context is opportunity detail page
                param = {"objectName" : "Price_Log__c","verifyPermission":false};
            }
                    component.set("v.validateAccess","true");
                    component.find("lexbase").callServer(component, "c.fetchPriceLogRecordTypes", param, helper.fetchListOfRecordTypesSuccess);
                }else{
                    component.set("v.validateAccess","false");
                  //  helper.closeModal();
                  //  component.find("LEXBase").fireNotice("No Access!!", $A.get("$Label.c.Insufficint_rights"), $A.get("$Label.c.Insufficint_rights"), "error", function(){ });
                }
                
            });
         
           
          $A.enqueueAction(validateUser);
    },
    createRecord: function(component, event, helper) {
       // component.find("LEXBase").callServer(component, "c.getSession", {"absPlanId" :"bcd"},helper.getSessionHelper);
       
        var selectedRecordTypeName = component.find("recordTypePickList").get("v.value");
        
        var action = component.get("c.getSession");
        action.setParams({ OppyId : component.get("v.recordId"),PriceLogType : selectedRecordTypeName});

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
               
            var link = document.createElement("a");
            console.log('after link...' + response.getReturnValue());
            
            link.setAttribute('download','abcd');
            //To set the content of the file
            link.href = response.getReturnValue();//uri;
            
            //set the visibility hidden so it will not effect on your web-layout
            link.style = "visibility:hidden";
            
            //this part will append the anchor tag and remove it after automatic click
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
                
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + 
                                 errors[0].message);
                        
                    }
                } else {
                    
                }
            }
        });

        // optionally set storable, abortable, background flag here

        // A client-side action could cause multiple events, 
        // which could trigger other events and 
        // other server-side action calls.
        // $A.enqueueAction adds the server-side action to the queue.
        helper.closeModal();
        $A.enqueueAction(action);
    }
})