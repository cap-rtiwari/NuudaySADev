({
	callServerSuccess : function(component, returnValue) {
		var lstOfFieldsWithValues = returnValue;
              
		component.set("v.fieldsToDisplayList", lstOfFieldsWithValues);
		
	}
})