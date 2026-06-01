/*
*	Author	:Abhilash P G
*	Date	:10/Dec/2021
*	Purpose	:SFT-5598 - Class to create a contract record after the quote is fully signed.
*   Update: SFT-8169 - David Wiklund 03-06-2024 - Do not create contract for Fiber ([C])
*
*/
public with sharing class CreateContractFromSignedQuote {

    @InvocableMethod(Label='Create Contract From Quote')
    public static void createContractFromQuote(List<Id> quoteIds) {
        List<SBQQ__Quote__c> quoteListAfterSecurityCheck=getQuoteRecordInfo(quoteIds);
        Id operatorRecTypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Contract','Operator_Contract_Type');

        if(!quoteListAfterSecurityCheck.isEmpty()){
            List<Contract> contractList=new List<Contract>();
            for(SBQQ__Quote__c qu:quoteListAfterSecurityCheck){
                if(qu.Parent_Products__c == '[C]') continue;
                Contract con = new Contract();
                con.Name = qu.Proposed_Contract_Name__c;
                con.Product_Groups__c=qu.Product_Groups__c;
                con.Main_Contract__c = 'Yes';
                con.Status= 'Draft';
                con.AccountId = qu.SBQQ__Account__c;
                con.SubType__c = 'Standard Proposal';
                con.StartDate = qu.Contract_Startdate__c;
                con.ContractTerm = Integer.valueOf(qu.SBQQ__SubscriptionTerm__c);
                con.Extension_Option__c = '36';
                con.Total_Contract_Value__c = qu.SBQQ__NetAmount__c;
                con.CompanySignedId = qu.SBQQ__SalesRep__c;
                con.CustomerSignedId = qu.Customer_Signer__c;
                con.RecordTypeId = operatorRecTypeId;
                con.SourceOpportunity__c = qu.SBQQ__Opportunity2__r.Opportunity_Number__c;
                con.SBQQ__Opportunity__c = qu.SBQQ__Opportunity2__c;
                con.SBQQ__Quote__c=qu.Id;
                con.ReviewContractsModalVisible__c = true;

                List<Contract> myContract = [SELECT Id, AutoeneratedBy__c FROM Contract WHERE SBQQ__Quote__c =: qu.Id LIMIT 1];

                if(myContract.isEmpty() && qu.MSProductQuote__c== false){
                    con.AutoeneratedBy__c = 'QuoteAutomation';
                    contractList.add(con);
                }
                else {
                    // Contract has already been generated
                }
            }
            if(!contractList.isEmpty()){
                insert Security.stripInaccessible(AccessType.CREATABLE,contractList).getRecords();
            }
        }
    }

    private static List<SBQQ__Quote__c> getQuoteRecordInfo(List<Id> quoteIdList){
        return Security.stripInaccessible(AccessType.READABLE,[SELECT Id,Name,MSProductQuote__c, SBQQ__SubscriptionTerm__c,SBQQ__Account__c, Contract_Startdate__c,SBQQ__NetAmount__c,
                Primary_Contact__c, SBQQ__SalesRep__c,SBQQ__Opportunity2__r.Opportunity_Number__c, SBQQ__Opportunity2__c,
                Proposed_Contract_Name__c,Product_Groups__c,Customer_Signer__c, Parent_Products__c
        FROM SBQQ__Quote__c WHERE Id = :quoteIdList]).getRecords();
    }
}