({
	doInit: function(component, event, helper) {
        var recId = component.get("v.recordId");
        var fields = component.get("v.fieldsToDisplay");
        if (recId != null || recId !== undefined){
        	component.find("LEXBase").callServer(component, "c.getFieldValues", {"fieldNames" : fields, recordId : recId}, helper.callServerSuccess);      
        }
    },  
})