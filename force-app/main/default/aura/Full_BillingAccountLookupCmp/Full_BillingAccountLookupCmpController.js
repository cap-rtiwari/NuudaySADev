({
    doInit : function(component, event) {
        var workspaceAPI = component.find("workspace");
        
        workspaceAPI.getFocusedTabInfo().then(function(response) {  
            var focusedTabId = response.tabId; 
            if(response!='' && response.subtabs!=null) {
                focusedTabId = response.subtabs[0].tabId; 
            }           
            workspaceAPI.setTabLabel({
                tabId: focusedTabId,
                label: $A.get("$Label.c.SearchBillingAccount")
            });
            workspaceAPI.setTabIcon({
                tabId: focusedTabId,
                icon: 'custom:custom24',
                iconAlt: 'Focused Tab'
            });
        })

	}
})