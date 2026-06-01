({
	showSuccessMessage : function(component) {
       var title = $A.get("$Label.c.Lead_Creation_Success");
       var message = $A.get("$Label.c.Lead_Creation_Success_Message");
       var type = 'success';
       var mode = 'dismissable';
       component.find("LEXBase").fireToast(title, message, type, mode); 
	},
    
    showErrorMessage : function(component) {
       var title = $A.get("$Label.c.Lead_Creation_Failure");
       var message = $A.get("$Lead_Creation_Failure_Message");
       var type = 'error';
       var mode = 'dismissable';
       component.find("LEXBase").fireToast(title, message, type, mode); 
	}, 

})