({    
    init: function(component, event, helper){
        helper.fetchListOfRecordTypes(component, event, helper);
        helper.formObjectRecordFieldsAsJSON(component, event, helper);
    },
    
    openCaseRecordForm: function(component, event, helper, sObjectRecord) {        
        var selectedRecordTypeName = component.find("recordTypePickList").get("v.value");
        var firstSelectedRecordTypeName = component.get("v.FirstlstOfRecordType");
        
        // If the record type is selected (not blank) we get the record type ID
        if (selectedRecordTypeName != ""){  
            var selectedRecordTypeMap = component.get("v.mapOfRecordType");
            var selectedRecordTypeId;
            // Set selectedRecordTypeId from recordTypeName
            for (var key in selectedRecordTypeMap){
                if (selectedRecordTypeName == selectedRecordTypeMap[key]){
                    selectedRecordTypeId = key;//match found, set value in selectedRecordTypeId variable
                    component.set("v.selectedRecordTypeName", selectedRecordTypeName);
                    break;
                }
            }
            
            // Calling CreateRecord modal here without providing recordTypeId
            helper.showCreateRecordFormWithDefaultValues(component, selectedRecordTypeId, "case");
        } else {
            var selectedRecordTypeMap = component.get("v.mapOfRecordType");
            var selectedRecordTypeId;
            for(var key in selectedRecordTypeMap){
                if(firstSelectedRecordTypeName == selectedRecordTypeMap[key]){
                    selectedRecordTypeId = key;//match found, set value in selectedRecordTypeId variable
                    component.set("v.selectedRecordTypeName", selectedRecordTypeName);
                    break;
                }
            }
            
            helper.showCreateRecordFormWithDefaultValues(component,selectedRecordTypeId, "case");
        }
    }
    
})