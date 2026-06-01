/*
    * @description this method helps cover LeadMappingService and ContactAccountFinderService classes
    *****...*/
@isTest
public class LeadMappingServiceTest {
    
    @testSetup
    static void setupTestData() {
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(5, accountRecordTypeId, 'B');
        accountList[0].KIS_Number__c= '4112-09-20-20.05.33.000000';
        accountList[0].CVR__c = null;
        accountList[1].KIS_Number__c = '4666-09-20-20.05.33.000000';
        accountList[1].CVR__c = null;
        accountList[2].KIS_Number__c = '4888-09-20-20.05.35.000000';
        accountList[2].CVR__c = null;
        accountList[3].CVR__c = '123456';
        accountList[4].CVR__c = '654321';
        accountList[4].Segment_Level2__c = 'KA';
        insert accountList;
        // Create Test Accounts
        //Account acc1 = new Account(Name = 'Test Account 1', CVR__c = '123456', Segment_Level2__c = 'B');
        //Account acc2 = new Account(Name = 'Test Account 2', CVR__c = '654321', Segment_Level2__c = 'KA');
        //insert new List<Account>{acc1, acc2};

        // Create Test Contacts
        Contact con1 = new Contact(FirstName = 'John', LastName = 'Doe',Phone='8888888', Email = 'john@example.com', AccountId = accountList[3].Id, Email_Opt_In__c = false, Inactive__c = true);
        Contact con2 = new Contact(FirstName = 'Jane', LastName = 'Doe',Phone='9889888', Email = 'jane@example.com', AccountId = accountList[4].Id, Email_Opt_In__c = true);
        Contact con3 = new Contact(FirstName = 'Jane', LastName = 'Doe',Phone='9889888', Email = 'jane@example.com', AccountId = accountList[4].Id, Email_Opt_In__c = false);
        insert new List<Contact>{con1, con2, con3};
            
         String contactRecordTypeId = String.valueOf(Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId());
        List<Contact> contactList = TestDataFactory.createContactRecords(accountList, contactRecordTypeId, 1);
        contactList[0].email = 'test@tdc.dk';
        contactList[3].Email_Opt_In__c = false;
        contactList[3].Inactive__c = true;
        contactList[4].Email_Opt_In__c = true;
        
        Contact con = TestDataFactory.createContact(false, accountList[4].Id);
        con.email = contactList[4].email;
        con.Email_Opt_In__c = false;
        contactList.add(con);
        insert contactList;
        for(Contact c :contactList ){
            System.debug('test class c'+c);
        }
    }
    
    @isTest
    static void testLeadMapping_withExistingContact() {
			List<Lead> testLeads = new List<Lead>();
            Lead leadObj = TestDataFactory.createLead(false);
			leadObj.Web_CVR__c = '123456';
			leadObj.Email = 'email@email.com3';
            leadObj.Product_of_Interest__c = 'SOC';
            leadObj.Lead_Type__c = 'Sales Qualified Lead (SQL)';
            leadObj.LeadSource= 'Marketing Cloud';
            leadObj.Email_Opt_In__c = false;
			testLeads.add(leadObj);
        
            Lead leadObj1 = TestDataFactory.createLead(false);
			leadObj1.Web_CVR__c = '654321';
			leadObj1.Email = 'email@email.com4';
            leadObj1.Product_of_Interest__c = 'SOC';
            leadObj1.Lead_Type__c = 'Sales Qualified Lead (SQL)';
            leadObj1.LeadSource= 'Web - Open Pages';
            leadObj1.Email_Opt_In__c = true;
			testLeads.add(leadObj1);

        //List<Lead> testLeads = new List<Lead>{
            //new Lead(FirstName = 'Test', LastName = 'Lead1', Email = 'john@example.com',Phone='8888888',Product_of_Interest__c = 'Fixed Voice', Web_CVR__c = '123456',LeadSource = 'Marketing Cloud', Email_Opt_In__c = false, Status = 'New', Company = 'Test Company'),
            //new Lead(FirstName = 'Test', LastName = 'Lead2', Email = 'jane@example.com', Phone='8888888',Product_of_Interest__c = 'Fixed Voice', Web_CVR__c = '654321',LeadSource = 'Web - Open Pages', Email_Opt_In__c = true, Status = 'New', Company = 'Test Company')
       // };
        insert testLeads;
        
        // Prepare input data for LeadMappingService
        Map<String, List<Account>> cvrAccountListMap = new Map<String, List<Account>>();
        cvrAccountListMap.put('123456', [SELECT Id FROM Account WHERE CVR__c = '123456']);
        cvrAccountListMap.put('654321', [SELECT Id FROM Account WHERE CVR__c = '654321']);

        Map<String, Contact> mcEmailContactMap = new Map<String, Contact>();
        for (Contact c : [SELECT Id, Email, AccountId,Account.CVR__c, Inactive__c, Email_Opt_In__c FROM Contact WHERE Email IN ('email@email.com3', 'email@email.com4')]) {
            mcEmailContactMap.put(c.Account.CVR__c + '_' + c.Email, c);
        }
        
        // Act
        Test.startTest();
        LeadMappingService.leadMapping(cvrAccountListMap, testLeads, mcEmailContactMap);
        Test.stopTest();
        
        // Assert
        Lead updatedLead = [SELECT Contact__c, Account_name__c FROM Lead WHERE Email = 'email@email.com3'];
        System.assertNotEquals(null, updatedLead.Contact__c, 'Lead should be associated with existing Contact');
        System.assertNotEquals(null, updatedLead.Account_name__c, 'Lead should be associated with existing Account');
    }
    
    @isTest 
    static void testLeadMapping_withNewContactCreation() {
        // Arrange (Setup Test Data)
        Account testAccount = new Account(Name = 'Test Account', CVR__c = '4516789', Segment_Level2__c = 'KA');
        insert testAccount;  // Ensure Account exists before querying
        List<Lead> leads = new List<Lead>(); 
        Lead newLead = TestDataFactory.createLead(false);
            newLead.Email = 'new@example.com';
            newLead.Product_of_Interest__c = 'Fixed Voice'; 
            newLead.Web_CVR__c = '4516789';
            newLead.Email_Opt_In__c = true;
            newLead.LeadSource = 'Marketing Cloud';
            newLead.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        leads.add(newLead);
        Lead newLead1 = TestDataFactory.createLead(false);
            newLead1.Email = 'new123@example.com';
            newLead1.Product_of_Interest__c = 'Fixed Voice'; 
            newLead1.Web_CVR__c = '4516789';
            newLead1.Email_Opt_In__c = false;
            newLead1.LeadSource = 'Marketing Cloud';
            newLead1.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        leads.add(newLead1);
        Lead newLead2 = TestDataFactory.createLead(false);
            newLead2.Email = 'new123@example.com';
            newLead2.Product_of_Interest__c = 'Fixed Voice';
            newLead2.Web_CVR__c = '4516789';
            newLead2.Email_Opt_In__c = true;
            newLead2.LeadSource = 'Marketing Cloud';
            newLead2.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        leads.add(newLead2);
         Lead newLead3 = TestDataFactory.createLead(false);
            newLead3.Email = 'new456@example.com';
            newLead3.Web_Email__c = 'new789@example.com'; 
            newLead3.Product_of_Interest__c = 'Fixed Voice'; 
            newLead3.Web_CVR__c = '4516789';
            newLead3.Email_Opt_In__c = false;
            newLead3.LeadSource = 'Marketing Cloud'; 
            newLead3.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        leads.add(newLead3);
        Lead newLead4 = TestDataFactory.createLead(false);
            newLead4.Email = 'new456@example.com'; 
            newLead4.Web_Email__c = 'new789@example.com'; 
            newLead4.Product_of_Interest__c = 'Fixed Voice'; 
            newLead4.Web_CVR__c = '4516789';
            newLead4.Email_Opt_In__c = true;
            newLead4.LeadSource = 'Marketing Cloud';
            newLead4.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        leads.add(newLead4);
        insert leads;

        
        
        Map<String, List<Account>> cvrAccountListMap = new Map<String, List<Account>>();
        
        //  Query the inserted Account and put it into the map
        List<Account> fetchedAccounts = [SELECT Id FROM Account WHERE CVR__c = '4516789'];
        System.assertNotEquals(0, fetchedAccounts.size(), 'Test Account should be present');

        cvrAccountListMap.put('4516789', fetchedAccounts);

        Map<String, Contact> mcEmailContactMap = new Map<String, Contact>(); // Empty map for new contact scenario

        // Act
        Test.startTest();
        LeadMappingService.leadMapping(cvrAccountListMap, leads, mcEmailContactMap);
        Test.stopTest();

        //  Query the Contact after the method executes
        List<Contact> insertedContacts = [SELECT Id, Email, AccountId FROM Contact where Email = 'new@example.com'];
        System.debug('Inserted Contacts: ' + insertedContacts);
		
        // Assert
        System.assertNotEquals(0, insertedContacts.size(), 'New Contact should be created');
        System.assertEquals(testAccount.Id, insertedContacts[0].AccountId, 'Contact should be linked to the correct Account');
    }


    @isTest
    static void testLeadMapping_bulkProcessing() {
        // Arrange
        List<Lead> testLeads = new List<Lead>();
        for (Integer i = 0; i < 50; i++) {
            testLeads.add(new Lead(FirstName = 'Bulk', LastName = 'Lead' + i, Email = 'bulk' + i + '@example.com', Web_CVR__c = '123456',Phone='8888888',Product_of_Interest__c = 'Fixed Voice',LeadSource = 'Marketing Cloud', Email_Opt_In__c = false, Status = 'New', Company = 'Test Company' ));
        
        }
        testLeads[1].Web_Email__c = 'test123@5555.dk';  
        testLeads[1].Email_Opt_In__c = false;
        
        insert testLeads;
        
        
        Map<String, List<Account>> cvrAccountListMap = new Map<String, List<Account>>();
        cvrAccountListMap.put('123456', [SELECT Id FROM Account WHERE CVR__c = '123456']);

        Map<String, Contact> mcEmailContactMap = new Map<String, Contact>();
        
        // Act
        Test.startTest();
        LeadMappingService.leadMapping(cvrAccountListMap, testLeads, mcEmailContactMap);
        Test.stopTest();
        List<ProcessTransaction__c> pt = new List<ProcessTransaction__c>([Select Id from ProcessTransaction__c]);
        System.debug('pt'+pt);
        // Assert
        Integer newContactsCount = [SELECT COUNT() FROM Contact WHERE Email LIKE 'bulk%' AND AccountId IN (SELECT Id FROM Account WHERE CVR__c = '123456')];
        System.assertEquals(100, newContactsCount, 'All new Leads should result in new Contacts being created');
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
            leadObj.Email_Opt_In__c = true;
            leadObj.Lead_Type__c = 'Sales Qualified Lead (SQL)';
            leadObj.LeadSource= 'Web - Open Pages';
			insertLeads.add(leadObj);
        }
        
		

        //Start test execution
        Test.startTest();
        insert insertLeads;
        Test.stopTest();

        // Validate inserted Leads
        List<Lead> insertedLeads = [SELECT Id, Contact__c,Email, Account_name__c, Web_KIS_Number__c FROM Lead where Web_KIS_Number__c!= null];
        
        System.assertEquals(insertLeads.size(), insertedLeads.size(), 'Lead count mismatch');

        for (Lead lead : insertedLeads) {
            System.debug('lead.Account_name__c'+lead.Account_name__c);
            System.assertNotEquals(null, lead.Account_name__c, 'Account should not be null after insert');
            System.assertNotEquals(null, lead.Contact__c, 'Contact should not be null after insert');

        }
    }
    
}