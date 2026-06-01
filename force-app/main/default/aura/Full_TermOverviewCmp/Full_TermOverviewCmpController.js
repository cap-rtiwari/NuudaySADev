/* eslint-disable no-console */
({
    doInit : function(component, event, helper) {
        var myPageRef = component.get("v.pageReference");
        var NameId = myPageRef.state.c__NameId;
        component.set("v.NameId", NameId);
        
        
        var workspaceAPI = component.find("workspace");
        workspaceAPI.getFocusedTabInfo().then(function(response) {
            var focusedTabId = response.subtabs[0].tabId;
            workspaceAPI.setTabLabel({
                tabId: focusedTabId,
                label: 'Term Overview'
            });
            workspaceAPI.setTabIcon({
                tabId: focusedTabId,
                icon: 'standard:timesheet',
                iconAlt: 'Focused Tab'
            });
        })


    },
    onPageReferenceChanged: function(cmp, event, helper) {
        var myPageRef = cmp.get("v.pageReference");
        var recordId = myPageRef.state.c__recordId;
        cmp.set("v.NameId", recordId);
        $A.get('e.force:refreshView').fire();
    }
    
})