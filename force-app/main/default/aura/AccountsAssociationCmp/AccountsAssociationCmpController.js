({
    doInit: function(component, event, helper) {
     //  helper.doInitHelper(component, event);
     
     if(component.get("v.sObjectName")=='Account'){

        component.set("v.accountPage", true);

     }
    
    console.log('in console.log record id::::'+component.get("v.recordId"));
   
        var validate = component.get("c.validateUserAccess");
    	validate.setCallback(this, function(res) {
        component.set("v.IsValidUser", res.getReturnValue());
            if(res.getReturnValue() === true){
                 component.set("v.Spinner", true); 
                 component.find("LEXBase").callServer(component, "c.fetchAccountWrapper", {recordId : component.get("v.recordId")}, helper.doInitHelper);  
            }else{
                component.set("v.Spinner", false);
            }
          
    });

   $A.enqueueAction(validate);

    },

    /* javaScript function for pagination */
    navigation: function(component, event, helper) {
        var sObjectList = component.get("v.listOfAllAccounts");
        var end = component.get("v.endPage");
        var start = component.get("v.startPage");
        var pageSize = component.get("v.pageSize");
        var whichBtn = event.getSource().get("v.name");
        // check if whichBtn value is 'next' then call 'next' helper method
        if (whichBtn == 'next') {
            component.set("v.currentPage", component.get("v.currentPage") + 1);
            helper.next(component, event, sObjectList, end, start, pageSize);
        }
        // check if whichBtn value is 'previous' then call 'previous' helper method
        else if (whichBtn == 'previous') {
            component.set("v.currentPage", component.get("v.currentPage") - 1);
            helper.previous(component, event, sObjectList, end, start, pageSize);
        }
    },
 
    selectAllCheckbox: function(component, event, helper) {
        var selectedHeaderCheck = event.getSource().get("v.value");
        var updatedAllRecords = [];
        var updatedPaginationList = [];
        var listOfAllAccounts = component.get("v.listOfAllAccounts");
        var PaginationList = component.get("v.PaginationList");
        // play a for loop on all records list 
        for (var i = 0; i < listOfAllAccounts.length; i++) {
            // check if header checkbox is 'true' then update all checkbox with true and update selected records count
            // else update all records with false and set selectedCount with 0  
            if (selectedHeaderCheck == true) {
                listOfAllAccounts[i].isChecked = true;
                component.set("v.selectedCount", listOfAllAccounts.length);

                // Add logic only for Account page: Save button enable
                if (component.get("v.accountPage")==true) {
                    component.set("v.showButtonVisibility",true);
                }
                
            } else {
                listOfAllAccounts[i].isChecked = false;
                component.set("v.selectedCount", 0);

                // Add logic only for Account page: Save button disable
                if (component.get("v.sObjectName")=='Account') {
                    component.set("v.showButtonVisibility", false);
                }
             
                if(component.get("v.primaryAccount") == listOfAllAccounts[i].objAccount.Id){
                    listOfAllAccounts[i].isChecked = true;
                    listOfAllAccounts[i].isChecked = true;
                    component.set("v.selectedCount", 1);
                }
            }
            updatedAllRecords.push(listOfAllAccounts[i]);
        }

        // update the checkbox for 'PaginationList' based on header checbox 
        for (var i = 0; i < PaginationList.length; i++) {
            if (selectedHeaderCheck == true) {
                PaginationList[i].isChecked = true;
            } else {
                PaginationList[i].isChecked = false;
            }
            updatedPaginationList.push(PaginationList[i]);
        }
        component.set("v.listOfAllAccounts", updatedAllRecords);
        component.set("v.PaginationList", updatedPaginationList);

        
        
    },
 
    checkboxSelect: function(component, event, helper) {
        // on each checkbox selection update the selected record count 
        var selectedRec = event.getSource().get("v.value");
        var getSelectedNumber = component.get("v.selectedCount");
        
        if (selectedRec == true) {

            getSelectedNumber++;
            // if a account is selected
            if (component.get("v.sObjectName")=='Account') {
            
                component.set("v.showButtonVisibility",true);
            }

        } else {

            getSelectedNumber--;
            console.log("Number of selections:" + component.get("v.selectedCount"))
            component.find("selectAllId").set("v.value", false);

            // If no account is selected
            if (component.get("v.sObjectName")=='Account') {

                // Primary account is allways added                
                if (component.get("v.selectedCount")==1){

                    component.set("v.showButtonVisibility",false);

                }
 
        } 
    } 

        component.set("v.selectedCount", getSelectedNumber);

        // if all checkboxes are checked then set header checkbox with true   
        if (getSelectedNumber == component.get("v.totalRecordsCount")) {

            component.find("selectAllId").set("v.value", true);
        }
    },


    // Submit token change
    // SFT-2504: Create Order Entitlement Token by SPOC User
    submitDetails: function(component, event, helper){

        component.set("v.SetModel", false);
        component.set("v.Spinner", true); 
        var allRecords = component.get("v.listOfAllAccounts");
        var selectedRecords = [];
        for (var i = 0; i < allRecords.length; i++) {
            if (allRecords[i].isChecked && !allRecords[i].isAlreadyChecked) {
                console.log('Selected Accounts: ' + allRecords[i]);
                selectedRecords.push(allRecords[i]);
            }
        }

        var myToken = component.find("TokenInput").get("v.value");
        component.find("LEXBase").callServer(component, "c.UpsertTokenOnAccounts", {"records" : JSON.stringify(selectedRecords),newToken : myToken}, helper.createAssociationRecords);              

    },

    // SFT-2504: Create Order Entitlement Token by SPOC User
    closeModel: function(component, event, helper){

        component.set("v.SetModel", false);

    },

 
    //Create the junction object records for accounts and ABSPlan
    getSelectedRecords: function(component, event, helper) { 

        component.set("v.Spinner", true); 
        var allRecords = component.get("v.listOfAllAccounts");
        var selectedRecords = [];
        for (var i = 0; i < allRecords.length; i++) {
            if (allRecords[i].isChecked && !allRecords[i].isAlreadyChecked) {
                selectedRecords.push(allRecords[i]);
            }
        }

        // SFT-2504: Create Order Entitlement Token by SPOC User
        if(component.get("v.sObjectName")=='Account'){  
            var myToken = component.find("TokenInput").get("v.value");

        }

        // Selected records is not empty
        if(!allRecords == '' ){
            console.log('* Empty'+JSON.stringify(selectedRecords));

            if(component.get("v.sObjectName")=='Account'){ 

                // Check if the new Token overwrite old ones
                for (var i = 0; i < allRecords.length; i++) {
                    if (!allRecords[i].token=='' && allRecords[i].isChecked ) {

                        component.set("v.TokenInAccountHierarchy", true);
                        
                    }
                }

                if (component.get("v.TokenInAccountHierarchy")==true) {

                    component.set("v.SetModel", true);
                    component.set("v.Spinner", false); 

                }else {

                    component.find("LEXBase").callServer(component, "c.UpsertTokenOnAccounts", {"records" : JSON.stringify(selectedRecords),newToken : myToken}, helper.createAssociationRecords);  
                }

            }else{
                
                component.find("LEXBase").callServer(component, "c.CreateRelatedAccounts", {"records" : JSON.stringify(selectedRecords),recordId : component.get("v.recordId")}, helper.createAssociationRecords);}
        
        }else{


            if(component.get("v.sObjectName")=='Account'){ 

                // Check if the new Token overwrites old ones
                for (var i = 0; i < allRecords.length; i++) {
                    if (!allRecords[i].token=='') {
                    
                        component.set("v.TokenInAccountHierarchy", true);
                    
                    }
                }

                if (component.get("v.TokenInAccountHierarchy")==true) {

                    component.set("v.SetModel", true);
                    component.set("v.Spinner", false); 

                }else{

                    component.find("LEXBase").callServer(component, "c.UpsertTokenOnAccounts", {"records" : JSON.stringify(selectedRecords),newToken : myToken}, helper.createAssociationRecords);  
    
                    }

              }else{
                  
                    component.find("LEXBase").callServer(component, "c.CreateRelatedAccounts", {"records" : '' ,recordId : component.get("v.recordId")}, helper.createAssociationRecords);}  
        
                }
        
    },
    // this function automatic call by aura:waiting event  
    showSpinner: function(component, event, helper) {
        // make Spinner attribute true for display loading spinner 
         component.set("v.Spinner", true); 
    },
     
  // this function automatic call by aura:doneWaiting event 
     hideSpinner : function(component,event,helper){
      // make Spinner attribute to false for hide loading spinner    
        component.set("v.Spinner", false);
     }
    
})