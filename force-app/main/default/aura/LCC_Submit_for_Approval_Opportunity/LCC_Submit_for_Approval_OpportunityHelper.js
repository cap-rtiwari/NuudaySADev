({
    //Submit the simpleRecord for approval via an Apex class
    submitForApproval : function(component) {
        component.find("LEXBase").callServer(component, "c.submitForApproval", {recordId : component.get("v.simpleRecord.Id")}, this.submitForApprovalSuccess);
    },
    submitForApprovalSuccess: function(component, returnValue){ 
    }
})