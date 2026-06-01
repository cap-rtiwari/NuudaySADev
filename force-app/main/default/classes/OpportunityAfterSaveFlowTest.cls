/**
 * Created by pigulaks on 2022-05-19.
 */

@IsTest
private class OpportunityAfterSaveFlowTest {
    @TestSetup
    static void makeData(){
        TestDataUtil.createAccountOpportunityAndContract();
    }

    @IsTest
    static void linkRenewedContractTest() {
        Opportunity existingOpp = [SELECT Id FROM Opportunity LIMIT 1];
        Contract existingCon = [SELECT Id FROM Contract LIMIT 1];

        existingOpp.SBQQ__RenewedContract__c = existingCon.Id;
        existingOpp.Type = 'Renegotiation';
        Test.startTest();
        update existingOpp;
        Contract updatedContract = [SELECT SBQQ__RenewalOpportunity__c FROM Contract WHERE Id =: existingCon.Id];
        System.assertEquals(updatedContract.SBQQ__RenewalOpportunity__c, existingOpp.Id, 'Renewal opportunity link missing on renewed contract');
        Test.stopTest();
    }

    @IsTest
    static void unlinkRenewedContractTest() {
        Opportunity existingOpp = [SELECT Id FROM Opportunity LIMIT 1];
        Contract existingCon = [SELECT Id FROM Contract LIMIT 1];

        existingOpp.SBQQ__RenewedContract__c = existingCon.Id;
        existingOpp.Type = 'Renegotiation';
        update existingOpp;

        Test.startTest();
        existingOpp.SBQQ__RenewedContract__c = null;
        update existingOpp;
        Contract updatedContract = [SELECT SBQQ__RenewalOpportunity__c FROM Contract WHERE Id =: existingCon.Id];
        System.assertEquals(null, updatedContract.SBQQ__RenewalOpportunity__c, 'Renewal opportunity should not be linked to a renewed contract');
        Test.stopTest();
    }

    @IsTest
    static void fireValidationRuleWhenRenewedContractIsLinkedAlreadyTest() {
        Opportunity existingOpp = [SELECT Id FROM Opportunity LIMIT 1];
        Account existingAcc = [SELECT Id FROM Account LIMIT 1];
        Contract existingCon = [SELECT Id FROM Contract LIMIT 1];

        existingOpp.SBQQ__RenewedContract__c = existingCon.Id;
        existingOpp.Type = 'Renegotiation';
        update existingOpp;

        List<Opportunity> newOpp = TestDataUtil.createNewOpportunity(1);
        for(Opportunity opp : newOpp){
            opp.AccountId = existingAcc.Id;
            opp.Duration__c = 12;
            opp.SBQQ__RenewedContract__c = existingCon.Id;
        }

        try {
            Test.startTest();
            insert newOpp;
            Test.stopTest();
        } catch (DmlException dmlException) {
            System.assertEquals(true, dmlException.getMessage().contains('This contract has already been related to a renewal opportunity'),'An unexpected error message was returned');
        }
    }

    @IsTest
    static void updateContractToExpiredWhenRenegotiationOppIsClosedWonTest() {
        Opportunity existingOpp = [SELECT Id FROM Opportunity LIMIT 1];
        Contract existingCon = [SELECT Id FROM Contract LIMIT 1];
        Account existingAcc = [SELECT Id FROM Account LIMIT 1];

        List<Contract> createContracts = TestDataUtil.createActiveContract(existingAcc.Id,'','IoT');

        existingOpp.SBQQ__RenewedContract__c = existingCon.Id;
        existingOpp.ContractId = createContracts[0].Id;
        existingOpp.Type = 'Renegotiation';
        update existingOpp;

        Test.startTest();
        existingOpp.StageName = 'Closed Won';
        update existingOpp;
        Contract updatedContract = [SELECT Status FROM Contract WHERE Id =: existingCon.Id];
        System.assertEquals('Expired', updatedContract.Status, 'Renewed contract should be Expired when related opportunity is Closed Won');
        Test.stopTest();
    }
}