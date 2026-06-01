/*********************************************************************************************************************
* Author    :Srinath Vallab
* Date      :14th May, 2019
* Purpose   :Has test methods to test Case assignment rules based on the case trigger helper.

* Modified by:
* Lars Østergaard       16/08/2019      Added Account insert, as required because of TestDataFactory update
**********************************************************************************************************************/
@isTest
public class CareAssignmentRulesTest {
    public static testmethod void testSimpleBillingAssignment(){
        Test.startTest();
        list<Case> Caselist = new list<Case>();
        Caselist = TestDataFactory.createCaseRecords(5,Schema.SObjectType.case.RecordTypeInfosByName.get('Customer Care Service').RecordTypeId);
         Account acc = TestDataUtil.createAccount(true);
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Id contactId =[SELECT Id FROM Contact LIMIT 1].Id ;
        Id accountId =[SELECT Id,Head_Segment__c FROM Account LIMIT 1].Id ;
        for(Case c: Caselist){
            c.origin = 'Manual';
            c.Type__c = 'Billing';
            c.sub_type__c = 'Simple';
            c.priority='Normal (Follow SVL)';
            c.contactid =contactId ;
            c.accountId =accountId;
        }
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.assignmentRuleHeader.useDefaultRule= true;
        Database.insert(Caselist,dmo);

        Test.stopTest();
        list<Case> caselist2 = [SELECT Id,assignment_toggler__c, ownerid,priority,SVL__c,Head_Segment__c ,status
                               FROM Case 
                               WHERE origin = 'Manual' and Type__c = 'Billing' and sub_type__c = 'Simple'
                               LIMIT 5];
        system.debug('caselist2::::'+caselist2);
        for(Case c:caselist2){
            //Checking if case owner is updated from logged in user (Will be updated to Queue)
           System.assert(c.ownerId!=Userinfo.getUserId());
        }
        for(Case c:caselist2){
            c.Assignment_Toggler__c =!c.Assignment_Toggler__c;
            c.type__c = 'Complaint';
        }
        Database.DMLOptions dmo2 = new Database.DMLOptions();
        dmo2.assignmentRuleHeader.useDefaultRule= true;
        Database.insert(caselist2,dmo2);
        
        
        
        caselist2 = [SELECT Id,assignment_toggler__c, ownerid,priority,SVL__c,Head_Segment__c ,status
                               FROM Case 
                               WHERE origin = 'Manual' and Type__c = 'Complaint'];
        system.debug('caselist2::::'+caselist2);
        Group complaintQueue = [select id,Name, DeveloperName  from Group where name='Complaints' and type='Queue'];
        for(Case c:caselist2){
            System.assertEquals(complaintQueue.Id,c.ownerId);
        }
    }
    
    public static testmethod void testCaseCreationFromOutlook(){
        Test.startTest();
        list<Case> Caselist = new list<Case>();
        system.debug(':::testCaseCreationFromOutlook....');
        Caselist = TestDataFactory.createCaseRecords(5,Schema.SObjectType.case.RecordTypeInfosByName.get('Customer Care Service').RecordTypeId);
          Account acc = TestDataUtil.createAccount(true);
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Id contactId =[SELECT Id FROM Contact LIMIT 1].Id ;
        Id accountId =[SELECT Id,Head_Segment__c FROM Account LIMIT 1].Id ;
        for(Case c: Caselist){
            c.origin = 'Outlook';
            c.Type__c = 'Complaint';
            c.priority='Normal (Follow SVL)';
            c.contactid =contactId ;
            c.accountId =accountId;
        }
        
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.assignmentRuleHeader.useDefaultRule= true;
        Database.insert(Caselist,dmo);
        Test.stopTest();
        
        /* SFT-2206 Optimization
        list<Case> caselist2 = [SELECT Id,assignment_toggler__c, ownerid,priority,SVL__c,Head_Segment__c ,status
                               FROM Case 
                               WHERE origin = 'Outlook' and Type__c = 'Complaint'
                               LIMIT 5];
        system.debug('caselist2::::'+caselist2);*/
        Group complaintQueue = [select id,Name, DeveloperName  from Group where name='Complaints' and type='Queue'];
        for(Case c:[SELECT Id,assignment_toggler__c, ownerid,priority,SVL__c,Head_Segment__c ,status
                               FROM Case 
                               WHERE origin = 'Outlook' and Type__c = 'Complaint'
                               LIMIT 5]){
            System.assertEquals(complaintQueue.Id,c.ownerId);
        }
        
    }
    @testsetup
    public static void testData(){
        list<Account> accts = new list<Account>();
        accts = TestDataFactory.createAccountRecords(1,Schema.SObjectType.Account.RecordTypeInfosByName.get('Medium Accounts').RecordTypeId ,'KA');
        insert accts;
        Account a = new Account(Name=Label.Dummy_Account_Name, RecordTypeId = Schema.SObjectType.Account.RecordTypeInfosByName.get('Medium Accounts').RecordTypeId,Segment_Level2__c = 'KA');
        insert a;
        
        list<Contact> Conlist = new list<Contact>();
        Conlist = TestDataFactory.createContactRecords(accts,Schema.SObjectType.Contact.RecordTypeInfosByName.get('Default Contact Record Type').RecordTypeId,1);
        
        list<Entitlement> entitlements = TestDataFactory.createEntitlementRecords(accts, 
                                                                                  'Billing baseline SLA process',
                                                                                  'Billing', 
                                                                                  'Simple', 
                                                                                  'TDC Business Hours');
        entitlements.addAll(TestDataFactory.createEntitlementRecords(accts, 
                                                                                  'Complaint baseline SLA process',
                                                                                  'Billing', 
                                                                                  'Simple', 
                                                                                  'TDC Business Hours'));
        entitlements.addAll(TestDataFactory.createEntitlementRecords(accts, 
                                                                                  'Complaint baseline SLA process',
                                                                                  'Complaint', 
                                                                                  '', 
                                                                                  'TDC Business Hours'));
        entitlements.addAll(TestDataFactory.createEntitlementRecords(new list<Account>{a}, 
                                                                                  'Complaint baseline SLA process',
                                                                                  'Complaint', 
                                                                                  '', 
                                                                                  'TDC Business Hours'));

        insert entitlements;
        
        
    }
}