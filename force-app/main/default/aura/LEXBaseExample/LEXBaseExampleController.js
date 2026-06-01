({
    //Refer to the LEXBase components fireNotice function
	fireToast : function(component, event, helper) {
		component.find("LEXBase").fireToast("title1", "message1", "error", "dismissible");
	},
    
    //Refer to the LEXBase components fireNotice function
    fireNotice : function(component, event, helper) {
        component.find("LEXBase").fireNotice("title1", "message1", "header", "info", function(){alert("This function fires after the user closes the notice")});
	}, 
    
    //Refer to the LEXBase components callServer function
    callServer : function(component, event, helper) {
        component.find("LEXBase").callServer(component, "c.fetchRecordTypeValues", {"objectName" : "Case"}, helper.callServerSuccess);
    }, 
    
    //Refer to the LEXBase components callServerPromise function
    callServerPromise : function(component, event, helper) {
        component.find("LEXBase").callServer(component, "c.fetchRecordTypeValues", {"objectName" : "Case"}, helper.callServerPromiseSuccess);
    }, 
    
    //Refer to the LEXBase components showSpinner function
    showSpinner : function(component, event, helper) {
		component.find("LEXBase").showSpinner(component);
	},
    
    //Refer to the LEXBase components hideSpinner function
    hideSpinner : function(component, event, helper) {
		component.find("LEXBase").hideSpinner(component);
	}, 
    
})