({
    doInit : function(component, event, helper) {
        console.log('in do init');
        component.find("LEXBase").callServer(component, "c.getMessageOnOpp", {"oppId" :component.get('v.recordId') }, helper.getMessageOnOppHelper);
        component.find("LEXBase").callServer(component, "c.getContractInfoOnOpp", {"oppId" :component.get('v.recordId') }, helper.getContractInfoHelper);
    },
    gotoURL : function (component, event, helper) {
    var navEvt = $A.get("e.force:navigateToSObject");
    navEvt.setParams({
        "recordId": component.get('v.ContractId'),
      "slideDevName": "related"
    });
    navEvt.fire();
	}


})