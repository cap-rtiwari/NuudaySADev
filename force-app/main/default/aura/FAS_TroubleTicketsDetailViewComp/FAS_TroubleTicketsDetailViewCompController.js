({
    //Method initializes the individual FASO data
	doInit : function(component, event, helper) {
        console.log('in doInit');
        helper.showSpinner(component);
		helper.initHelper(component);
	},
    //Method toggles the spinner visibility
    toggleSpinner:function(cmp,event){
        var spinner = cmp.find("spinner");
        $A.util.toggleClass(spinner, "slds-hide");
    }
})