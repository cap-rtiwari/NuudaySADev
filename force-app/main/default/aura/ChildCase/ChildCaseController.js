({
	doInit : function(component, event, helper) {
        
        //extracts parameters form url and assigns to components attributes
        var myPageRef = component.get("v.pageReference");
        component.set("v.recordId", myPageRef.state.c__recordId);

        //sets parameters to be used for callServer
        var param = {"recordId": component.get("v.recordId")};
        helper.getCaseDetails(component, param);
	}

})