({
	
    handleOnload : function(component, event, helper) {
        //default values in form to remove potential stale cache data
        component.find("accountLookup").set("v.value", null);
        component.find("contactLookup").set("v.value", null);
        component.find("descriptionField").set("v.value", null);
        component.find("leadSourceField").set("v.value", null); 
        component.find("leadRatingField").set("v.value", null);
        component.find("leadTypeField").set("v.value", null); 
        component.find("leadProductofInterestField").set("v.value", null); 
        component.find("leadAssignmentField").set("v.value", false); 
        
        //Pre-populates account filed on load
        var myPageRef = component.get("v.pageReference");
        var accountId = myPageRef.state.c__accountId;
        component.find("accountLookup").set("v.value", accountId);  
     },
    handleOnSubmit : function(component, event, helper) {
        //Pre-populates the required fields to save lead record
        event.preventDefault();
    	var fields = event.getParam("fields");
    	fields["Company"] = "undefined";
    	fields["FirstName"] = "undefined";
        fields["LastName"] = "undefined";
        fields["OwnerId"] = $A.get("$SObjectType.CurrentUser.Id");
		component.find("form").submit(fields);  
  
    },
    
   handleOnError : function(component, event, helper) {
     // helper.showErrorMessage(component);
    },
    
    handleOnSuccess : function(component, event, helper) {
        
        var payload = event.getParams().response;
        event.preventDefault(); 
        
        //Show success message 
		helper.showSuccessMessage(component);

		//navigate to newly created lead record
        var navService = component.find("navService");
	    var pageReference = {
    	    type: 'standard__recordPage',
        	attributes: {
            	"recordId": payload.id,
            	"objectApiName": "Lead",
            	"actionName": "view"
        		}
    		}
            navService.navigate(pageReference); 
          }
           
    })