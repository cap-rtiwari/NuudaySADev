({
    getSectionDataHelper : function(component, returnValue) {
        console.log('in getSectionDataHelper....'+ returnValue);
        if( returnValue === undefined || returnValue.length == 0){
            component.find("LEXBase").fireToast("Error", $A.get("$Label.c.Insufficint_rights"), "error", "sticky");
        }else{

            // Add Token is not empty to section: Information
            console.log('result ---->' + JSON.stringify(returnValue)); 

            component.set("v.sections",returnValue);
            component.set("v.isRecordAvailable","true");
        }
    }
})