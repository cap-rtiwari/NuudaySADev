/***************************************************************************************************************
* Author    : Vishal Nayak
* Date      : 11 Oct May, 2019.
* Purpose   : Testing contents of Lead Trigger Helper.
* Test Class: LeadTriggerHelperTest.
* Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Lars Østergaard           16-11-2020          SFT-4298: Added functionality for testing secret Leads
* Carsten Stage             01-06-2022          SFT-4620: Added testWebtoLeadBothKisAndCvrNumber because providing both Kis and CVR values currently will lead to a ListException (should be corrected in another story and then this test should be removed again)

**********************************************************************************************************************/
@IsTest 
public class LeadTriggerHelperTest  {
    
    /**
    * @description this method helps in setting up necessary data which we can use in other methods.
    */
    @TestSetup
    public static void makeData(){
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(7, accountRecordTypeId, 'B');
        accountList[0].KIS_Number__c= '4112-09-20-20.05.33.000000';
        accountList[0].CVR__c = null;
       	accountList[1].CVR__c = '24978176';
       	accountList[1].KIS_Number__c= null;
       	accountList[2].CVR__c = '24978177';
        accountList[2].KIS_Number__c= null;
       	accountList[3].CVR__c = '24978178';
        accountList[3].KIS_Number__c = null;
        accountList[3].Secret_Account__c = true;
        accountList[4].CVR__c = '24978179';
        accountList[4].KIS_Number__c = null;
        accountList[4].Secret_Account__c = true;
        accountList[5].KIS_Number__c = '4666-09-20-20.05.33.000000';
        accountList[5].CVR__c = null;
        accountList[6].KIS_Number__c = '4888-09-20-20.05.35.000000';
        accountList[6].CVR__c = null;
        insert accountList;
        //create new contact
        String contactRecordTypeId = String.valueOf(Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId());
        List<Contact> contactList = TestDataFactory.createContactRecords(accountList, contactRecordTypeId, 1);
        contactList[0].email = 'test@tdc.dk';
        insert contactList;
        
        
        String secretQueueId = System.Label.Secret_Leads_Queue_Id;

        // Insert the org-default hierarchy record
        ConfigGroupIds__c orgDefault = new ConfigGroupIds__c(
            SetupOwnerId = UserInfo.getOrganizationId(),
            Secret_Leads_Queue_18__c = secretQueueId
        );
        insert orgDefault;

    }

    /*
    *   Method    : testWebtoLeadSingleCVR
    *   Purpose   : this is a method used to test if Lead is associated with Account & Contact for a unique CVR Number
    */
    @IsTest
    public static void testWebtoLeadSingleCVR(){
        Id accountId = [SELECT Id FROM Account WHERE CVR__c = '24978176' LIMIT 1].Id;
        Id contactId = [SELECT Id FROM Contact Limit 1].Id;
        Contact c = [Select Id, email, Account.cvr__c from Contact where Id =:contactId ];
        c.AccountId = accountId;
        update c;
        Test.startTest();
        Lead leadObj = TestDataFactory.createLead(false);
        leadObj.Lead_Type__c= 'Sales Qualified Lead (SQL)';
        leadObj.Product_of_Interest__c='Mobil og løsning';
        leadObj.Web_CVR__c='24978176';
        leadObj.Web_Email__c='test@tdc.dk';
        insert leadObj;
        Test.stopTest();
        List<Lead> leadAfterAssignment = [SELECT Account_name__c,Contact__c,OwnerId FROM Lead WHERE Id =: leadObj.Id];
        System.assertEquals(accountId, leadAfterAssignment.get(0).Account_name__c);
        System.assertEquals(c.Id, leadAfterAssignment.get(0).Contact__c);
        //Checks if lead is correctly assigned to Queue
        Id iotQueueId = GroupUtil.getMapOfQueueIdsByDeveloperNames().get('SMB_MV_L_sningsteam_Alle');
        System.assertEquals(iotQueueId, leadAfterAssignment.get(0).OwnerId);
    }

    /*
    *   Method    : testChangeLeadTypeQueues
    *   Purpose   : this is a method used to test when Lead type is changed & assignment rule is fired.
    */
    @IsTest
    public static void testChangeLeadTypeQueues(){
        Lead leadObj = TestDataFactory.createLead(false);
        leadObj.Lead_Type__c= 'Sales Qualified Lead (SQL)';
        leadObj.Product_of_Interest__c='Access generelt';
        leadObj.Email = 'test@tdc.dk';
        leadObj.Web_CVR__c='24978176';
        leadObj.Web_Email__c='test@tdc.dk';
        insert leadObj;
        Test.startTest(); 
        List<Lead> updatedLeadObjList = [SELECT Lead_Type__c FROM Lead WHERE email =: 'test@tdc.dk' LIMIT 1];
        updatedLeadObjList[0].Lead_Type__c= 'General Sales Enquiry';
        update updatedLeadObjList;
        Test.stopTest();
        List<Lead> leadAfterAssignment = [SELECT Account_name__c,Contact__c,OwnerId FROM Lead WHERE email =: 'test@tdc.dk'];
        Id csQueueId = GroupUtil.getMapOfQueueIdsByDeveloperNames().get('SMB_Fiberteam_Alle');
        System.assertEquals(csQueueId, leadAfterAssignment.get(0).OwnerId);
    }

    /*
    *   Method    :  testWebtoLeadKisNumber
    *   Purpose   : This method tests if lead get associated with Account and contact for given kis number
    */
    @IsTest
    public static void testWebtoLeadKisNumber(){
        Id accountId = [SELECT Id FROM Account WHERE KIS_Number__c= '4112-09-20-20.05.33.000000' LIMIT 1].Id;
        Id contactId = [SELECT Id FROM Contact Limit 1].Id;
        Test.startTest();
        Lead leadObj = TestDataFactory.createLead(false);
        leadObj.LeadSource = 'Web';
        leadObj.Lead_Type__c= 'Sales Qualified Lead (SQL)';
        leadObj.Product_of_Interest__c='Mobil og løsning';
        leadObj.Web_KIS_Number__c= '4112-09-20-20.05.33.000000';
        leadObj.Web_Email__c='test@tdc.dk';
        insert leadObj;
        Test.stopTest();
        List<Lead> leadAfterAssignment = [SELECT Account_name__c,Contact__c,OwnerId FROM Lead WHERE Id =: leadObj.Id];
        System.assertEquals(accountId, leadAfterAssignment.get(0).Account_name__c);
        System.assertEquals(contactId, leadAfterAssignment.get(0).Contact__c);
        //Checks if lead is correctly assigned
        Id iotQueueId = GroupUtil.getMapOfQueueIdsByDeveloperNames().get('SMB_MV_L_sningsteam_Alle');
        System.assertEquals(iotQueueId, leadAfterAssignment.get(0).OwnerId);
    }

     /*
    *   Method    : testWebtoLeadMultipleCVRs
    *   Purpose   : This is a method used to test if Lead is associated with Account & Contact when multiple associated with a given CVR
    */
    @IsTest
    public static void testWebtoLeadMultipleCVRs(){
        List<Account> accountList = [SELECT Id FROM Account WHERE KIS_Number__c = null AND Secret_Account__c = false LIMIT 2];
        //make accounts have same CVR
        accountList[0].CVR__c = '24978178';
        accountList[1].CVR__c = '24978178';
        update accountList;
        Contact contactAccount = [SELECT Id,accountId FROM Contact WHERE email = 'test@tdc.dk'];
        contactAccount.accountId = accountList[0].Id;
        update contactAccount;
        Test.startTest();
        Lead leadObj = TestDataFactory.createLead(false);
        leadObj.LeadSource = 'Web';
        leadObj.Lead_Type__c= 'Sales Qualified Lead (SQL)';
        leadObj.Product_of_Interest__c='Mobil og løsning';
        leadObj.Web_Email__c='test@tdc.dk';
        leadObj.Web_CVR__c='24978178';
        insert leadObj;
        Test.stopTest();
        
        List<Lead> leadAfterInsert = [SELECT Account_name__c,Contact__c,OwnerId FROM Lead WHERE Id =: leadObj.Id];
        System.assertEquals(contactAccount.Id, leadAfterInsert[0].Contact__c);
        System.assertEquals(contactAccount.accountId, leadAfterInsert[0].Account_name__c);
        Id iotQueueId = GroupUtil.getMapOfQueueIdsByDeveloperNames().get('SMB_MV_L_sningsteam_Alle');
        System.assertEquals(iotQueueId, leadAfterInsert.get(0).OwnerId);
    }

    /*
    *   Method    : testWebtoLeadBothKisAndCvrNumber 
    *   Purpose   : If both Kis and Cvr are provided a System.ListException should be thrown
    */
    @IsTest
    public static void testWebtoLeadBothKisAndCvrNumber(){
        Test.startTest();
        Lead leadObj = TestDataFactory.createLead(false);
        leadObj.Lead_Type__c= 'Digital Demand Engine';
        leadObj.Product_of_Interest__c='Mobil og løsning';
        leadObj.Web_CVR__c='24978176';
        leadObj.Web_KIS_Number__c= '4112-09-20-20.05.33.000000';
        leadObj.Web_Email__c='test@tdc.dk';
        try{
            insert leadObj;
            system.assert(false, 'It should not be possible to provide both Kis and CVR number');
        } catch (System.DMLException e){
            system.assert(true, 'Not possible to provide both Kis and CVR number');
        }
        Test.stopTest();
    }

    @isTest
    public static void setLeadSecretOnInsertTest(){
        Lead leadObj = TestDataFactory.createLead(false);
        leadObj.LeadSource = Dictionary.LEAD_SOURCE_WEBOPENPAGES;
        leadObj.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        leadObj.Product_of_Interest__c = 'Mobil og løsning';
        leadObj.Web_Email__c = 'test@tdc.dk';
        leadObj.Web_CVR__c = '24978178';
        leadObj.RecordTypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Lead', Dictionary.LEAD_RECORDTYPE_DEVNAME_LEAD_RECORD_TYPE);
        Test.startTest();
        insert leadObj;
        Test.stopTest();

        List<Lead> secretLeads = new List<Lead>([SELECT Id, Secret_Lead__c, OwnerId FROM Lead WHERE Id = :leadObj.Id]);
        System.assertEquals(true, secretLeads[0].Secret_Lead__c, 'The lead should be secret after insert');

        Id secretQueueId = GroupUtil.getMapOfQueueIdsByDeveloperNames().get(Dictionary.GROUP_QUEUE_DEVELOPERNAME_SECRETLEADS);
        System.assertEquals(secretQueueId, secretLeads[0].OwnerId, 'The lead should be assigned to the secret queue');
    }
    
    
    @isTest
    public static void setLeadSecretOnAccountChangeNonSecretToNonSecretTest(){
        String webCVR = [select CVR__c from account where Secret_Account__c = true LIMIT 1].CVR__c;
        Lead leadObj = TestDataFactory.createLead(false);
        leadObj.LeadSource = Dictionary.LEAD_SOURCE_WEBOPENPAGES;
        leadObj.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        leadObj.Product_of_Interest__c = 'Mobil og løsning';
        leadObj.Web_Email__c = 'test@tdc.dk';
        leadObj.Web_CVR__c = '24978178';
        leadObj.Secret_Lead__c = true;
        leadObj.RecordTypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Lead', Dictionary.LEAD_RECORDTYPE_DEVNAME_LEAD_RECORD_TYPE);
        insert leadObj;
        
        List<Lead> leadBeforeUpdate = new List<Lead>([SELECT Id, Secret_Lead__c, OwnerId FROM Lead WHERE Id = :leadObj.Id LIMIT 1]);
        System.assertEquals(true, leadBeforeUpdate[0].Secret_Lead__c, 'Lead should  be secret before update');
        
        Id secretQueueId = GroupUtil.getMapOfQueueIdsByDeveloperNames().get(Dictionary.GROUP_QUEUE_DEVELOPERNAME_SECRETLEADS);
        System.assertEquals(secretQueueId, leadBeforeUpdate[0].OwnerId, 'Lead should be in the Secret Leads Queue before update');

        Id secretAccountId = [SELECT Id FROM Account WHERE Secret_Account__c = true and CVR__c = '24978179' LIMIT 1].Id;
        leadBeforeUpdate[0].Account_name__c = secretAccountId;
        Test.startTest();
        update leadBeforeUpdate;
        Test.stopTest();
        
        List<Lead> leadAfterUpdate = new List<Lead>([SELECT Id, Secret_Lead__c, OwnerId FROM Lead WHERE Id = :leadObj.Id]);
        System.assertEquals(true, leadAfterUpdate[0].Secret_Lead__c, 'Lead should be secret after update');
        System.assertEquals(secretQueueId, leadAfterUpdate[0].OwnerId, 'Lead should be in the Secret Leads Queue after update');
    }

    @isTest
    public static void setLeadSecretOnAccountChangeNonSecretToSecretTest(){
        Lead leadObj = TestDataFactory.createLead(false);
        leadObj.LeadSource = Dictionary.LEAD_SOURCE_WEBOPENPAGES;
        leadObj.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        leadObj.Product_of_Interest__c = 'Mobil og løsning';
        leadObj.Web_Email__c = 'test@tdc.dk';
        leadObj.Web_CVR__c = '24978176';
        leadObj.RecordTypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Lead', Dictionary.LEAD_RECORDTYPE_DEVNAME_LEAD_RECORD_TYPE);
        insert leadObj;
        
        List<Lead> leadBeforeUpdate = new List<Lead>([SELECT Id, Secret_Lead__c, OwnerId FROM Lead WHERE Id = :leadObj.Id LIMIT 1]);
        System.assertEquals(false, leadBeforeUpdate[0].Secret_Lead__c, 'Lead should not be secret before update');
        
        Id secretQueueId = GroupUtil.getMapOfQueueIdsByDeveloperNames().get(Dictionary.GROUP_QUEUE_DEVELOPERNAME_SECRETLEADS);
        System.assertNotEquals(secretQueueId, leadBeforeUpdate[0].OwnerId, 'Lead should not be in the Secret Leads Queue before update');

        Id secretAccountId = [SELECT Id FROM Account WHERE Secret_Account__c = true LIMIT 1].Id;
        leadBeforeUpdate[0].Account_name__c = secretAccountId;
        Test.startTest();
        update leadBeforeUpdate;
        Test.stopTest();
        
        List<Lead> leadAfterUpdate = new List<Lead>([SELECT Id, Secret_Lead__c, OwnerId FROM Lead WHERE Id = :leadObj.Id]);
        System.assertEquals(true, leadAfterUpdate[0].Secret_Lead__c, 'Lead should be secret after update');
        System.assertEquals(secretQueueId, leadAfterUpdate[0].OwnerId, 'Lead should be in the Secret Leads Queue after update');
    }

    @isTest
    public static void setLeadTest(){
        Lead leadObj = TestDataFactory.createLead(false);
        leadObj.LeadSource = Dictionary.LEAD_SOURCE_WEBOPENPAGES;
        leadObj.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        leadObj.Product_of_Interest__c = 'Mobil og løsning';
        leadObj.Web_Email__c = 'test@tdc.dk';
        leadObj.Web_CVR__c = '24978176';
        leadObj.RecordTypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Lead', Dictionary.LEAD_RECORDTYPE_DEVNAME_LEAD_RECORD_TYPE);
        insert leadObj;
        
        List<Lead> leadBeforeUpdate = new List<Lead>([SELECT Id, Secret_Lead__c, OwnerId FROM Lead WHERE Id = :leadObj.Id LIMIT 1]);
        System.assertEquals(false, leadBeforeUpdate[0].Secret_Lead__c, 'Lead should not be secret before update');
        
        Id secretQueueId = GroupUtil.getMapOfQueueIdsByDeveloperNames().get(Dictionary.GROUP_QUEUE_DEVELOPERNAME_SECRETLEADS);
        System.assertNotEquals(secretQueueId, leadBeforeUpdate[0].OwnerId, 'Lead should not be in the Secret Leads Queue before update');

        Id secretAccountId = [SELECT Id FROM Account WHERE Secret_Account__c = true LIMIT 1].Id;
        leadBeforeUpdate[0].Account_name__c = secretAccountId;
        Test.startTest();
        update leadBeforeUpdate;
        Test.stopTest();
        
        List<Lead> leadAfterUpdate = new List<Lead>([SELECT Id, Secret_Lead__c, OwnerId FROM Lead WHERE Id = :leadObj.Id]);
        System.assertEquals(true, leadAfterUpdate[0].Secret_Lead__c, 'Lead should be secret after update');
        System.assertEquals(secretQueueId, leadAfterUpdate[0].OwnerId, 'Lead should be in the Secret Leads Queue after update');
    }

    @isTest
    public static void sactionForManualLeadRecordsTest(){
        Id accountId = [SELECT Id FROM Account WHERE KIS_Number__c= '4112-09-20-20.05.33.000000' LIMIT 1].Id;
        Contact contact = [SELECT Id, FirstName, LastName, Email, Phone FROM Contact Limit 1];
        contact.AccountId = accountId;
        update contact;
        Test.startTest();
        Lead leadObj = TestDataFactory.createLead(false);
        leadObj.Account_name__c = accountId;
        leadObj.Contact__c = contact.Id;
        leadObj.LeadSource = 'Other';
        leadObj.Product_of_Interest__c ='Access generelt'; 
        leadObj.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        insert leadObj;
        Test.stopTest();

        Lead leadAfterAssignment = [SELECT Account_name__c,Contact__c,OwnerId FROM Lead WHERE Id =: leadObj.Id];
        leadAfterAssignment.FirstName = contact.FirstName;
        leadAfterAssignment.LastName = contact.LastName;
        leadAfterAssignment.Email = contact.Email;
        leadAfterAssignment.Phone = contact.Phone;
    }
    
    @isTest
    static void testBulkLeadCreationCVR() {
        // Retrieve Accounts & Contacts from @testSetup
        List<Account> accounts = [SELECT Id, Name, CVR__c FROM Account];
        List<Contact> contacts = [SELECT Id,Email, Account.CVR__c FROM Contact where Account.CVR__c!=null ];
		List<Lead> insertLeads = new List<Lead>();
        
       // Insert Bulk Leads
        List<Lead> leads = new List<Lead>();
        for (Contact c: contacts) {
            Lead leadObj = TestDataFactory.createLead(false);
			leadObj.Web_CVR__c = c.Account.CVR__c;
			leadObj.Email = c.Email;
            leadObj.Product_of_Interest__c = 'SOC';
            leadObj.Lead_Type__c = 'Sales Qualified Lead (SQL)';
            leadObj.LeadSource= 'Marketing Cloud';
			insertLeads.add(leadObj);
        }
        
        Lead leadObj = TestDataFactory.createLead(false);
            leadObj.Web_CVR__c =contacts[0].Account.CVR__c;
			leadObj.Email = 'new@123.dk';
        	leadObj.Web_Email__c = 'new@123.dk';
            leadObj.Product_of_Interest__c = 'SOC';
            leadObj.Lead_Type__c = 'Sales Qualified Lead (SQL)';
            leadObj.LeadSource= 'Marketing Cloud';
			insertLeads.add(leadObj);

        //Start test execution
        Test.startTest();
        insert insertLeads;
        Test.stopTest();

        // Validate inserted Leads
        List<Lead> insertedLeads = [SELECT Id, Contact__c,Email, Account_name__c, Web_CVR__c FROM Lead];
        
        System.assertEquals(insertLeads.size(), insertedLeads.size(), 'Lead count mismatch');

        for (Lead lead : insertedLeads) {
            System.assertNotEquals(null, lead.Account_name__c, 'Account should not be null after insert');
            System.assertNotEquals(null, lead.Contact__c, 'Contact should not be null after insert');

        }
    }
    
    @isTest
    static void testBulkLeadCreationKisNr() {
        // Retrieve Accounts & Contacts from @testSetup
        List<Account> accounts = [SELECT Id, Name, KIS_Number__c FROM Account where KIS_Number__c!=null];
        List<Contact> contacts = [SELECT Id,Email, Account.KIS_Number__c FROM Contact where Account.KIS_Number__c!=null ];
		List<Lead> insertLeads = new List<Lead>();
               
        //update contacts;

        // Insert Bulk Leads.
        List<Lead> leads = new List<Lead>();
        for (Contact c: contacts) {
            Lead leadObj = TestDataFactory.createLead(false);
			leadObj.Web_KIS_Number__c = c.Account.KIS_Number__c;
			leadObj.Web_Email__c = c.Email;
            leadObj.Product_of_Interest__c = 'SOC';
            leadObj.Lead_Type__c = 'Sales Qualified Lead (SQL)';
            leadObj.LeadSource= 'Web - Open Pages';
			insertLeads.add(leadObj);
        }
        
        

        //Start test execution
        Test.startTest();
        insert insertLeads;
        Test.stopTest();

        // Validate inserted Leads
        List<Lead> insertedLeads = [SELECT Id, Contact__c,Email, Account_name__c, Web_KIS_Number__c FROM Lead];
        
        System.assertEquals(insertLeads.size(), insertedLeads.size(), 'Lead count mismatch');

        for (Lead lead : insertedLeads) {
            System.assertNotEquals(null, lead.Account_name__c, 'Account should not be null after insert');
            System.assertNotEquals(null, lead.Contact__c, 'Contact should not be null after insert');

        }
    }
    
    @isTest
    static void testShareSubmittedLeadWithPartnerUser() {
        Id accountId = [SELECT Id FROM Account WHERE KIS_Number__c= '4112-09-20-20.05.33.000000' LIMIT 1].Id;
        Contact contact = [SELECT Id, FirstName, LastName, Email, Phone FROM Contact Limit 1];
        contact.AccountId = accountId;
        update contact;
        
        Lead leadObj = TestDataFactory.createLead(false);
        leadObj.Account_name__c = accountId;
        leadObj.Contact__c = contact.Id;
        leadObj.LeadSource = Dictionary.LEAD_SOURCE_PARTNER_SUBMITTED;
        leadObj.Product_of_Interest__c ='Access generelt'; 
        leadObj.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        leadObj.Not_Submitted_By_Partner__c = true;
        insert leadObj;

        Test.startTest();
        leadObj.Not_Submitted_By_Partner__c = false;
        update leadObj;
        Test.stopTest();        

    }
}