({
    fetchListOfRecordTypes: function(component, event, helper) {
        // Exchange with callServer in LEXBase   
        var param = {"objectName" : "Integrator_Order_Form__c"};
        helper.fetchListOfRecordTypes(component, param);
    },
    
    createRecord: function(component, event, helper, sObjectRecord) {
        var selectedRecordTypeName = component.find("recordTypePickList").get("v.value");
        if (selectedRecordTypeName != ""){
            var selectedRecordTypeMap = component.get("v.mapOfRecordType");
            var selectedRecordTypeId;
            for (var key in selectedRecordTypeMap){
                if (selectedRecordTypeName == selectedRecordTypeMap[key]){
                    selectedRecordTypeId = key;
                    break;
                }
            }
            
            helper.closeModal();
            helper.showCreateRecordModal(component, selectedRecordTypeId, "Integrator_Order_Form__c");
        } else {
            var errorMessage = $A.get("$Label.c.Err_MissingRecordType");
            component.find("lexbase").fireToast("Error", errorMessage, "error", "pester");
        }
    },
    
    closeModal : function(component, event, helper){
        helper.closeModal();
    }
})