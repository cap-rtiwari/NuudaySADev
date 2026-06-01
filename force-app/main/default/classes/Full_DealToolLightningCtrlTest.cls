@isTest
public class Full_DealToolLightningCtrlTest {

    static testMethod void Testdealhierarchy2() {
        Account testAcc;
        testAcc =  new Account();
        testAcc.AccountNumber = '001';
        testAcc.Name = 'Account TDC Test';
        testAcc.KIS_Number__c = '4051-06-08-18.32.46.017067';
        testAcc.UltimateMotherKIS__c = '4051-06-08-18.32.46.017067';
        testAcc.BillingStreet = 'TDC BillingStreet';
        testAcc.BillingCity = 'TDC BillingCity';
        testAcc.BillingCountry = 'Denmark';
        testAcc.Segment_Level2__c = 'B';
        
        insert testAcc;
        
        Account testAcc1 =  new Account();
        testAcc1.AccountNumber = '001';
        testAcc1.Name = 'Account TDC Test';
        testAcc1.KIS_Number__c = '4051-06-08-18.32.46.017068';
        testAcc1.UltimateMotherKIS__c = '4051-06-08-18.32.46.017067';
        testAcc1.BillingStreet = 'TDC BillingStreet';
        testAcc1.BillingCity = 'TDC BillingCity';
        testAcc1.BillingCountry = 'Denmark';
        testAcc1.Segment_Level2__c = 'B';
        testAcc1.ParentId = testAcc.Id;
        insert testAcc1;
        
        Account testAcc2 =  new Account();
        testAcc2.AccountNumber = '001';
        testAcc2.Name = 'Account TDC Test';
        testAcc2.KIS_Number__c = '4051-06-08-18.32.46.017069';
        testAcc2.UltimateMotherKIS__c = '4051-06-08-18.32.46.017067';
        testAcc2.BillingStreet = 'TDC BillingStreet';
        testAcc2.BillingCity = 'TDC BillingCity';
        testAcc2.BillingCountry = 'Denmark';
        testAcc2.Segment_Level2__c = 'B';
        testAcc2.ParentId = testAcc1.Id;
        insert testAcc2;
        
        DealToolData__c dealData = new DealToolData__c();
        dealData.Lid__c = '2343233';
        dealData.Account__c = testAcc2.id;
        dealData.Type__c = 'MobileInfo';
        insert dealData;
        
        DealToolData__c dealData2 = new DealToolData__c();
        dealData2.Lid__c = '2343234';
        dealData2.Account__c = testAcc2.id;
        dealData2.Type__c = 'MobileInfo';
        insert dealData2;
        
        AccountHierarchyDealTool__c Obj = new AccountHierarchyDealTool__c();
        obj.Name = 'test';
        obj.ParentId__c = String.valueOf(testAcc1.Id);
        obj.SelectedParentId__c = String.valueOf(testAcc1.Id);
        insert Obj;

        Test.startTest();
        //system.debug('get lids:::'+Full_DealToolLightningCtrl.getAccountLIDWrapperList((String)testAcc.Id));
        List <Full_DealToolLightningCtrl.AcctsNLidswrapper> accWrappers =  Full_DealToolLightningCtrl.getAccountLIDWrapperList((String)testAcc.Id);
        system.assertEquals(2,accWrappers.size());
        system.assert(Full_DealToolLightningCtrl.SaveChildren((String)testAcc.Id));
        Full_DealToolLightningCtrl.geturlForDealTool((String)testAcc.Id);
        Full_DealToolLightningCtrl.geturlForFiberKit((String)testAcc.Id);
        Test.stopTest();
    
        list<Deal_Tool_Usage__c> dealToolUsageRecs = [SELECT Id FROM Deal_Tool_Usage__c];
        //Deal_Tool_Usage__c
        system.assertEquals(2,dealToolUsageRecs.size());
    }

}