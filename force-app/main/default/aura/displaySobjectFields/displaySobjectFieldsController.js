({
	doInit : function(component, event, helper) {
		var varSobject = component.get("v.objSobject");
        var api = component.get("v.fieldapi");
        component.set("v.fielvalue", varSobject[api]);
	}
})