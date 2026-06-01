({
    doInit : function(component, event, helper) {
        
        var urlStr = decodeURIComponent(window.location.search);
        var oppId;
        var accId;
        
        if (urlStr) {
            // stuff after # is not part of query string, so get rid of it
            urlStr = urlStr.split('#')[0];
            if(urlStr.startsWith('?')){
                urlStr = urlStr.substring(1, urlStr.length);
            }
            
            console.log('urlStr urlStr' + urlStr);
            // split our query string into its component parts
            var arr = urlStr.split('&');
            
            for (var i = 0; i < arr.length; i++) {
                // separate the keys and the values
                var a = arr[i].split('=');
                if(a[0]==='c__OpportunityId'){
                    oppId = a[1];
                }else{
                    accId = a[1];
                }
                
            }
            
            console.log('urlStr urlStr' + oppId);
        }
        
        var workspaceAPI = component.find("workspace");
        var url = window.location.pathname;
        workspaceAPI.isConsoleNavigation().then(function(response) {
            
            if(response == true) {
                
                workspaceAPI.getEnclosingTabId().then(function(TabId) {
                    workspaceAPI.openSubtab({
                        parentTabId: TabId,
                        url: '/lightning/r/Opportunity/' + oppId  +'/view', 
                        focus: true
                    });
                    workspaceAPI.closeTab({tabId: TabId});
                })
                .catch(function(error) {
                    console.log('its error' + error);
                });
            }else{
                
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": accId,
                    "slideDevName": "detail"
                });
                navEvt.fire();
                window.open('/lightning/r/Opportunity/' + oppId  +'/view');
            }
        });
        
    }
})