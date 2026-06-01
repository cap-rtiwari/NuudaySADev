/*****************************************************************
*   Author  :Abhilash P G
*   Date    :10/Jul/2020
*   Purpose :Test class for CaseLIDAndBANAdditionCtrl
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Vishal Nayak              28/Jan/2021         Modified to support LID and BAN for API call. 
                                                lidValue & Banvalue changed from List yo String.
                                                Most of the business rules test scenario is done in the case trigger helper test class CaseTriggerHelper.
**********************************************************************************************************************/

@IsTest 
private class CaseLIDAndBANAdditionCtrlTest {
    
    /*
    * @description this method helps in setting up necessary data which we can use in other methods.
    */
    @TestSetup
    static void makeData(){
         //create dummy Account
        List<Account> dummyAcc = TestDataFactory.insertDummyAccounts();
        //create Entitlements
        List<Entitlement> entitlementList = TestDataFactory.createEntitlementRecords(dummyAcc,'complaint baseline sla process',Label.Case_Type_Complaint, 
                                                                                    Label.Case_Sub_Type_Standard_Complaint,'TDC Business Hours');
        insert entitlementList;
    }
    
    @IsTest
    static void testUpdateExistingLIDOrBANOfCase(){
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        String lidValue ='12345678';
        Case updatedLIDs  = CaseLIDAndBANAdditionCtrl.updateLIDOrBANForCase(caseList[0].Id,lidValue,null,'LID', true);
        System.assertEquals(updatedLIDs.All_LIDs__c,'12345678');
        String banValue = '123456789';
        Case updatedBANs  = CaseLIDAndBANAdditionCtrl.updateLIDOrBANForCase(caseList[0].Id,banValue,null,'BAN',true);
        System.assertEquals(updatedBANs.All_Account_Numbers__c,'123456789');
    }
}