({
	onCallServer : function(component, event, helper) {
        //get the method parameters
		var params = event.getParams().arguments;
        var callerComponent = params.component;
        var controllerMethod = params.controllerMethod;
        var actionParameters = params.actionParameters;
        var setStorable = params.setStorable;
        var successCallback = params.successCallback;
        var errorCallback = params.errorCallback;
        var disableErrorNotification = params.disableErrorNotification;
        var isBackground = params.isBackground;
        var isAbortable = params.isAbortable;
        helper.callServer(component, callerComponent, controllerMethod, actionParameters, setStorable, successCallback, errorCallback, disableErrorNotification, isBackground, isAbortable);
	}, 
    
    oncallServerPromise : function(component, event, helper) {
        const that = this;
       	var params = event.getParams().arguments;
        var callerComponent = params.component;
        var controllerMethod = params.controllerMethod;
        var actionParameters = params.actionParameters;
        var setStorable = params.setStorable;
        var disableErrorNotification = params.disableErrorNotification;
        var isBackground = params.isBackground;
        var isAbortable = params.isAbortable;           
        helper.callServerPromise(component, callerComponent, controllerMethod, actionParameters, setStorable, disableErrorNotification, isBackground, isAbortable);
    }, 
    onShowSpinner : function(component, event, helper) {
       	//get the method parameters
		var params = event.getParams().arguments;
        var callerComponent = params.component;
        helper.showSpinner(callerComponent);
	}, 
    
    onHideSpinner : function(component, event, helper) {
       	//get the method parameters
		var params = event.getParams().arguments;
        var callerComponent = params.component;
        helper.hideSpinner(callerComponent);
	},
    
    onFireToast : function(component, event, helper) {
        //get the method parameters
        var params = event.getParams().arguments;
        var title = params.title;
        var message = params.message;
        var variant = params.variant;
        var mode = params.mode;
        helper.fireToast(component, title, message, variant, mode);
    },
    
    onFireNotice : function(component, event, helper) {
        //get the method parameters
        var params = event.getParams().arguments;
        var title = params.title;
        var header = params.header;
        var message = params.message;
        var variant = params.variant;
        var closeCallback = params.closeCallback;
        helper.fireNotice(component, title, header, message, variant, closeCallback);
    }
})