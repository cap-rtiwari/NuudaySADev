/****************************************************************************************
* @author: Vishal Nayak
* @date: 15-11-2020
*
*@Jira Number: SFT-4302
*
*@test class: QuickLeadConvertTest
*@purpose: Testing contents of QuickLeadConvert
*
* Modification Log : 
* ---------------------------------------------------------------------------------------
* Developer                     Date                Description
* -----------------------       -------------       ----------------
* Federico Ciocca               01-10-2022          SFT-7114: Changed value to 'IoT' due to test failures as 'Digital Demand Engine' picklist value has been set to 'Inactive'. Consider removing this test

*/


@IsTest
private class QuickLeadConvertTest{

    /*
    * @description this method helps in setting up necessary data which we can use in other methods.
    */
    @testSetup static void makeData(){
        // Create accounts
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(4, accountRecordTypeId, 'Enterprise Solutions');
        accountList[0].CVR__c = '24978176';
        accountList[0].Name = 'Test Name';
        accountList[0].Segment_Level2__c = System.Label.Account_Segment_Level2_Enterprise_Solutions;
        accountList[1].CVR__c = '24978177';
        accountList[1].Name = 'Test Name1';
        accountList[1].Segment_Level2__c = System.Label.Account_Segment_Level2_Enterprise_Solutions;
        accountList[2].CVR__c = '24978178';
        accountList[2].Name = 'Test Name2';
        accountList[2].Segment_Level2__c = System.Label.Account_Head_Segment_Actimizer;
        accountList[3].CVR__c = '24978179';
        accountList[3].Name = 'Test Name3';
        accountList[3].Segment_Level2__c = 'P';
        insert accountList;       

        // Create contacts
        String contactRecordTypeId = String.valueOf(Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId());
        List<Contact> contactList = TestDataFactory.createContactRecords(accountList, contactRecordTypeId, 2);
        contactList[0].email = 'test1@tdc.dk';
        contactList[0].AccountId = accountList[0].id;
        contactList[0].FirstName='Trigger1';
        contactList[0].LastName='Test1';
        contactList[0].MobilePhone='2323231';
        contactList[1].email = 'test2@tdc.dk';
        contactList[1].FirstName='Trigger2';
        contactList[1].LastName='Test1';
        contactList[1].MobilePhone='2323231';
        contactList[1].AccountId = accountList[0].id;
        contactList[2].email = 'test3@tdc.dk';
        contactList[2].FirstName='Trigger3';
        contactList[2].LastName='Test1';
        contactList[2].MobilePhone='2323231';
        contactList[2].AccountId = accountList[2].id;
        contactList[3].email = 'test4@tdc.dk';
        contactList[3].FirstName='Trigger4';
        contactList[3].LastName='Test1';
        contactList[3].MobilePhone='2323231';
        contactList[3].AccountId = accountList[3].id;
        insert contactList;
    }
    /*
    * @description this method helps in verifying positive scenario for 'Digital Demand Engine' where contact
    * belongs to lead account.
    * Changed to 'IoT' due to test failures as 'Digital Demand Engine' picklist value has been set to 'Inactive'. Consider removing this test
    */
    static testMethod void convertLeadPositiveSMBContactAccountMatch(){
        Account account = [SELECT Id, Name FROM Account WHERE CVR__c='24978176' LIMIT 1];
        Contact contact = [SELECT Id, Name FROM Contact WHERE email='test1@tdc.dk' LIMIT 1];
        //Starting test
        test.startTest();
        //Create Lead
        Lead lead = new Lead();
        lead.FirstName='Trigger1';
        lead.LastName='Test1';
        lead.Company='Trigger Test1';
        lead.Lead_Type__c ='Sales Qualified Lead (SQL)';
        lead.Product_of_Interest__c = 'Access generelt';
        lead.Web_CVR__c = '24978176';
        lead.LeadSource='Web - Open Pages';
        lead.Web_Email__c = 'test1@tdc.dk';
        lead.MobilePhone = '32332323';
        insert lead;
        try{
            System.debug('Created and inserted lead'+lead.id);
            String oppId = QuickLeadConvert.convertIt(lead.id);
            test.stopTest();
            //query newly created lead and check data
            Lead convertedLead = [SELECT Id,ConvertedContactId,ConvertedAccountId,ConvertedOpportunityId
            FROM Lead WHERE Id =:lead.id LIMIT 1];
            Assert.isTrue(convertedLead.ConvertedContactId == contact.id, 'Verify System has associated contact based on the webemail');
            Assert.isTrue(convertedLead.ConvertedAccountId == account.id, 'Verify System has associated account based on the web CVR');

        }catch(exception e){
            System.debug('Contact administrator');
        }
    }

    /*
    * @description this method helps in verifying positive scenario for 'Digital Demand Engine' where contact
    * doesn't belongs to lead account
    * Changed to 'IoT' due to test failures as 'Digital Demand Engine' picklist value has been set to 'Inactive'. Consider removing this test
    */
    static testMethod void convertLeadPositiveSMBContactAccountMismatch(){
        Account account = [SELECT Id, Name FROM Account WHERE CVR__c='24978177' LIMIT 1];
        Contact contact = [SELECT Id, Name FROM Contact WHERE email='test2@tdc.dk' LIMIT 1];
        test.startTest();
        Lead lead = new Lead();
        lead.FirstName='Trigger1';
        lead.LastName='Test1';
        lead.Company='Trigger Test1';
        lead.Lead_Type__c ='Sales Qualified Lead (SQL)';
        lead.Product_of_Interest__c = 'Access generelt';
        lead.Web_CVR__c = '24978177';
        lead.LeadSource='Web - Open Pages';
        lead.Web_Email__c = 'test2@tdc.dk';
        lead.MobilePhone = '32332323';
        insert lead;
        String oppId = QuickLeadConvert.convertIt(lead.id);
        test.stopTest();
        Contact newContact = [SELECT Id, Name FROM Contact WHERE email='test2@tdc.dk' and accountId =: account.Id];
        Lead convertedLead = [SELECT Id,ConvertedContactId,ConvertedAccountId,ConvertedOpportunityId
        FROM Lead WHERE Id =:lead.id LIMIT 1];
        Assert.isTrue(convertedLead.ConvertedContactId != contact.id, 'Verify System has not associating existing contact which is linked to another account');
        Assert.isTrue(convertedLead.ConvertedContactId == newContact.id,'Verify System has created a new contact & linked contact to the lead account');
        Assert.isTrue(convertedLead.ConvertedAccountId == account.id, 'Verify System has associated account based on the web CVR');
    }


    /*
    * @description Verify whether the converted opportunity has been created with type as Actimizer Opportunity
    */
    static testMethod void convertLeadActimizerSMBContactAccountMatch(){
        Account account = [SELECT Id, Name FROM Account WHERE CVR__c='24978178' LIMIT 1];
        Contact contact = [SELECT Id, Name FROM Contact WHERE email='test3@tdc.dk' LIMIT 1];
        //Starting test
        test.startTest();
        //Create Lead
        Lead lead = new Lead();
        lead.FirstName='Trigger1';
        lead.LastName='Test1';
        lead.Company='Trigger Test1';
        lead.Lead_Type__c ='Sales Qualified Lead (SQL)';
        lead.Product_of_Interest__c = 'Access generelt';
        lead.Web_CVR__c = '24978178';
        lead.LeadSource='Web - Open Pages';
        lead.Web_Email__c = 'test3@tdc.dk';
        lead.MobilePhone = '32332323';
        insert lead;
        try{
            String oppId = QuickLeadConvert.convertIt(lead.id);
            test.stopTest();
            //query newly created lead and check data
            Lead convertedLead = [SELECT Id,ConvertedContactId,ConvertedAccountId,ConvertedOpportunityId
            FROM Lead WHERE Id =:lead.id LIMIT 1];
            Assert.isTrue(convertedLead.ConvertedContactId == contact.id, 'Verify System has associated contact based on the webemail');
            Assert.isTrue(convertedLead.ConvertedAccountId == account.id, 'Verify System has associated account based on the web CVR');

        }catch(exception e){
            System.debug('Contact administrator');
        }
    }

}