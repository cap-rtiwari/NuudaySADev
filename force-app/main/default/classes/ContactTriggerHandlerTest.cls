// Testclass for ContactTriggerHandler.
@IsTest
public class ContactTriggerHandlerTest {
    
    @IsTest
    static void createContactFromACMConfirmContact(){
        Account acc = TestDataUtil.createAccount(true);
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(false);
        acm.RescheduledTime__c = System.now().addMinutes(3);
        acm.Status__c = Dictionary.ACM_STATUS_RESCHEDULED;
        acm.Account__c = acc.Id;
        Map<String, Id> mapAcmRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Account_Campaign_Member__c');
        Id teleSalesRtId = mapAcmRecordTypes.get(Dictionary.ACM_RECORDTYPE_DEVNAME_TELE_SALES);
        acm.RecordTypeId = teleSalesRtId;

        insert acm;

        Contact con = new Contact();
        con.ACM_Record_Id__c =  acm.Id;
        con.AccountId = acc.Id;
        con.LastName = 'test contact';
        con.Email = 'test@test.com';
        con.Phone = '3727837218';
        insert con;

        List<tNPS_Survey__c> tnpsObj = [Select Id,Contact__c from tNPS_Survey__c LIMIT 1];

        Assert.areEqual(tnpsObj[0].Contact__c,con.Id,'Wrong Contact!');
    }
    @IsTest //Test for deleteGDPRContact solution
    static void deleteGDPRContactWithWrongPermission() {
        Account acc = TestDataUtil.createAccount(true);
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Contract contract = TestDataUtil.createContract(true, acc.Id);
        ContractContactRole CCR = new ContractContactRole(Role='GDPR Contact', ContactId=con.Id, ContractId=contract.Id);
        insert CCR;
        Test.startTest();
        Boolean ContainsError = false;
        try {
            delete con;
        } catch (Exception e) {
            ContainsError = e.getMessage().contains(Label.GDPR_Contact_Deletion_Error_Message);
        }
        Test.stopTest();        
        Assert.isTrue(ContainsError, 'Recieved either no error or wrong error');
        Assert.areEqual(1, [SELECT Id FROM Contact].size(), 'No contact should have been deleted');
        Assert.areEqual(1, [SELECT Id FROM ContractContactRole].size(), 'ContractContactRole should still exist');
    }
    
    
    @isTest
    static void testContactCheckboxTrigger() {
        
        // Create a test Contact
         List<Account> accountList = TestDataFactory.createAccountRecords(1, Schema.SObjectType.Account.RecordTypeInfosByName.get('Large Accounts').RecordTypeId ,'KA');
        insert accountList;
        
        List<Contact> contactList = TestDataFactory.createContactRecords(accountList, Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId(), 3);
        contactList[0].Created_by_assisted_contact_creation__c = true;
        insert contactList;
		
        Test.startTest();
        Set<Id> setcontactIds = new Set<Id>();
        Set<Id> unsetcontactIds = new Set<Id>();

        for(Contact c1 : contactList){
            c1.Email_Opt_In__c = true;
            setcontactIds.add(c1.Id);
        }        
        update contactList;
		
        for(Contact c2 : contactList){
            c2.Email_Opt_In__c = false;
            unsetcontactIds.add(c2.Id);
        }        
        update contactList;  
        // SFT-8406
        EmailProcessingQueueable queueableJob = new EmailProcessingQueueable(setcontactIds, true);
        ID jobID = System.enqueueJob(queueableJob);        
        Test.stopTest();     
		System.assertNotEquals(null, jobID, 'Queueable job should be enqueued successfully.');
       }
}