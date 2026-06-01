/* Author: Manas Kumar Behera
 * Date: 23-09-2019
 * Description: 
 * Change log:
 * Name:					Date:				Change:
 * Lars Østergaard			17/Sep/2020			SFT-4066: Updated to match changes in ChildCaseActionController and JsonUtil
 * Carsten Stage			20/Aug/2021			SFT-5517: Corrected method testFetchRecordTypeValuesByUser_CaseObjectType() to create a user instead of fetching one, as this gave issues with a random users with too much access through permission set
 */

@IsTest
public class ChildCaseActionControllerTest {
    
    
    @testSetup
    public static void makeData(){
        // Prepare test data
        Account acc = TestDataUtil.createCreditAccount(true);
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Opportunity oppty = TestDataUtil.createOpportunity(false, acc.Id);
        oppty.StageName = Dictionary.OPPORTUNITY_STAGENAME_CLOSED_WON;
        oppty.Bid_Governance_Sign_off__c = true;
        insert oppty;
    }
    
    @IsTest
    public static void TestgetObjectRecordFieldsAsJSON_AsCaseId(){
        Case cs = TestDataUtil.createCase(false, Dictionary.CASE_RECORDTYPE_DEVNAME_ORDER_HANDLING);
        List<Opportunity> oppList = [SELECT Id FROM Opportunity LIMIT 1];
        cs.Opportunity__c = oppList[0].Id;
        List<Account> accList = [SELECT Id FROM Account LIMIT 1];
        cs.AccountId = accList[0].Id;
       
        List<Contact> conList = [SELECT Id FROM Contact LIMIT 1];
        cs.ContactId = conList[0].Id;
        cs.Tech_contact_same_as_contact__c = true;
        insert cs;

        Test.startTest();
        String resultJSON = ChildCaseActionController.fetchObjectRecordFieldsAsJSON(cs.Id);
        Test.stopTest();
        
        Case caseDeserialized = (Case)JSON.deserialize(resultJSON, Case.class);
        System.assertEquals(null, caseDeserialized.Priority, 'Priority should not be set, as it is in the fieldsToRemove List');
        System.assertNotEquals(null, caseDeserialized.AccountId, 'The AccountId should be available on the new Case');
    }
    
    @IsTest
    public static void testFetchRecordTypeValuesByUser_CaseObjectType(){
		//we create a new user here instead of fetching one random from the DB 
		//because that may lead to fetching one with a permission set that grants too much access (like e.g. a test automation user)
        List<User> testUserList = TestDataUtil.createUsers(1);
        //we change the created user profile to "TDC: Standard User"
        testUserList[0].profileId = [SELECT ID FROM Profile WHERE Name = 'TDC: Standard User'].id; 
        
        Test.startTest();
        Map<Id, String> recordTypeMap = new Map<Id, String>();
        System.runAs(testUserList[0]){
            recordTypeMap = ChildCaseActionController.fetchRecordTypeValuesByUser('case');
        }
        Test.stopTest();
        
        Set<String> recordTypeSet = new Set<String>();
        recordTypeSet.addAll(recordTypeMap.values());
        
		System.assert(recordTypeSet.contains('Customer Care Service Request'), 'TDC: Standard User Profile should be able to create Customer Care Service Request RecordType');
        System.assert(!recordTypeSet.contains('Customer Care Service'), 'TDC: Standard User Profile should not be able to create Customer Care Service RecordType');
    }
}