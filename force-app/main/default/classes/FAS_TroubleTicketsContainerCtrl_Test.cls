@isTest
private class FAS_TroubleTicketsContainerCtrl_Test {
	@isTest static void testfetchDetails() {
        Account acc = new Account(Name='Test Account',KIS_Number__c = '11234-123',UltimateMotherKIS__c ='11234-123', TT_Hierarchy__c = true,Segment_Level2__c = 'KA');
        insert acc;
    	ApexPages.StandardController sc = new ApexPages.StandardController(acc);
        FAS_TroubleTicketsContainerCtrl ref = new FAS_TroubleTicketsContainerCtrl(sc);
    }
    
}