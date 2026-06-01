({
	init : function(cmp, event, helper) {
        console.log('accountRecordId:::::'+cmp.get("v.accountRecordId"));
        console.log('recordId:::'+cmp.get("v.recordId"));
        if(cmp.get("v.accountRecordId") == undefined ){
            console.log('---accountRecordId is null-');
            cmp.set("v.accountRecordId",cmp.get("v.recordId"));
        }
        //var account = cmp.get("v.simpleAccount");
        //console.log('account:::'+account);
        //cmp.set("cvr",);
        //console.log('accountRecordId:::::'+cmp.get("v.accountRecordId"));
        //
        //
        //console.log('cvr:::'+account[temp]);
        
        //cmp.set(cmp.get);
        /*
        console.log('account;;record:::'+cmp.get('v.account'));
        
        */
        //Loads datatable columns and populates table with data    
        helper.LoadColumns(cmp);
        helper.fetchRecords(cmp);    
	},
    // Client-side controller called by the onsort event handler
    updateColumnSorting: function (cmp, event, helper) {
        var fieldName = event.getParam('fieldName');
        var sortDirection = event.getParam('sortDirection');
        // assign the latest attribute with the sorted column fieldName and sorted direction
        cmp.set("v.sortedBy", fieldName);
        cmp.set("v.sortedDirection", sortDirection);
        helper.sortData(cmp, fieldName, sortDirection);
    }
    
})