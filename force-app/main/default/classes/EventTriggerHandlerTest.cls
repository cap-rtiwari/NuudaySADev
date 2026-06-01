/*********************************************************************************************************************
* Author    : Nicky Torstensson
* Date      : 28th of August 2019
* Purpose   : Tests the methods in EventTriggerHandler
*
**********************************************************************************************************************/

@IsTest
public class EventTriggerHandlerTest {

    @IsTest
    private static void testValidateUserDeletingEvent_NotPartnerUser_NoError(){
        // We create the user

        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR, 'Circumvent_Validation_Rules');
        Id profileId = [SELECT Id FROM Profile WHERE Name = :Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR].Id;
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, null);
        
        // We prepare the event record, inserting it as the user created
        String errorMessage;
        System.runAs(testUsersList[0]){
            Event evt = TestDataUtil.createEvent(true);
        
        	// Execute
        	Test.startTest();
        	try {
        	    delete evt;
        	} catch (Exception e){
        	    errorMessage = e.getMessage();
        	}     
            Test.stopTest();
        
        	// Assert that the message is null (no error is expected to be thrown)
        	Assert.isNull(errorMessage, 'Should be no error message');
        }
    }
    
    @IsTest
    private static void testSetMAExternalIdOnEventsRelatedToOpptysInsert_MultipleEvents_RelatedToOpptys_WithMAExternalId(){
        // Setup base test data
        Account acc = TestDataUtil.createAccount(true);
        Campaign camp = TestDataUtil.createCampaign(true, acc.Id);
        List<Account_Campaign_Member__c> acms = TestDataUtil.createAccountCampaignMembers(true, 2, acc.Id, camp.Id, Dictionary.ACM_RECORDTYPE_DEVNAME_TELE_SALES);
        Opportunity oppty1 = TestDataUtil.createOpportunity(false, acc.Id, Dictionary.OPPORTUNITY_RECORDTYPE_DEVNAME_ACTIMIZER);
        Opportunity oppty2 = TestDataUtil.createOpportunity(false, acc.Id, Dictionary.OPPORTUNITY_RECORDTYPE_DEVNAME_ACTIMIZER);
        oppty1.MA_External_Id__c = '0001-01-01-19.02.47.2160040032400001OzVLgAAN000000001';
        oppty2.MA_External_Id__c = '0001-01-01-19.02.47.2160040032400001OzVLgAAN000000002';
        oppty1.Account_Campaign__c = acms.get(0).Id;
        oppty2.Account_Campaign__c = acms.get(1).Id;
        List<Opportunity> opptys = new List<Opportunity>{oppty1, oppty2};
        insert opptys;
        
        // Prepare the events
        Event evt1 = TestDataUtil.createEvent(false);
        Event evt2 = TestDataUtil.createEvent(false);
        evt1.WhatId = oppty1.Id;
        evt2.WhatId = oppty2.Id;
        List<Event> events = new List<Event>{evt1, evt2};
            
        // Execute
        Test.startTest();
        insert events;
        Test.stopTest();
        
        // Assert that since the MA_External_Id__c is populated after insert
        Map<Id, Event> eventMap = new Map<Id, Event>([SELECT Id, MA_External_Id__c FROM Event]);
        Event evt1After = eventMap.get(evt1.Id);
        Event evt2After = eventMap.get(evt2.Id);
        Assert.areEqual(oppty1.MA_External_Id__c, evt1After.MA_External_Id__c, 'Event should have opps external id');
        Assert.areEqual(oppty2.MA_External_Id__c, evt2After.MA_External_Id__c, 'Event should have opps external id');
    }
    
    @IsTest
    private static void testSetMAExternalIdOnEventsRelatedToOpptys_Insert_MultipleEvents_RelatedToOpptys_WithoutMAExternalId(){
        // Setup base test data
        Account acc = TestDataUtil.createAccount(true);
        Opportunity oppty1 = TestDataUtil.createOpportunity(false, acc.Id, Dictionary.OPPORTUNITY_RECORDTYPE_DEVNAME_SALES_OPPTY);
        Opportunity oppty2 = TestDataUtil.createOpportunity(false, acc.Id, Dictionary.OPPORTUNITY_RECORDTYPE_DEVNAME_SALES_OPPTY);
        oppty1.MA_External_Id__c = null;
        oppty2.MA_External_Id__c = null;
        List<Opportunity> opptys = new List<Opportunity>{oppty1, oppty2};
        insert opptys;
        
        // Prepare the events
        Event evt1 = TestDataUtil.createEvent(false);
        Event evt2 = TestDataUtil.createEvent(false);
        evt1.WhatId = oppty1.Id;
        evt2.WhatId = oppty2.Id;
        List<Event> events = new List<Event>{evt1, evt2};
            
        // Execute
        Test.startTest();
        insert events;
        Test.stopTest();
        
        // Assert that since the related opportunities do not have MA_External_Id__c, after insert the events will also not
        Map<Id, Event> eventMap = new Map<Id, Event>([SELECT Id, MA_External_Id__c FROM Event]);
        Event evt1After = eventMap.get(evt1.Id);
        Event evt2After = eventMap.get(evt2.Id);
        Assert.areEqual(oppty1.MA_External_Id__c, evt1After.MA_External_Id__c, 'Event should have opps external id');
        Assert.areEqual(oppty2.MA_External_Id__c, evt2After.MA_External_Id__c, 'Event should have opps external id');
    }
    
    @IsTest
    private static void testSetMAExternalIdOnEventsRelatedToOpptys_Insert_MultipleEvents_NotRelatedToOpptys(){
        // Setup base test data
        Account acc1 = TestDataUtil.createAccount(false);
        Account acc2 = TestDataUtil.createAccount(false);
        List<Account> accs = new List<Account>{acc1, acc2};
        insert accs;
        
        // Prepare the events
        Event evt1 = TestDataUtil.createEvent(false);
        Event evt2 = TestDataUtil.createEvent(false);
        evt1.WhatId = acc1.Id;
        evt2.WhatId = acc2.Id;
        List<Event> events = new List<Event>{evt1, evt2};
            
        // Execute
        Test.startTest();
        insert events;
        Test.stopTest();
        
        // Assert that the value of MA_External_Id__c is null
        Map<Id, Event> eventMap = new Map<Id, Event>([SELECT Id, MA_External_Id__c FROM Event]);
        Event evt1After = eventMap.get(evt1.Id);
        Event evt2After = eventMap.get(evt2.Id);
        Assert.isNull(evt1After.MA_External_Id__c, 'Should be null');
        Assert.isNull(evt2After.MA_External_Id__c, 'Should be null');
    }
    
    @IsTest
    private static void testSetMAExternalIdOnEventsRelatedToOpptys_Update_MultipleEvents_RelatedToOpptys_WithMAExternalId(){
        // Setup base test data
        Account acc = TestDataUtil.createAccount(true);
        Campaign camp = TestDataUtil.createCampaign(true, acc.Id);
        List<Account_Campaign_Member__c> acms = TestDataUtil.createAccountCampaignMembers(true, 2, acc.Id, camp.Id, Dictionary.ACM_RECORDTYPE_DEVNAME_TELE_SALES);
        Opportunity oppty1 = TestDataUtil.createOpportunity(false, acc.Id, Dictionary.OPPORTUNITY_RECORDTYPE_DEVNAME_ACTIMIZER);
        Opportunity oppty2 = TestDataUtil.createOpportunity(false, acc.Id, Dictionary.OPPORTUNITY_RECORDTYPE_DEVNAME_ACTIMIZER);
        oppty1.MA_External_Id__c = '0001-01-01-19.02.47.2160040032400001OzVLgAAN000000001';
        oppty2.MA_External_Id__c = '0001-01-01-19.02.47.2160040032400001OzVLgAAN000000002';
        oppty1.Account_Campaign__c = acms.get(0).Id;
        oppty2.Account_Campaign__c = acms.get(1).Id;
        List<Opportunity> opptys = new List<Opportunity>{oppty1, oppty2};
        insert opptys;
        
        // Create the events
        Event evt1 = TestDataUtil.createEvent(false);
        Event evt2 = TestDataUtil.createEvent(false);
        evt1.WhatId = oppty1.Id;
        evt2.WhatId = oppty2.Id;
        List<Event> events = new List<Event>{evt1, evt2};
        insert events;
        
        // Prepare to update the events
        evt1.MA_External_Id__c = null;
        evt2.MA_External_Id__c = null;
        List<Event> eventsToUpdate = new List<Event>{evt1, evt2};
            
        // Execute
        Test.startTest();
        update eventsToUpdate;
        Test.stopTest();
        
        // Assert that since the MA_External_Id__c is populated after the update
        Map<Id, Event> eventMap = new Map<Id, Event>([SELECT Id, MA_External_Id__c FROM Event]);
        Event evt1After = eventMap.get(evt1.Id);
        Event evt2After = eventMap.get(evt2.Id);
        Assert.areEqual(oppty1.MA_External_Id__c, evt1After.MA_External_Id__c, 'Event should have opps external id');
        Assert.areEqual(oppty2.MA_External_Id__c, evt2After.MA_External_Id__c, 'Event should have opps external id');
    }
    
    @IsTest
    private static void testSetMAExternalIdOnEventsRelatedToOpptys_Update_MultipleEvents_RelatedToOpptys_WithoutMAExternalId(){
        // Setup base test data
        Account acc = TestDataUtil.createAccount(true);
        Opportunity oppty1 = TestDataUtil.createOpportunity(false, acc.Id, Dictionary.OPPORTUNITY_RECORDTYPE_DEVNAME_SALES_OPPTY);
        Opportunity oppty2 = TestDataUtil.createOpportunity(false, acc.Id, Dictionary.OPPORTUNITY_RECORDTYPE_DEVNAME_SALES_OPPTY);
        oppty1.MA_External_Id__c = null;
        oppty2.MA_External_Id__c = null;
        List<Opportunity> opptys = new List<Opportunity>{oppty1, oppty2};
        insert opptys;
        
        // Create the events
        Event evt1 = TestDataUtil.createEvent(false);
        Event evt2 = TestDataUtil.createEvent(false);
        evt1.WhatId = oppty1.Id;
        evt2.WhatId = oppty2.Id;
        List<Event> events = new List<Event>{evt1, evt2};
        insert events;
        
        // Prepare to update the events
		evt1.MA_External_Id__c = 'NOT THE OPPTY MA EXT ID1';
		evt2.MA_External_Id__c = 'NOT THE OPPTY MA EXT ID2';
        List<Event> eventsToUpdate = new List<Event>{evt1, evt2};
            
        // Execute
        Test.startTest();
        update eventsToUpdate;
        Test.stopTest();
        
        // Assert that since the related opportunities do not have MA_External_Id__c, after update the events will also not
        Map<Id, Event> eventMap = new Map<Id, Event>([SELECT Id, MA_External_Id__c FROM Event]);
        Event evt1After = eventMap.get(evt1.Id);
        Event evt2After = eventMap.get(evt2.Id);
        Assert.areEqual(oppty1.MA_External_Id__c, evt1After.MA_External_Id__c, 'Event should have opps external id');
        Assert.areEqual(oppty2.MA_External_Id__c, evt2After.MA_External_Id__c, 'Event should have opps external id');
    }
    
    @IsTest
    private static void testSetMAExternalIdOnEventsRelatedToOpptys_Update_MultipleEvents_NotRelatedToOpptys(){
        // Setup base test data
        Account acc1 = TestDataUtil.createAccount(false);
        Account acc2 = TestDataUtil.createAccount(false);
        List<Account> accs = new List<Account>{acc1, acc2};
        insert accs;
        
        // Create the events
        Event evt1 = TestDataUtil.createEvent(false);
        Event evt2 = TestDataUtil.createEvent(false);
        evt1.WhatId = acc1.Id;
        evt2.WhatId = acc2.Id;
        List<Event> events = new List<Event>{evt1, evt2};
        insert events;
        
        // Prepare to update the events
        String valueBeforeDmlAction = 'WHATEVER IT IS BEFORE, IT WILL BE AFTER';
		evt1.MA_External_Id__c = valueBeforeDmlAction;
		evt2.MA_External_Id__c = valueBeforeDmlAction;
        List<Event> eventsToUpdate = new List<Event>{evt1, evt2};
            
        // Execute
        Test.startTest();
        update eventsToUpdate;
        Test.stopTest();
        
        // Assert that the value of the field is the same as before
        Map<Id, Event> eventMap = new Map<Id, Event>([SELECT Id, MA_External_Id__c FROM Event]);
        Event evt1After = eventMap.get(evt1.Id);
        Event evt2After = eventMap.get(evt2.Id);
        Assert.areEqual(valueBeforeDmlAction, evt1After.MA_External_Id__c, 'Event should have opps external id');
        Assert.areEqual(valueBeforeDmlAction, evt2After.MA_External_Id__c, 'Event should have opps external id');
    }
}