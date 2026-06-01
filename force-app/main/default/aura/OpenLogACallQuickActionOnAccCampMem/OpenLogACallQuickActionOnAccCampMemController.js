({
    selectLogACallAcmAction : function( cmp, event, helper) {
        var actionAPI = cmp.find("quickActionAPI");
        var args = { actionName :"Account_Campaign_Member__c.LogACallOnAcm" };
        actionAPI.selectAction(args).then(function(result) {
            // Action selected; show data and set field values
        }).catch(function(e) {
            if (e.errors) {
                console.log('Unable to focus (open) Log a Call quick action. See LC: OpenLogACallQuickActionOnAccCampMem.');
                // If the specified action isn't found on the page,
                // show an error message in the my component
            }
        });
    }
})