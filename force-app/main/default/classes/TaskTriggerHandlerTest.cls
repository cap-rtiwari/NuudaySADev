@IsTest
public class TaskTriggerHandlerTest {
  /*  

  @IsTest
    static void testSetAcmContactOnTask_InsertTaskRelatedToAcmWithoutContact_ExpectWhoIdNotSet(){
        // Prepare test data
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(true);
        
        Task t_ACM = TestDataUtil.createTask(false, acm.Id, null);
        t_ACM.Subject = 'Outbound 2019-09-26 09:16:41';
        t_ACM.CallType = Dictionary.TASK_CALLTYPE_OUTBOUND;
        Map<String, Id> mapTaskRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Task');
        Id avayaRtId = mapTaskRecordTypes.get(Dictionary.TASK_RECORD_TYPE_AVAYA_CALL);
        t_ACM.RecordTypeId = avayaRtId;
        t_ACM.WhoId = null;
        
        // Execute
        Test.startTest();
        insert t_ACM;
        Test.stopTest();

        // Assert
        List<Task> tasks = [SELECT Id, WhoId FROM Task WHERE Id =: t_ACM.Id];
        System.assertEquals(null, tasks.get(0).WhoId);
    }

    @IsTest
    static void testSetAcmContactOnTask_InsertTaskRelatedToAcmWithContact_ExpectWhoIdSet(){
        // Prepare test data
        Contact con = TestDataUtil.createContact(true);
        
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(false, con.AccountId);
        System.debug('con.AccountId: ' + con.AccountId);
		acm.Contact__c = con.Id;
        insert acm;
        
        Task t_ACM = new Task();
        t_ACM.Subject = 'Outbound 2019-09-26 09:16:41';
        t_ACM.CallType = Dictionary.TASK_CALLTYPE_OUTBOUND;
        Map<String, Id> mapTaskRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Task');
        Id avayaRtId = mapTaskRecordTypes.get(Dictionary.TASK_RECORD_TYPE_AVAYA_CALL);
        t_ACM.RecordTypeId = avayaRtId;
        t_ACM.WhoId = null;
        t_ACM.WhatId = acm.Id;
        // Execute
        Test.startTest();
        insert t_ACM;
        Test.stopTest();
        
        // Assert
        List<Task> tasks = [SELECT Id, WhoId FROM Task WHERE Id =: t_ACM.Id];
        System.assertEquals(con.Id, tasks.get(0).WhoId);
    }
    
    @IsTest
    static void testSetAcmContactOnTask_InsertTaskRelatedToAcmWithoutContact_ExpectWhoIdSet(){
        // Prepare test data
        Account account = TestDataUtil.createAccount(true);
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(true, account.Id);
        
        
        Task t_ACM = new Task();
        t_ACM.Subject = 'Outbound 2019-09-26 09:16:41';
        t_ACM.CallType = Dictionary.TASK_CALLTYPE_OUTBOUND;
        Map<String, Id> mapTaskRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Task');
        Id avayaRtId = mapTaskRecordTypes.get(Dictionary.TASK_RECORD_TYPE_AVAYA_CALL);
        t_ACM.RecordTypeId = avayaRtId;
        t_ACM.WhoId = null;
        t_ACM.WhatId = acm.Id;
        // Execute
        Test.startTest();
        insert t_ACM;
        Test.stopTest();
        
        // Assert
        List<Task> tasks = [SELECT Id, WhoId FROM Task WHERE Id =: t_ACM.Id];
        System.assertEquals(null, tasks.get(0).WhoId);
    }

    @IsTest
    static void testSetAcmContactOnTask_TaskNotRelatedToAnything_ExpectNothing(){
        // Possibly, Avaya may by accident not relate the task to anything post call
        // Prepare test data
        Task t_ACM = TestDataUtil.createTask(false, null, null);
        t_ACM.Subject = 'Outbound 2019-09-26 09:16:41';
        t_ACM.CallType = Dictionary.TASK_CALLTYPE_OUTBOUND;
        Map<String, Id> mapTaskRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Task');
        Id avayaRtId = mapTaskRecordTypes.get(Dictionary.TASK_RECORD_TYPE_AVAYA_CALL);
        t_ACM.RecordTypeId = avayaRtId;
        
        Boolean isSuccess = true;
        
        // Execute
        Test.startTest();
        try {
            insert t_ACM;
        } catch (Exception e){
            isSuccess = false;
        }
        Test.stopTest();
        
        // Assert
       system.assert(isSuccess);
    }
    
    @IsTest
    static void testSetAccOnTask_InsertTaskRelatedToAcmWithoutAccount_ExpectAccNameIdNotSet(){
        // Prepare test data
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(true);
        
        Task t_ACM = TestDataUtil.createTask(false, acm.Id, null);
        t_ACM.Subject = 'Inbound 2019-09-26 09:16:41';
        t_ACM.CallType = 'Inbound';
        Map<String, Id> mapTaskRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Task');
        Id avayaRtId = mapTaskRecordTypes.get(Dictionary.TASK_RECORD_TYPE_AVAYA_CALL);
        t_ACM.RecordTypeId = avayaRtId;
        t_ACM.WhatId = acm.Id;
        
        // Execute
        Test.startTest();
        insert t_ACM;
        Test.stopTest();

        // Assert
        List<Task> tasks = [SELECT Id, Account_Copy__c, WhatId FROM Task WHERE Id =: t_ACM.Id];
        System.assertEquals(acm.Account__c, tasks.get(0).Account_Copy__c, 'Account was populated on the task.');
        System.assertNotEquals(null, tasks.get(0).WhatId, 'WhatId was not populated on the task.');
    }
    

    @IsTest
    static void testSetLeadOnTask_InsertTaskWithoutAccount_ExpectAccAndContactIdSet(){
        // Prepare test data 
        Contact contact = TestDataUtil.createContact(true, TestDataUtil.createAccount(true).Id);
        Lead lead = TestDataUtil.createLead(false);
        lead.Contact__c = contact.Id;
        lead.Account_name__c = contact.AccountId;
        insert lead;
      
        Task task = TestDataUtil.createTask(false, null, lead.Id);
        task.Subject = 'Outbound 2019-09-26 09:16:41';
        task.CallType = 'Outbound';
        Map<String, Id> mapTaskRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Task');
        Id avayaRtId = mapTaskRecordTypes.get(Dictionary.TASK_RECORD_TYPE_AVAYA_CALL);
        task.RecordTypeId = avayaRtId;
        task.WhoId = lead.Id;
        
        // Execute
        Test.startTest();
        insert task;
        Test.stopTest();

        // Assert
        List<Task> tasks = [SELECT Id, Account_Copy__c, WhatId, WhoId FROM Task WHERE Id =: task.Id];
        System.assertEquals(contact.AccountId, tasks.get(0).Account_Copy__c, 'Account was populated on the task.');
        System.assertEquals(contact.Id, tasks.get(0).WhoId, 'Contact was populated on the task.');
    }
    
    @IsTest
    static void testSetCaseOnTask_InsertTaskWithoutAccount_ExpectAccAndContactIdSet(){
        // Prepare test data 
        Account account = TestDataUtil.createAccount(true);
        Contact contact = TestDataUtil.createContact(true, account.Id);
        Case caseItem = TestDataUtil.createCase(false, account.Id, null);
        caseItem.ContactId = contact.Id;
        caseItem.Administartive_Task__c = true;
        insert caseItem;
        
        Task task = new Task();
        task.Subject = 'Outbound 2019-09-26 09:16:41';
        task.CallType = 'Outbound';
        Map<String, Id> mapTaskRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Task');
        Id avayaRtId = mapTaskRecordTypes.get(Dictionary.TASK_RECORD_TYPE_AVAYA_CALL);
        task.RecordTypeId = avayaRtId;
        task.WhatId = caseItem.Id;
        
        // Execute
        Test.startTest();
        insert task;
        Test.stopTest();

        // Assert
        List<Task> tasks = [SELECT Id, Account_Copy__c, WhatId, WhoId FROM Task WHERE Id =: task.Id];
        System.assertEquals(contact.AccountId, tasks[0].Account_Copy__c, 'Account was populated on the task.');
        System.assertEquals(contact.Id, tasks[0].WhoId, 'Contact was populated on the task.');
    }
    
    @IsTest
    static void testSetCaseOnTask_InsertTaskWithoutAccount_ExpectAccAndNoAccountIdSet(){
        // Prepare test data 
        
        Contact contact = TestDataUtil.createContact(true, null);
        Case caseItem = TestDataUtil.createCase(false, Dictionary.CASE_RECORDTYPE_DEVNAME_ORDER_HANDLING, null, null);
        caseItem.ContactId = contact.Id;
        caseItem.Administartive_Task__c = true;
        Test.startTest();
        insert caseItem;
        
        Task task = new Task();
        task.Subject = 'Outbound 2019-09-26 09:16:41';
        task.CallType = 'Outbound';
        Map<String, Id> mapTaskRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Task');
        Id avayaRtId = mapTaskRecordTypes.get(Dictionary.TASK_RECORD_TYPE_AVAYA_CALL);
        task.RecordTypeId = avayaRtId;
        task.WhatId = caseItem.Id;
        
        // Execute
        
        insert task;
        Test.stopTest();

        // Assert
        List<Task> tasks = [SELECT Id, Account_Copy__c, WhatId, WhoId FROM Task WHERE Id =: task.Id];
        System.assertEquals(null, tasks[0].Account_Copy__c, 'Account was populated on the task.');
        System.assertNotEquals(null, tasks[0].WhoId, 'Contact was populated on the task.');
    }
    
    @IsTest
    static void testSetAccOnTask_InsertTaskRelatedToAcmWithoutAccount_ExpectAccNameIdNotSetOutbound(){
        // Prepare test data
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(true);
        
        Task t_ACM = TestDataUtil.createTask(false, acm.Id, null);
        t_ACM.Subject = 'Outbound 2019-09-26 09:16:41';
        t_ACM.CallType = 'Outbound';
        Map<String, Id> mapTaskRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Task');
        Id avayaRtId = mapTaskRecordTypes.get(Dictionary.TASK_RECORD_TYPE_AVAYA_CALL);
        t_ACM.RecordTypeId = avayaRtId;
        t_ACM.WhatId = acm.Id;
        
        // Execute
        Test.startTest();
        insert t_ACM;
        Test.stopTest();

        // Assert
        List<Task> tasks = [SELECT Id, Account_Copy__c, WhatId FROM Task WHERE Id =: t_ACM.Id];
        System.assertEquals(acm.Account__c, tasks.get(0).Account_Copy__c, 'Account was populated on the task.');
        System.assertNotEquals(null, tasks.get(0).WhatId, 'WhatId was not populated on the task.');
    }
    
    @IsTest
    static void testSetAccOnTask_InsertTaskRelatedToAcmWithoutAccount_ExpectAccNameIdNotSetDuration(){
        // Prepare test data
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(true);
        acm.CampaignType__c = 'Fiber';
        update acm;

        Task t_ACM = TestDataUtil.createTask(false, acm.Id, null);
        t_ACM.Subject = 'Outbound 2019-09-26 09:16:41';
        t_ACM.CallType = 'Outbound';
        Map<String, Id> mapTaskRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Task');
        Id avayaRtId = mapTaskRecordTypes.get(Dictionary.TASK_RECORD_TYPE_AVAYA_CALL);
        t_ACM.RecordTypeId = avayaRtId;
        t_ACM.WhatId = acm.Id;
        t_ACM.CallDurationInSeconds = 120;
        // Execute
        Test.startTest();
        insert t_ACM;
        Test.stopTest();

        // Assert
        List<Task> tasks = [SELECT Id, Account_Copy__c, WhatId FROM Task WHERE Id =: t_ACM.Id];
        System.assertEquals(acm.Account__c, tasks.get(0).Account_Copy__c, 'Account was populated on the task.');
        System.assertNotEquals(null, tasks.get(0).WhatId, 'WhatId was not populated on the task.');
        
        List<Account_Campaign_Member__c> acmList = [SELECT Id, IsOverTime__c FROM Account_Campaign_Member__c WHERE Id =: acm.Id];
        System.assertEquals(true, acmList.get(0).IsOverTime__c, 'IsOverTime__c has been checked.');
    }

    */
    
    @TestSetup
    static void makeData(){
        //create dummy account
        Account dummyAcc=new Account();
        dummyAcc.Name=Label.Dummy_Account_Name;
        dummyAcc.Segment_Level2__c = 'KA';
        insert dummyAcc;
        //create Entitlement
        List<Account> dummyAccList = New List<Account>();
        dummyAccList.add(dummyAcc);
        List<Entitlement> entitlementList = TestDataFactory.createEntitlementRecords(dummyAccList,  'complaint baseline sla process', Label.Case_Type_Complaint, 
                                                             Label.Case_Sub_Type_Standard_Complaint, 'TDC Business Hours');
        insert entitlementList;
        //create new accounts - [0] normal Enterprise Solutions, [1] secret Enterprise Solutions [2] normal Business Solutions [3] MBV Enterprise Solutions
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(4, accountRecordTypeId, 'KA');
        //make second Account in List secret
        accountList[0].CVR__c = '123456';
        accountList[1].Secret_Account__c = true;
        accountList[1].CVR__c = '654987';
        accountList[2].Segment_Level2__c = 'B';
        accountList[3].Segment_Level4__c = Label.Segment_Level4_MBV;
        accountList[3].CVR__c = '654321';
        accountList[3].KIS_Number__c = '123-456-789';
        insert accountList;
        //create new contact
        String contactRecordTypeId = String.valueOf(Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId());
        List<Contact> contactList = TestDataFactory.createContactRecords(accountList, contactRecordTypeId, 1);
        contactList[0].email = 'test@gmail.com';
        insert contactList;
        
    }    
    
    @IsTest
    static void testTaskWithSmsRecordType(){
        // Prepare Test Datea
         
            String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
            List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
            caseList[0].Web_Kis_number__c = '23-456-789';
            caseList[0].Origin='Web - Self Service';
            caseList[0].SuppliedEmail='test@gmail.com';
            caseList[0].subject = 'Account with Kis number';
            caseList[0].Type__c = Label.Case_Type_Billing;
            caseList[0].Sub_Type__c = Label.Case_Sub_Type_Simple;
            insert caseList;
                
        	Id smsRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('SMS Task').getRecordTypeId();
            Task tk =TestDataUtil.createTask(false, caseList[0].Id, null,'SMS_Task');
            tk.Subject='SMS';
            tk.SMSMobile__c='21367416';
            tk.Message__c='Test Class Message';
        
            Test.startTest();
        	insert tk;
        	Test.stopTest();
             // Assert
             List<Task> tasks = [SELECT Id,RecordTypeId,subject,WhatId,SMSMobile__c,Message__c FROM Task WHERE Id =: tk.Id];
             System.assertEquals(smsRecordTypeId, tasks.get(0).RecordTypeId,'SMS recordtype is equal');
			 System.assertNotEquals(null, tasks.get(0).SMSMobile__c, 'WhatId was not populated on the task.');
             System.assertNotEquals(null, tasks.get(0).Message__c, 'WhatId was not populated on the task.'); 
            
    }
    
}