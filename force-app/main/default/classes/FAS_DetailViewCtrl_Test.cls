@isTest
private class FAS_DetailViewCtrl_Test {
    @isTest static void testfetchDetails() {
            // Set mock callout class 
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
            FAS_DetailViewCtrl.fetchDetails('20171009-000031');
    }
}