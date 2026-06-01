/*********************************************************************************************************************
* Author      : Abhilash P G
* Date        : 10-07-2020
* Description : Class to add and update the Case LIDs and Billing Account numbers from the Case record page on a custom component.

------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Vishal Nayak              28/Jan/2021         Modified to support LID and BAN for API call. 
                                                Moved the logic from Javascript & Controller to Case Trigger Helper
**********************************************************************************************************************/

public without sharing class CaseLIDAndBANAdditionCtrl {
    
    // Method to update the LIDs or Billing account numbers from the custom component.
    @AuraEnabled
    public static Case updateLIDOrBANForCase(String caseId,String lidorbanvalue, String existingLIDOrBAN, String LIDOrBAN, boolean isNew){
        List<Case> caseList = new List<Case>();
        Case caseObj = new Case(Id = caseId);
        if(LIDOrBAN == 'LID'){
            caseObj.Add_LIDs__c = isNew ? lidorbanvalue : ''; 
            caseObj.All_LIDs__c = isNew ? existingLIDOrBAN : lidorbanvalue;
        }else {
            caseObj.Add_Account_Numbers__c = lidorbanvalue; 
            caseObj.All_Account_Numbers__c = isNew ? existingLIDOrBAN : lidorbanvalue;
        }    
        caseList.add(caseObj);
        List<Case> updatedCaseList = CaseTriggerHelper.updateLIDOrBANForCaseList(caseList);  
        return updatedCaseList[0];
    }  
}