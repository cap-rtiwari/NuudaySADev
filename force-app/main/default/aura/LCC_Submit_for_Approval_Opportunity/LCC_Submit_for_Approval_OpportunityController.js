({   
    //To be invoked upon initialization
    doInit: function(component, event, helper) {  
        //Close the dialog box that appears as standard from the quick action. It will still show briefly to the user, there is no way to disable it completely
        $A.get("e.force:closeQuickAction").fire();
        //Credit note info
        var reasonsForCreditNote = component.get("v.simpleRecord.Reasons_for_credit_note__c");
        var amount = component.get("v.simpleRecord.Amount");
        var recordTypeId = component.get("v.simpleRecord.RecordTypeId");
        //Toast info
        var title = "";
        var message = "";
        var type = "";
        var mode = "";
        //Validate credit note info and generate toast info
        if(recordTypeId === "01224000000LBquAAG") 
        {
            //Successfully submit for approval
            if( reasonsForCreditNote !== null && amount!== null && amount!== 0) 
            {
                title = $A.get("$Label.c.Opportunity_submit_for_approval_Success");
                message = $A.get("$Label.c.Opportunity_submit_for_approval_Success_message");
                type = "success";
                mode = "dismissable";
                helper.submitForApproval(component);
                component.find("LEXBase").fireToast(title, message, type, mode);
            } 
            //If both the amount and the reasons for credit note are missing
            else if ((amount===null || amount === 0) && reasonsForCreditNote === null) 
            { 
                title = $A.get("$Label.c.Opportunity_submit_for_approval_Error_both_title");
                message = $A.get("$Label.c.Opportunity_submit_for_approval_Error_both_message");
                type = "error";
                mode = "sticky";
                component.find("LEXBase").fireToast(title, message, type, mode);
            } 
            //If only the amount is missing
                else if (amount===null || amount === 0) 
                { 
                    title = $A.get("$Label.c.Opportunity_submit_for_approval_Error_amount_title");
                    message = $A.get("$Label.c.Opportunity_submit_for_approval_Error_amount_message");
                    type = "error";
                    mode = "sticky";
                    component.find("LEXBase").fireToast(title, message, type, mode);
                } 
            //If only the credit note reason is missing
                    else if (reasonsForCreditNote === null) 
                    { 
                        title = $A.get("$Label.c.Opportunity_submit_for_approval_Error_reasons_title");
                        message = $A.get("$Label.c.Opportunity_submit_for_approval_Error_reasons_message");
                        type = "error";
                        mode = "sticky";
                        component.find("LEXBase").fireToast(title, message, type, mode);
                    } 
        } 
        else if(recordTypeId === "01224000000LBqvAAG") 
        { 
            //If the amount is set, submit for approval
            if(amount !== null && amount !== 0) 
            { 
                title = $A.get("$Label.c.Opportunity_submit_for_approval_Success");
                message = $A.get("$Label.c.Opportunity_submit_for_approval_Success_message");
                type = "success";
                helper.submitForApproval(component);
                component.find("LEXBase").fireToast(title, message, type, mode);
            } 
            //If the amount is missing or zero
            else if (amount === null || amount === 0) 
            { 
                title = $A.get("$Label.c.Opportunity_submit_for_approval_Error_amount_title");
                message = $A.get("$Label.c.Opportunity_submit_for_approval_Error_amount_message");
                type = "error";
                mode = "sticky";
                component.find("LEXBase").fireToast(title, message, type, mode);
            } 
        }
    }
})