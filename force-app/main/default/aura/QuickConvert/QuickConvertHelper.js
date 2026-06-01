({
     
    quickConvertLEX : function(component){
        //Parameters 
        var param = {"recordId": component.get("v.recordId")}
        
        //call aura method from LEXBase:
        component.find("LEXBase").callServer(component, "c.convertIt", param, this.quickConvertLEXSuccess);       
    }, 
    quickConvertLEXSuccess : function(component, returnValue){
			
        	$A.get("e.force:closeQuickAction").fire();
            $A.get("e.force:refreshView").fire();
                    var sObjectEvent = $A.get("e.force:navigateToSObject");
                    sObjectEvent.setParams({
                        "recordId": returnValue,
                        "slideDevName": "detail"
                    });
                    sObjectEvent.fire();
                    //Fire Toast to display success message
                   	var title = $A.get("$Label.c.Lead_Conversion_Success");
                   	var message = $A.get("$Label.c.Lead_Conversion_Success_Message");
                   	var  type = 'success';
                   	var mode = 'dismissable';
                    component.find("LEXBase").fireToast(title, message, type, mode);
             
        
    }
})