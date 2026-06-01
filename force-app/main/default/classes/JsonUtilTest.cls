/* Author: Manas Kumar Behera
 * Date: 23-09-2019
 * Description: Tests JsonUtil
 * Change log:
 * Name:					Date:				Change:
 * Lars Østergaard			17/Sep/2020			SFT-4066: Updated to create some test data separately
 */

@IsTest
public class JsonUtilTest {
    
    @testSetup
    public static void makeData(){
        // Prepare test data
        Account acc = TestDataUtil.createAccount(true);
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Opportunity oppty = TestDataUtil.createOpportunity(false, acc.Id);
        oppty.StageName = Dictionary.OPPORTUNITY_STAGENAME_CLOSED_WON;
        oppty.Bid_Governance_Sign_off__c = true;
        insert oppty;
    }
    
    @IsTest
    public static void TestgetObjectRecordFieldsAsJSON_AsCaseId(){
        
//      Case cs = TestDataUtil.createCase(false, Dictionary.CASE_RECORDTYPE_DEVNAME_ORDER_HANDLING);
        Case cs = TestDataUtil.createCase(false, Dictionary.CASE_RECORDTYPE_BCM_IMPLEMENTATION_HANDLING);
        List<Opportunity> oppList = [SELECT Id FROM Opportunity LIMIT 1];
        cs.Opportunity__c = oppList[0].Id;
        List<Account> accList = [SELECT Id FROM Account LIMIT 1];
        cs.AccountId = accList[0].Id;
        List<Contact> conList = [SELECT Id FROM Contact LIMIT 1];
        cs.ContactId = conList[0].Id;
        cs.Tech_contact_same_as_contact__c = true;
        insert cs;

        Test.startTest();
        String resultJSON = JsonUtil.getObjectRecordFieldsAsJSON(cs.Id, new List<String>{'Priority'});
        Test.stopTest();
        
        Case caseDeserialized = (Case)JSON.deserialize(resultJSON, Case.class);
        System.assertEquals(null, caseDeserialized.Priority, 'Priority should not be set, as it is in the fieldsToRemove List');
        System.assertEquals(Label.Status_New, caseDeserialized.Status, 'The Status should be new, as that is the default value');
    }
}