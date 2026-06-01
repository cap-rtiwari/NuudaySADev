({
    doInit : function(component, event, helper) {
        /*
        var FROM = component.get("v.FROM");
        var WHERE = component.get("v.WHERE");
        var LookupFieldName = component.get("v.LookupFieldName");
        var RecordId = component.get("v.recordId");
        var param = {"sObj" : FROM, "condition" : WHERE, "lookupFieldName" : LookupFieldName, "recordId" : RecordId};
        if(RecordId.substring(0, 3) == '800'){
            helper.subsidyQuery(component);
        } else if (FROM === null || FROM === ''  || FROM===undefined ){
            helper.LocalQuery(component);
        }
        else{
            helper.QueryRecords(component,param); 
        }*/
        console.log('!!! init moved to helper !!!');
    },
    handleRecordUpdated: function(component, event, helper) {
        var eventParams = event.getParams();
        if(eventParams.changeType === "LOADED") {
           // record is loaded (render other component which needs record data value)
            helper.runBannerInit(component, event, helper);
        } else if(eventParams.changeType === "ERROR") {
            // there’s an error while loading, saving, or deleting the record
            // Say Name doesn't exist on the record
            helper.runBannerInit(component, event, helper);
        }
    }
    
})