({
	callServerSuccess : function(component, returnValue) {
		var mapOfRecordTypes = returnValue;
        component.set("v.mapOfRecordType", returnValue);
        var recordTypeList = [];
        for(var key in mapOfRecordTypes){
            recordTypeList.push(mapOfRecordTypes[key]);
        }
        if(recordTypeList.length == 0){//Object does not have any record types
            helper.closeModal();
            helper.showCreateRecordModal(component, "", "Case");
        } else{
            component.set("v.lstOfRecordType", recordTypeList);
        }
	},
    
    callServerPromiseSuccess : function(component, returnValue) {
		var mapOfRecordTypes = returnValue;
        component.set("v.mapOfRecordType", returnValue);
        var recordTypeList = [];
        for(var key in mapOfRecordTypes){
            recordTypeList.push(mapOfRecordTypes[key]);
        }
        if(recordTypeList.length == 0){//Object does not have any record types
            helper.closeModal();
            helper.showCreateRecordModal(component, "", "Case");
        } else{
            component.set("v.lstOfRecordType", recordTypeList);
        }
	}  
})