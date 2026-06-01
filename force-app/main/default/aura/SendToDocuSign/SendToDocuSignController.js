({
    doInit : function(component, event, helper) {

       // component.find("LEXBase").callServer(component, "c.redirectToDocuSign", {"recordId" :component.get('v.recordId') }, helper.redirectHelper);
        var action  = component.get("c.redirectToDocuSign");
        action.setParams({
            "recordId": component.get("v.recordId")
        });
        action.setCallback(this,function (a){
            var stat = a.getReturnValue();
            console.log('in callback .....'); 
        });
        $A.enqueueAction(action);
        
    }
})