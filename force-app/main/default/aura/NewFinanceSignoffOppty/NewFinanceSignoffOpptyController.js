({
    // This function parses parameters to the helper function that
    // calls LEXbase to get all vailable recordTypes for Finance Sign-off object
    getRecordTypes: function(component, event, helper) {
        var param = {"objectName" : "Finance_Sign_off__c"};
        helper.getRecordTypes(component, param);
    },
    // This function parses parameters to the helper function that
    // raises the createRecord Event  
    createRecord: function(component, event, helper, sObjectRecord) {
        var selectedRecordTypeName = component.find("recordTypePickList").get("v.value");
        if(selectedRecordTypeName !== ""){
            var selectedRecordTypeMap = component.get("v.mapofrecordtype");
            var selectedRecordTypeId;
            for(var key in selectedRecordTypeMap){
                if(selectedRecordTypeName === selectedRecordTypeMap[key]){
                    selectedRecordTypeId = key;
                    break;
                }
            }
            helper.closeModal();
			helper.showCreateRecordModal(component, selectedRecordTypeId, "Finance_Sign_off__c");
        }
                else{
                     component.find("lexbase").fireToast(component, "Error", "You did not select any record type", "Error", "pester");
        }
    },
    // This function calls the helper function that closes the modal created
    // by a the Lightning Quick Action
    closeModal : function(component, event, helper){
        helper.closeModal();
    }
})