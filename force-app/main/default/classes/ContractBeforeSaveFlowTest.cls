/**
 * Created by pigulaks on 2022-05-20.
 */

@IsTest
private class ContractBeforeSaveFlowTest {
    @TestSetup
    static void makeData(){
        TestDataUtil.createAccountOpportunityAndContract();
    }

    @IsTest
    static void updateRenewalOpportunityOnContractTest() {
        Opportunity existingOpp = [SELECT Id FROM Opportunity LIMIT 1];
        Account existingAcc = [SELECT Id FROM Account LIMIT 1];
        Contract existingCon = [SELECT Id FROM Contract LIMIT 1];
        existingCon.SBQQ__RenewalOpportunity__c = existingOpp.Id;
        update existingCon;

        List<Opportunity> newOpp = TestDataUtil.createNewOpportunity(1);
        for(Opportunity opp : newOpp){
            opp.AccountId = existingAcc.Id;
            opp.Old_ACV_value__c = 1;
            opp.Duration__c = 12;
        }
        insert newOpp;

        Test.startTest();
        existingCon.SBQQ__RenewalOpportunity__c = newOpp[0].Id;
        update existingCon;
        Test.stopTest();
    }

    @IsTest
    static void fireValidationRuleWhenRenewalOpportunityLinkedAlreadyTest() {
        Opportunity existingOpp = [SELECT Id FROM Opportunity LIMIT 1];
        Account existingAcc = [SELECT Id FROM Account LIMIT 1];

        existingOpp.AccountId = existingAcc.Id;
        existingOpp.Old_ACV_value__c = 1;
        existingOpp.Duration__c = 12;
        existingOpp.SBQQ__RenewedContract__c = [SELECT Id FROM Contract LIMIT 1].Id;
        existingOpp.Type = 'Renegotiation';
        update existingOpp;

        List<Contract> createContracts = TestDataUtil.createActiveContract(existingAcc.Id,'','IoT');

        try {
            Test.startTest();
            for (Contract con : createContracts) {
                con.AccountId = existingAcc.Id;
                con.SBQQ__RenewalOpportunity__c = existingOpp.Id;
            }
            update createContracts;
            Test.stopTest();
        } catch (DmlException dmlException) {
            System.assertEquals(true, dmlException.getMessage().contains('This opportunity has already been related to the renewed contract'),'An unexpected error message was returned');
        }
    }
}