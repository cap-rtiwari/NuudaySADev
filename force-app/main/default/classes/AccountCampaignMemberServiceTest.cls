/* Author:  Nicky Torstensson
 * Date:    25-09-2019
 * Purpose: Contains test methods for the methods in AccountCampaignMemberService class
 *          When writing the methods, please use the method name as prefix, so we know
 *          what you're testing.
 */

@IsTest
public class AccountCampaignMemberServiceTest {
    
    // Author:  Nicky Torstensson
	// Date:    25-09-2019
    // We expect that since the rescheduled time is within the next 10 minutes,
    // that the status changes to new (so it is in the list view of ACM records)
    // and the priority changes to urgent (so it gets at the top of the sorted list)
    // such that sales reps focus on their acm call record from the top.
    @IsTest
    public static void testUpdateAcmsCloseToRescheduledTime_RescheduledNext3Minutes_ExpectStatusPriorityChange(){
        // Prepare test data
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(false);
        acm.RescheduledTime__c = System.now().addMinutes(3);
        acm.Status__c = Dictionary.ACM_STATUS_RESCHEDULED;
        
        Map<String, Id> mapAcmRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Account_Campaign_Member__c');
        Id teleSalesRtId = mapAcmRecordTypes.get(Dictionary.ACM_RECORDTYPE_DEVNAME_TELE_SALES);
        acm.RecordTypeId = teleSalesRtId;
        
        insert acm;
        
        // Execute
        Test.startTest();
        AccountCampaignMemberService acmService = new AccountCampaignMemberService();
        acmService.updateAcmsCloseToRescheduledTime();
        Test.stopTest();
        
        // Assert
        List<Account_Campaign_Member__c> acms = [SELECT Id, Status__c, Priority__c FROM Account_Campaign_Member__c WHERE Id =: acm.Id];
        System.assertEquals(1, acms.size());
        System.assertEquals(Dictionary.ACM_STATUS_PLANNED, acms.get(0).Status__c);
    }
    
    // Author:  Nicky Torstensson
	// Date:    25-09-2019
    // We expect that since the rescheduled time is far in the future,
    // no change is made to the record, because the sales rep should not get
    // their ACM call record in focus (i.e. at the top of their list view)
    // because it is currently not relevant for them
    @IsTest
    public static void testUpdateAcmsCloseToRescheduledTime_RescheduledNextHour_ExpectNoChange(){
        // Prepare test data
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(false);
        acm.RescheduledTime__c = System.now().addHours(1);
        acm.Status__c = Dictionary.ACM_STATUS_RESCHEDULED;
        
        Map<String, Id> mapAcmRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Account_Campaign_Member__c');
        Id teleSalesRtId = mapAcmRecordTypes.get(Dictionary.ACM_RECORDTYPE_DEVNAME_TELE_SALES);
        acm.RecordTypeId = teleSalesRtId;
        
        insert acm;
        
        // Execute
        Test.startTest();
        AccountCampaignMemberService acmService = new AccountCampaignMemberService();
        acmService.updateAcmsCloseToRescheduledTime();
        Test.stopTest();
        
        // Assert
        List<Account_Campaign_Member__c> acms = [SELECT Id, Status__c, Priority__c FROM Account_Campaign_Member__c WHERE Id =: acm.Id];
        System.assertEquals(1, acms.size());
        System.assertEquals(Dictionary.ACM_PRIORITY_MEDIUM, acms.get(0).Priority__c);
        System.assertEquals(Dictionary.ACM_STATUS_RESCHEDULED, acms.get(0).Status__c);
    }
    
    // Author:  Nicky Torstensson
	// Date:    25-09-2019
    // We expect that since the rescheduled time is in the past, and likely the sales rep
    // forgot about the call record, so we should not change it
    @IsTest
    public static void testUpdateAcmsCloseToRescheduledTime_RescheduledAnHourAgo_ExpectNoChange(){
        // Prepare test data
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(false);
        acm.RescheduledTime__c = System.now().addHours(-1);
        acm.Status__c = Dictionary.ACM_STATUS_RESCHEDULED;
        
        Map<String, Id> mapAcmRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Account_Campaign_Member__c');
        Id teleSalesRtId = mapAcmRecordTypes.get(Dictionary.ACM_RECORDTYPE_DEVNAME_TELE_SALES);
        acm.RecordTypeId = teleSalesRtId;
        
        insert acm;
        
        // Execute
        Test.startTest();
        AccountCampaignMemberService acmService = new AccountCampaignMemberService();
        acmService.updateAcmsCloseToRescheduledTime();
        Test.stopTest();
        
        // Assert
        List<Account_Campaign_Member__c> acms = [SELECT Id, Status__c, Priority__c FROM Account_Campaign_Member__c WHERE Id =: acm.Id];
        System.assertEquals(1, acms.size());
        System.assertEquals(Dictionary.ACM_STATUS_RESCHEDULED, acms.get(0).Status__c);
    }
}