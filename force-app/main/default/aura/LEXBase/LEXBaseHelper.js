({
    /*
     * This method will call the server side action and will execute callback method
     * it will also show error if any
     * @param component (required) - LEXBase component
     * @param callerComponent (required) - Calling component
     * @param controllerMethod (required) - Server side method name
     * @param successCallback (required) - Callback function to be executed on server response
     * @param actionParameters (optional) - parameter values to pass to server
     * @param setStorable(optional) - if true, action response will be stored in cache
     * */
    callServer : function(component, callerComponent, controllerMethod, actionParameters, setStorable, successCallback, errorCallback, disableErrorNotification, isBackground, isAbortable) {
        var action = null;
        //check if controllerMethod is in callerComponent or in LEXBase component
         try { 
        action = callerComponent.get(controllerMethod);
            }
        catch(errors) {    
            //log error  
        }
        if (action == null){ 
            action = component.get(controllerMethod);
        }
        //sets parameters if any
        if (actionParameters) {
            action.setParams(actionParameters);
        } 
        //set storable, if passed as parameter
        if(setStorable){
            action.setStorable();
        }
        this.showSpinner(callerComponent);
        action.setCallback(this,function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                this.hideSpinner(callerComponent);
                //pass returned value to callback function on success 
                successCallback(callerComponent,response.getReturnValue());  
            } 
            else if (state === "ERROR") {
                //hide spinner
                this.hideSpinner(callerComponent);
                var errors = response.getError();
                //Error handler function
                this.handleErrors(actionParameters, errors);
                // Call custom error callback if applicable
                if (actionParameters.errorCallback) {
                    actionParameters.errorCallback(errors);
                }
            }
        });
        
        $A.enqueueAction(action);
    },
    
    callServerPromise : function(component, callerComponent, controllerMethod, actionParameters, setStorable, disableErrorNotification, isBackground, isAbortable) {
        var that = this;
        return new Promise(function(resolve,reject) {
            var action = null;
            //check if controllerMethod is in callerComponent or in LEXBase component
            try { 
       			action = callerComponent.get(controllerMethod);
            }
        	catch(errors) {    
            //log error  
        	}
            if (action == null){ 
                action = component.get(controllerMethod);
            }
            //sets parameters if any
            if (actionParameters) {
                action.setParams(actionParameters);
            }
            //set storable, if passed as parameter
            if(setStorable){
                action.setStorable();
            } 
            // Set action to execute in background if applicable    
            if(isBackground){
                action.setBackground();
            }      
            // Set action as abortable if applicable
            if (isAbortable) {
                action.setAbortable();
            }   
            that.showSpinner(callerComponent); 
            action.setCallback(that,function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    resolve(callerComponent,response.getReturnValue());
                } 
                else if (state === "ERROR") {
                    that.hideSpinner(callerComponent);
                    var errors = response.getError();
                    that.handleErrors(actionParameters, errors);
                    reject(errors);  
                }
            });
            $A.enqueueAction(action);
        });
    },
    
    showSpinner : function (component) {
        var spinner;
        try {
            spinner = component.find('spinner');
            $A.util.removeClass(spinner, "slds-hide");
        }
        catch(errors) {    
            //log error  
        }
        
    }, 
    
    hideSpinner : function (component) {
        var spinner;
        try {
            spinner = component.find('spinner');
            $A.util.addClass(spinner, "slds-hide");
        }
        catch(errors) {    
            //log error  
        }    
    },
    
    /* Check if the current user s running in Lightning Experience (LEX) or Classic
     * Returns true for LEX and false for Classic
     */
    isLightningExperience: function() {
        var toast = $A.get("e.force:showToast");
        if (toast){
            return true;
        } else {
            return false;
        }
    },
    
    /*
     * Fire a toast, if the user is using LEX, configurable via the four parameters. 
     * @param title (required) - Title of the toast, keep it short
     * @param message (required) - Toast message, smaller font, more descriptive message to the end user
     * @param variant (required) - Toast variant, can be either "info", "success", "warning" or "error"
     * @param mode (required) - Toast mode, can be either "dismissible", "pester" or "sticky"
     * https://developer.salesforce.com/docs/atlas.en-us.212.0.lightning.meta/lightning/ref_lightning_notificationsLibrary.htm
     * */
    fireToast : function(component, title, message, variant, mode) {
        if (this.isLightningExperience()) {
            component.find('notifLib').showToast({
                "variant": variant,
                "title": title,
                "mode": mode,
                "message": message
            });
        }
    },
    
    /*
     * Fire a notice, if the user is using LEX, configurable via the four parameters. 
     * @param title (required) - Title of the notice, keep it short
     * @param header (required) - Notice header, displayed at the top of the notice
     * @param message (required) - Notice message, smaller font, more descriptive message to the end user
     * @param variant (required) - Notice variant, can be either "info", "warning" or "error"
     * @param closeCallback (optional) - A callback that’s called when the notice is closed
     * https://developer.salesforce.com/docs/atlas.en-us.212.0.lightning.meta/lightning/ref_lightning_notificationsLibrary.htm
     * */
    fireNotice : function(component, title, header, message, variant, closeCallback) {
        if (this.isLightningExperience()) {
            component.find('notifLib').showNotice({
                "title": title,
                "header":header,
                "message": message,
                "variant":variant,
                "closeCallback":closeCallback
            });
        }
    }, 
    
    handleErrors : function(actionParameters, errors) {
        const helper = this;
        // Display error if applicable
        if (actionParameters.disableErrorNotification === true) {
            return;
        }
        
        // Retrieve and display the error message(s) sent by the server
        let isUnknownError = true;
        if (typeof errors !== 'undefined' && Array.isArray(errors) && errors.length > 0) {
            errors.forEach(function(error) {
                // Check for 'regular' errors
                if (typeof error.message !== 'undefined') {
                    helper.displayError(error.message, actionParameters);
                    isUnknownError = false;
                }
                // Check for 'pageError' errors
                const pageErrors = error.pageErrors;
                if (typeof pageErrors !== 'undefined' && Array.isArray(pageErrors) && pageErrors.length > 0) {
                    pageErrors.forEach(function(pageError) {
                        if (typeof pageError.message !== 'undefined') {
                            helper.displayError(pageError.message, actionParameters);
                            isUnknownError = false;
                        }
                    });
                }
            });
        }
        // Make sure that we display at least one error message
        if (isUnknownError) {
            this.displayError('Unknown error', actionParameters);
        }
        // Display raw error stack in console
        console.error(JSON.stringify(errors));
    },
    
    displayError : function(errorMessage, actionParams) {
        //Close Modal from QuickActions
        $A.get("e.force:closeQuickAction").fire();
        // Display error in console
        console.error('Server Error: ', errorMessage);
        console.error('Action: ', actionParams.action, ' Params: ', actionParams.params);
        // Fire error toast if available
        const toastEvent = $A.get("e.force:showToast");
        if (typeof toastEvent !== 'undefined') {
            toastEvent.setParams({
                title : 'Server Error',
                message : errorMessage,
                type : 'error',
                mode: 'sticky'
            });
            toastEvent.fire();
        }
    }
})