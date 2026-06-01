/**
 * @File Name          : full_ProductOverviewMainCmpController.js
 * @Description        : 
 * @Author             : Srinath Vallab
 * @Group              : 
 * @Last Modified By   : Srinath Vallab
 * @Last Modified On   : 12/13/2019, 1:19:06 PM
 * @Modification Log   : 
 * Ver       Date            Author      		    Modification
 * 1.0    12/13/2019   Srinath Vallab     Initial Version
 * 2.0    23/03/2020   Abhilash P G
**/
({
    
    doInit : function(component, event, helper) {
        var workspaceAPI = component.find("workspace");
        workspaceAPI.getFocusedTabInfo().then(function(response) {
           var focusedTabId = response.subtabs[0].tabId;
				workspaceAPI.setTabLabel({
					tabId: focusedTabId,
					label: 'Product Overview',
                });
                workspaceAPI.setTabIcon({
                    tabId: focusedTabId,
                    icon: 'standard:timesheet',
                    iconAlt: 'Focused Tab'
                });
        })
     

        var myPageRef = component.get("v.pageReference");
        var absplanId = myPageRef.state.c__absPlanId;
        var accId = myPageRef.state.c__accountId;
        var token = myPageRef.state.c__TokenId;
        
        component.set("v.absPlanId", absplanId);
        component.set("v.accountId", accId);
        component.set("v.tokenId", token);
        
        component.find("absRecordLoader").reloadRecord(true);
        component.find("LEXBase").callServer(component, "c.getSectionData", {"absPlanId" :component.get('v.absPlanId') }, helper.getSectionDataHelper);
        
    },

    reInit: function(cmp, event, helper) {
        var myPageRef = cmp.get("v.pageReference");
        var absplanId = myPageRef.state.c__absPlanId;
        var accId = myPageRef.state.c__accountId;
        var token = myPageRef.state.c__TokenId;
        
        cmp.set("v.absPlanId", absplanId);
        cmp.set("v.accountId", accId);
        cmp.set("v.tokenId", token);
        $A.get('e.force:refreshView').fire();
    }
})