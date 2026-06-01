({	
    //Run query defined in Lightning Record Page configuration by calling NotificationBanner APEX class
    QueryRecords : function(component, param) {      
        component.find("LEXBase").callServer(component, "c.getNumOfRecords", param, this.QueryRecordsSuccess);
    },
    
    subsidyQuery : function(component) {
        var param = {"recordId" : component.get("v.recordId")};
        component.find("LEXBase").callServer(component, "c.getSubsidyRecordDetails",param, this.subsidyCreationMessage);
    },
    
    subsidyCreationMessage : function(component, returnValue) {
        if(returnValue != null){
            var message = returnValue.Name + ' is created';
            
            if(returnValue.Non_Standard_Subsidy_Amount_Entered__c && (returnValue.Status__c == 'New'||returnValue.Status__c == 'Pending Approval')){
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    mode: 'sticky',
                    type:'success',
                    message: message,
                    messageTemplate: $A.get("$Label.c.NotifySubsidyCreationOnContract"),
                    messageTemplateData: [{
                        url: '/' + returnValue.Id,
                        label: returnValue.Name,
                    }]
                });
                toastEvent.fire();
            }
        }
        
    },
    
    //Use results to determine whether toast should be fired.
    QueryRecordsSuccess : function(component, returnValue) {
        var operator = component.get("v.Operator");
        var title = component.get("v.title");
        var message = component.get("v.message");
        var type = component.get("v.type");
        var mode = component.get("v.mode");
        if(mode == 'dismissble') mode = 'dismissable';
        var Count =  component.get("v.Count");
        //Depending on Count value and operator fire toast message 
        if (returnValue == Count && operator == "Equal" ) {
            component.find("LEXBase").fireToast(title, message, type, mode); // firing toast when returnValue is equal to Count and operator is Equal     
        } else if (returnValue > Count && operator == "Greater Than") {
            component.find("LEXBase").fireToast(title, message, type, mode); // firing toast when returnValue is Greater than Count and operator is Greater Than   
        } 
            else if (returnValue < Count && operator == "Less Than") { 
                component.find("LEXBase").fireToast(title, message, type, mode); // firing toast when returnValue is less than Count and operator is Less than
            } 
        
    },
    // This LocalQuery will be called  when we dont need to call server side controller for constructing a query
    // Uses toast event instead of LexBase since lexbase cannot handle duration
    LocalQuery : function(component) {
        var operator = component.get("v.Operator");
        var title = component.get("v.title");
        var message = component.get("v.message");
        var RecordId = component.get("v.recordId");
        var name = component.get("v.simpleRecord.Name");
        if(title != undefined && title.includes('(NAME)'))
            title = title.replace('(NAME)', name);
        if(message.includes('(NAME)'))
            message = message.replace('(NAME)', name);

        var type = component.get("v.type");
        var mode = component.get("v.mode");
        var duration = component.get("v.duration");
        if(mode == 'dismissble') mode = 'dismissable';
        if(duration == null || duration == '' || duration < 5000) duration = 5000;
        // Commented out lexbase since not used
        //component.find("LEXBase").fireToast(title, message, type, mode, duration);    // firing toast when we need to display a toast message as part of LocalQuery
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : title,
            message: message,
            duration: duration,
            key: 'info_alt',
            type: type,
            mode: mode
        });
        toastEvent.fire();
    },
    runBannerInit : function(component, event, helper) {
        var FROM = component.get("v.FROM");
        var WHERE = component.get("v.WHERE");
        var LookupFieldName = component.get("v.LookupFieldName");
        var RecordId = component.get("v.recordId");
        var param = {"sObj" : FROM, "condition" : WHERE, "lookupFieldName" : LookupFieldName, "recordId" : RecordId};
        if(RecordId.substring(0, 3) == '800'){
            this.subsidyQuery(component);
        } else if (FROM === null || FROM === ''  || FROM===undefined ){
            this.LocalQuery(component);
        } else {
            this.QueryRecords(component,param);
        }
    }
})