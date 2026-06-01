/*
 * Description: Apex Class used as a controller on callUpdateContractStatusFlowLC 
 * lightning component which was developed for user story SFT-4839
 * countContactUnderAccount: Count number of contracts under Account - SFT-7773
 */
public without sharing class ContractStatusUpdate {
    
	@AuraEnabled
    public static Integer countContactUnderAccount(String recordId){

        Integer countContracts = 0;
        try{
            Opportunity accountFromOpportunity = [SELECT Id, Account.Id FROM Opportunity WHERE Id =:recordId LIMIT 1];
            List<Contract> contractsFromAccount = [SELECT Id FROM Contract WHERE AccountId =: accountFromOpportunity.Account.Id AND (Status = 'Active' OR Status = 'Auto Expired' OR Status = 'Draft')];
            countContracts = contractsFromAccount.size();
        } catch(Exception e) {
            System.debug('Exception occurred: ' + e.getMessage());
        }

        return countContracts;

    }
    
    @AuraEnabled
    public static String setIsReminderVisible(String recordId){
		Contract contractRecord = [SELECT Id, Name, ReviewContractsModalVisible__c FROM Contract WHERE SBQQ__Opportunity__r.Id =: recordId LIMIT 1];
        if (contractRecord != null) {
            contractRecord.ReviewContractsModalVisible__c = false;
        }
        update contractRecord;
        return contractRecord.Id;
    }

}