({
	getMessageOnOppHelper : function(component, returnValue) {
		console.log('in helper'+returnValue);
		component.set("v.showMessage",returnValue);
	},
    getContractInfoHelper : function(component, returnValue) {
		console.log('in helper contract'+returnValue);
      component.set("v.ContractId",returnValue);
	}
    
    
})