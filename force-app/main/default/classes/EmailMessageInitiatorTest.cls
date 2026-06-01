/*********************************************************************************
* @author: Vishal Nayak
* @date: 10 Oct 2019
**
*@test class: EmailMessageInitiatorTest
*@purpose: Testing contents for Processbuilder 'EmailMessage_Initiator'
* We have methods for each of the process node just below the setup data method.  
*'Criteria Name' is specified in method level comment for process builder node identification. 
* We have added few helper methods to avoid duplicate code in the test class
* 
* Modification Log : 
* ---------------------------------------------------------------------------------------
* Developer                     Date                Description
* -----------------------       -------------       ----------------
* Lars Østergaard               23/Oct-2019         SFT-2252: Updated for E-billing test
* Lars Østergaard               12/Dec-2019         SFT-1271: Updated for escalation@tdc.dk, added auto-response node test, reduced overall DML done
****************************************************************************************/
@isTest
private class EmailMessageInitiatorTest {
    
    @TestSetup
    public static void setupData(){
        List<Account> accountList = TestDataFactory.insertDummyAccounts();

        List<Entitlement> entitlementList = new List<Entitlement>();
        entitlementList.addall(TestDataFactory.createEntitlementRecords(accountList, 'complaint baseline sla process','Inquiry', 'Selfservice', 'TDC Business Hours'));
        entitlementList.addall(TestDataFactory.createEntitlementRecords(accountList, 'complaint baseline sla process','Inquiry', 'Standard Inquiry', 'TDC Business Hours'));
        entitlementList.addall(TestDataFactory.createEntitlementRecords(accountList, 'complaint baseline sla process','Inquiry', 'HAP/MBB', 'TDC Business Hours'));
        entitlementList.addall(TestDataFactory.createEntitlementRecords(accountList, 'complaint baseline sla process','Error', 'Standard Error', 'TDC Business Hours'));
        entitlementList.addall(TestDataFactory.createEntitlementRecords(accountList, 'complaint baseline sla process','E-billing', 'OIO/EDI+Test', 'TDC Business Hours'));
        entitlementList.addall(TestDataFactory.createEntitlementRecords(accountList, 'complaint baseline sla process','Billing', 'Simple', 'TDC Business Hours'));
        entitlementList.addall(TestDataFactory.createEntitlementRecords(accountList, 'complaint baseline sla process','Complaint', 'Standard Complaint', 'TDC Business Hours'));
        insert entitlementList;

        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].Type__c = null;
        caseList[0].Sub_Type__c = null;
        caseList[0].Subject = 'Test Case';
        insert caseList;
    }   

   // Process Builder Node :  Criteria Name : If complaint Set Case Type ?
    @isTest static void complaintCaseforSubTypeStandardComplaint(){
        assertTypeAndSubType('klagebehandling@tdc.dk','Complaint', 'Standard Complaint');
    }     

    // Process Builder Node :  Criteria Name : Is E-Billing case created? ?
    @isTest static void billingCaseforSubTypeEbillingTest(){
        assertTypeAndSubType('e-billing@tdc.dk','E-billing', 'OIO/EDI+Test');
    }    
   
    // Process Builder Node :  Criteria Name : Is Simple Billing Case created ?
    @isTest static void billingCaseforSubTypeSimpleTest(){
        assertTypeAndSubType('regningsserviceerhverv@tdc.dk','Billing', 'Simple');
    }    

    // Process Builder Node : Criteria Name :  Is Error case created ?
    @isTest static void errorCaseforSubTypeStandardError(){
        assertTypeAndSubType('helpdesk@tdc.dk','Error', 'Standard Error');
        assertTypeAndSubType('fasin-adm@tdc.dk','Error', 'Standard Error');   
        assertTypeAndSubType('escalation@tdc.dk','Error', 'Standard Error');
        //additional assert for escalation
        //Case escalatedCase = [SELECT Priority FROM Case WHERE Subject = 'Test Case' LIMIT 1];
        //System.assertEquals('Top Level', escalatedCase.Priority);
    }      
    
    // Process Builder Node : Criteria Name :  Is General Inquiry case created for Subtype HAP/MBB
    @isTest static void inquiryCaseforSubTypeHAPMBBTest(){
        assertTypeAndSubType('mbb-kundeservice@tdc.dk','Inquiry', 'HAP/MBB');
        assertTypeAndSubType('tdchome@tdc.dk','Inquiry', 'HAP/MBB');
    }

    // Process Builder Node :  Criteria Name : Is General Inquiry case created for Self Service
    @isTest static void inquiryCaseforSubTypeSelfServiceTest(){
        assertTypeAndSubType('selvbetjeningerhverv@tdc.dk', 'Inquiry', 'Selfservice');
    }

    // Process Builder Node : Criteria Name : Is General Inquiry case created for Subtype Standard Inquiry
    @isTest static void inquiryCaseforSubTypeStandardTest(){
        assertTypeAndSubType('enterprise@tdc.dk', 'Inquiry', 'Standard Inquiry');
        assertTypeAndSubType('erhverv@tdc.dk', 'Inquiry', 'Standard Inquiry');
        assertTypeAndSubType('public@tdc.dk', 'Inquiry', 'Standard Inquiry');
        assertTypeAndSubType('stat-beredskab@tdc.dk', 'Inquiry', 'Standard Inquiry');
    }

    // Process Builder Node : Criteria Name : Is General Inquiry case created for Subtype Standard Inquiry | Action : Update secret case if no account and stat-beredskab
    @isTest static void testStatBeredskabSecretCase(){
        //updating case to match starting criteria
        Case SecretCaseNoAccount = [SELECT Id, AccountId, Origin FROM Case LIMIT 1];
        SecretCaseNoAccount.AccountId = null;
        SecretCaseNoAccount.Origin='Email - stat-beredskab@tdc.dk';
        update SecretCaseNoAccount;
        
        Case insertedCase = [SELECT Id, Secret_Case__c FROM Case limit 1];
        System.assertEquals(false, insertedCase.Secret_Case__c); //before EmailMessage_Initiator is executed
        
        List<EmailMessage> emailMessages = TestDataFactory.createEmailMessageRecordsForCase(1, 'stat-beredskab@tdc.dk', insertedCase.id);
        insert emailMessages;

        Case updatedCase = [SELECT Type__c, Sub_Type__c, Secret_case__c, AccountId FROM Case limit 1];     

        System.assertEquals(true, updatedCase.Secret_Case__c); //after EmailMessage_Initiator is executed:      
    }
    
    // Process Builder Node :  Criteria Name : Is Order Support Columbine case created?
    @isTest static void orderSupportCaseforSubTypeColumbineTest(){
        assertTypeAndSubType('ipscale@tdc.dk', 'Order Support', 'Columbine');
    }

    // helper method to avoid duplicated code for similar asserts
    public static void assertTypeAndSubType(String toAddress, String CaseType, String caseSubType){
        Case originalCase = [SELECT Id FROM Case WHERE Subject = 'Test Case' limit 1];
        originalCase.Origin = 'Email - ' + toAddress;
        update originalCase;
        List<EmailMessage> emailMessages = TestDataFactory.createEmailMessageRecordsForCase(1, toAddress, originalCase.Id);
        insert emailMessages;
        
        Case updatedCase = [SELECT Id, Type__c, Sub_Type__c, Priority FROM Case WHERE Subject = 'Test Case' limit 1];

        System.assertEquals(caseType, String.valueOf(updatedCase.Type__c));
        System.assertEquals(caseSubType, String.valueOf(updatedCase.Sub_Type__c));

        //reset type and sub-type for the next round of testing
        updatedCase.Type__c = null;
        updatedCase.Sub_Type__c = null;
    }
}