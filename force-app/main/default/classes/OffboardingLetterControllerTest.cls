/*****************************************************************
*   Author  :Abhilash P G
*   Date    :10/Mar/2020
*   Purpose :Test class for OffboardingLetterController.
********************************************************************/
@IsTest 
private class OffboardingLetterControllerTest {
    
    @IsTest
    static void testOffboardingConstructor(){
        // Create Account and Contact for test
        Account acc = TestDataUtil.createAccount(true);
        acc.Segment_Level2__c = 'KA';
        update acc;
                
        Opportunity opp = TestDataUtil.createOpportunity(true, acc.Id);
        
        Opportunity opp1 = [Select Id,Opportunity_Number__c From Opportunity Where Id =:opp.Id LIMIT 1];
        
        // Create contract rec
        List<Contract> createActiveContracts = TestDataUtil.createActiveContract(acc.Id,opp1.Opportunity_Number__c,'Home Office Connections');
        
        PageReference ref = Page.OffboardingLetterPDF;
        ref.getParameters().put('id',createActiveContracts[0].Id);
        Test.setCurrentPage(ref);
        OffboardingLetterController offCon = new OffboardingLetterController();
        
        Test.startTest();
        OffboardingLetterController.sendOffboardingEmail(new List<Id>{createActiveContracts[0].Id} );
        Test.stopTest();
        List<EmailMessage> emailmsg = [SELECT HtmlBody,Id,Subject FROM EmailMessage LIMIT 1];
        Assert.areEqual(emailmsg[0].Subject,Label.Offboarding_Letter_Subject,'Email not sent');
    }
    
}