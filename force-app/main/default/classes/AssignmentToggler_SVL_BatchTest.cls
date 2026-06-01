/****************************************************************************************
* @author: Vishal Nayak
* @date: 5 March 2020
*
*@Jira Number: SFT-2855
*
*@test class: AssignmentToggler_SVL_BatchTest
*@purpose: Testing contents of AssignmentToggler_SVL_Batch
*
* Modification Log : 
* ---------------------------------------------------------------------------------------
* Developer                     Date                Description
* -----------------------       -------------       ----------------

****************************************************************************************/

@isTest (SeeAllData=false)
public class AssignmentToggler_SVL_BatchTest
{
    @testsetup
    public static void testData(){
            // Creation of entitlements records
            createEntitlementRecords('Billing baseline SLA process','Billing', 'Simple');
            // Creation of account records
            List<Account> accountList = TestDataFactory.createAccountRecords
                (1,Schema.SObjectType.Account.RecordTypeInfosByName.get('Medium Accounts').RecordTypeId ,'KA');
            insert accountList;
            // Creation of contact records
            List<Contact> contactList = TestDataFactory.createContactRecords
                (accountList,Schema.SObjectType.Contact.RecordTypeInfosByName.get('Default Contact Record Type').RecordTypeId,1);
            insert contactList;
            // Creation of case records
            List<Case> caseList = createCustomerCareServiceCaseRecords(accountList[0].id, contactList[0].id, 'Customer Care Service','Billing', 'Simple', 2);
            caseList[0].Subject = 'SVL Warning'; // used for sceanrio where SVL is 'Warning'
            caseList[1].Subject = 'SVL Violation'; // used for sceanrio where SVL is 'Violation'
            insert caseList;
    }

    /*
    * @description this method tests reassignment of case owner to the correct queue for SVL Status = 'Warning'. 
    * So that the owner is corretly assigned via assignment rules.
    */
    public static testmethod void reAssignOwnerForSVLWarningTest(){
        Case caseSvlWarning = [select id, accountid, contactId, SVL__c, owner.name, ownerId, Assignment_Toggler__c  from Case 
            where subject = 'SVL Warning' limit 1];
        caseSvlWarning.SVL__c = 'WARNING';
        update caseSvlWarning;     
        Test.startTest();
        AssignmentToggler_SVL_Batch batch = new AssignmentToggler_SVL_Batch();
        ID batchJobID = Database.ExecuteBatch(batch);
        Test.stopTest();
        // Check if the assignment toggler is reversed & also the case owner is set to the correct queue
        Case  caseSvlWarningLatest = [select id, SVL__c, owner.name, ownerId, Assignment_Toggler__c  from Case 
            where subject = 'SVL Warning' limit 1];
        System.assert(caseSvlWarningLatest.Assignment_Toggler__c  != caseSvlWarning.Assignment_Toggler__c);
    }

    /*
    * @description this method tests if the assignment toggler is reversed  for SVL Status = 'Violation'. 
    * So that the owner is corretly assigned via assignment rules.
    */

    public static testmethod void reAssignOwnerForSVLViolationTest(){
        Case caseSvlViolation = [select id, SVL__c, owner.name, ownerId, accountid, contactId, Assignment_Toggler__c  from Case 
            where subject = 'SVL Violation' limit 1];
        caseSvlViolation.SVL__c = 'VIOLATION';
        update caseSvlViolation;    
        Test.startTest();
        AssignmentToggler_SVL_Batch batch = new AssignmentToggler_SVL_Batch();
        ID batchJobID = Database.ExecuteBatch(batch);
        Test.stopTest();
        Case  caseSvlViolationLatest = [select id, SVL__c, owner.name, ownerId, Assignment_Toggler__c  from Case 
            where subject = 'SVL Violation' limit 1];
        System.assert(caseSvlViolationLatest.Assignment_Toggler__c  != caseSvlViolation.Assignment_Toggler__c);
    }

    /************ CREATE CASE RECORDS FOR CUSTOMER CARE SERVICE ***************/
    // Objective of the method: Creates desired number of case records for customer care service. 
    // @accountId   : Account Id for associattion with the case 
    // @contactId   : Contact Id for associattion with the case 
    // @recordTypeName   : Parameter for Record type name 
    // @caseType   : Parameter for Case type 
    // @caseSubType   : Parameter for Case subtype 
    // @numCase   : Parameter for Number of cases to be created
    // @return     :Returns list of cases which are ready for creation 

    public static List<Case> createCustomerCareServiceCaseRecords(Id accountId, Id contactId, String recordTypeName, 
        String caseType, String caseSubType, Integer numCase){
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.assignmentRuleHeader.useDefaultRule= true;
        Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(numCase, caseRecordTypeId);
        for(Case c : caseList){
            c.Type__c = caseType;
            c.Sub_Type__c = caseSubType;
            c.accountId = accountId;
            c.contactid = contactId;
            c.setOptions(dmo);
        }    
        return caseList;
    }

    /************ CREATE Entitlement Records ***************/
    /*
    *   Method      :createEntitlementRecords
    *   Purpose     :creates dummy accounts, entitlement record & links them in one method.  
    *   @entitlementProcessName : List of reopened cases to be processed
    *   @type   :  Paramater for case types
    *   @subType : Parameter for case sub type
    */
    public static void createEntitlementRecords(String entitlementProcessName, String type, String subType){
        List<Account> dummyAccList = TestDataFactory.insertDummyAccounts();
        List<Entitlement> entitlementList = TestDataFactory.createEntitlementRecords(dummyAccList, entitlementProcessName, type, subType, 'TDC Business Hours');
        insert entitlementList;
    }
}