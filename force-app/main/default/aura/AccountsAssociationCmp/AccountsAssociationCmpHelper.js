({
    /* doInitHelper funcation to featch all records, and set attributes value on component load */
    doInitHelper : function(component,returnValue){ 
        var oRes = returnValue;
        if(oRes.length > 0){
            
            component.set('v.listOfAllAccounts', oRes);
            var pageSize = component.get("v.pageSize");
            var totalRecordsList = oRes;
            var totalLength = totalRecordsList.length ;
            component.set("v.totalRecordsCount", totalLength);
            component.set("v.startPage",0);
            component.set("v.endPage",pageSize-1);
            
            var PaginationLst = [];
            for(var i=0; i < pageSize; i++){
                if(component.get("v.listOfAllAccounts").length > i){
                    PaginationLst.push(oRes[i]);    
                } 
            }
            var count=0;
            for(var i = 0; i < oRes.length; i++){
                
            if(oRes[i].isChecked){
                count++;
                if(oRes[i].isAlreadyChecked){
                    component.set("v.primaryAccount",oRes[i].objAccount.Id);
                }
                    }
                }
            component.set('v.PaginationList', PaginationLst);
            component.set("v.selectedCount" , count);
            //use Math.ceil() to Round a number upward to its nearest integer
            component.set("v.totalPagesCount", Math.ceil(totalLength / pageSize)); 
            component.set("v.bNoRecordsFound" , false);
        }else{
            // if there is no records then display message
            
            component.set("v.bNoRecordsFound" , true);
        }

        if (component.get("v.accountPage") == true) { 

            console.log("Account page");
            component.set("v.Spinner", false); 
            
        }else{

            component.find("LEXBase").callServer(component, "c.getShowButtonVisibility", {recordId : component.get("v.recordId")},
            function(component,returnValue){
            console.log('//////inside showbuttonvisibility....'+returnValue);
            if(returnValue === true){
                component.set("v.showButtonVisibility",true);
            }else{
                component.set("v.showButtonVisibility",false);
            }
            component.set("v.Spinner", false); 
        
        }); }
    },

    showButtonVisibilityJS:function(component,returnValue){
        console.log('//////inside showbuttonvisibility....');
        if(returnValue === true){
            component.set("v.showButtonVisibility",true);
        }else{
            component.set("v.showButtonVisibility",false);
        }
        component.set("v.Spinner", false); 
    },


    // Show warning for overwriting Token
    showOverwriteMessage:function(component, event){

        //component.find("LEXBase").fireNotice("Warning!", $A.get("$Label.c.Account_association_completed"), $A.get("$Label.c.Account_association_completed_message"), "info", function(){});
        //component.find("LEXBase").fireNotice("Warning!", "Overwriting", "You are overwriting existing tokens", "OK", "Cancel", function(){alert("This function fires after the user closes the notice")});
        component.set("v.Spinner", false);
        
    },
    
    // navigate to next pagination record set   
    next : function(component,event,sObjectList,end,start,pageSize){
        var Paginationlist = [];
        var counter = 0;
        for(var i = end + 1; i < end + pageSize + 1; i++){
            if(sObjectList.length > i){ 
                if(component.find("selectAllId").get("v.value")){
                    Paginationlist.push(sObjectList[i]);
                }else{
                    Paginationlist.push(sObjectList[i]);  
                }
            }
            counter ++ ;
        }
        start = start + counter;
        end = end + counter;
        component.set("v.startPage",start);
        component.set("v.endPage",end);
        component.set('v.PaginationList', Paginationlist);
    },
   // navigate to previous pagination record set   
    previous : function(component,event,sObjectList,end,start,pageSize){
        var Paginationlist = [];
        var counter = 0;
        for(var i= start-pageSize; i < start ; i++){
            if(i > -1){
                if(component.find("selectAllId").get("v.value")){
                    Paginationlist.push(sObjectList[i]);
                }else{
                    Paginationlist.push(sObjectList[i]); 
                }
                counter ++;
            }else{
                start++;
            }
        }
        start = start - counter;
        end = end - counter;
        component.set("v.startPage",start);
        component.set("v.endPage",end);
        component.set('v.PaginationList', Paginationlist);
    },
    
    createAssociationRecords : function(component,returnValue){
        component.set("v.Spinner", false);
        console.log('component.get("v.sObjectName");;;;'+component.get("v.sObjectName"));

        if(component.get("v.sObjectName")=='ABSplan_Product__c'){
            
            if (returnValue){
                $A.get("e.force:closeQuickAction").fire();
                component.find("LEXBase").fireNotice("Success!!", $A.get("$Label.c.Account_association_completed"), $A.get("$Label.c.Account_association_completed_message"), "info", function(){});
            }else{
                component.find("LEXBase").fireNotice("Failure!!", $A.get("$Label.c.Account_association_not_completed"), $A.get("$Label.c.Account_association_not_completed_message"), "info", function(){alert($A.get("$Label.c.Contact_system_administrator_on_update_failure"))});
            }
       
        }else if(component.get("v.sObjectName")=='Opportunity'){
            if (returnValue){
                component.find("LEXBase").fireNotice("Success!!", $A.get("$Label.c.Account_association_completed"), $A.get("$Label.c.Accounts_Association_Completed_Opportunity"), "info", function(){ });
            }else{
                component.find("LEXBase").fireNotice("Failure!!", $A.get("$Label.c.Account_association_not_completed"), $A.get("$Label.c.Accounts_Association_Not_Completed_Opportunity_Message"), "error", function(){ });
            }

        }else if(component.get("v.sObjectName")=='Account'){
            
            if (returnValue){
                $A.get("e.force:closeQuickAction").fire();
                component.find("LEXBase").fireNotice("Success!!", $A.get("$Label.c.TokenUpdateSuccess_label"), $A.get("$Label.c.TokenUpdateSuccessMS"), "info", function(){ });
            }else{
                component.find("LEXBase").fireNotice("Failure!!", $A.get("$Label.c.TokenUpdateErrorMS_label"), $A.get("$Label.c.TokenUpdateErrorMS"), "error", function(){ });
            }

        }
    }
})