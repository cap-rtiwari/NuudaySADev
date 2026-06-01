/*********************************************************************************************************************
* Author    		: Abhilash P G
* Date      		: 20th of April, 2021
* Description       : Trigger handler class of Minimum spend commitment object.
**********************************************************************************************************************/
public class MinimumSpendCommitmentTriggerHandler extends TriggerHandler{
    
    // The variables of the records in the trigger context
    private Map<Id, Minimum_Spend_Commitment__c>  oldMap;
    private Map<Id, Minimum_Spend_Commitment__c>  newMap; 
    private List<Minimum_Spend_Commitment__c> newList;
    
    // In the constructor you populate the variables with the records
    public MinimumSpendCommitmentTriggerHandler() {
        this.oldMap = (Map<Id, Minimum_Spend_Commitment__c>) Trigger.oldMap;
        this.newMap = (Map<Id, Minimum_Spend_Commitment__c>) Trigger.newMap;
        this.newList = (List<Minimum_Spend_Commitment__c>) Trigger.new;
    }
   	
    public override void beforeInsert() {
        checkProductGroupsOnMSC(newList);
    }
    
    public override void beforeUpdate() {
        checkProductGroupsOnMSC(newList);
    }
    
    public override void afterInsert() {
        updateMSCExcludedOnContract(newList);
    }
    
    // Method to check if the Product groups selected in the MSC is same as that of the one present in Contract.
    public static void checkProductGroupsOnMSC(List<Minimum_Spend_Commitment__c> newList){
        List<Id> contractIds = new List<Id>();
        Map<String,Set<String>> mscProductGroupMap = new Map<String,Set<String>>();
        // get the product groups selected in minimum spend commitment record and store it in a set of String.
        for(Minimum_Spend_Commitment__c msc :newList){
            Set<String> mscSet = new Set<String>();
            if(msc.Product_Group__c.indexOf(';') != -1){
                mscSet.addAll(msc.Product_Group__c.split(';'));
            }else{
                mscSet.addAll(new Set<String>{msc.Product_Group__c});
            }
            mscProductGroupMap.put(msc.Name,mscSet);
            contractIds.add(msc.Contract__c);
        }
        Map<Id,Set<String>> contractProductGroupMap = new Map<Id,Set<String>>();
        // get the contract record associated to the MSC record.
        Map<Id,Contract> contractMap = new Map<Id,Contract>([Select Id,Product_Groups__c from Contract
                                                            Where Id IN :contractIds]);
        // Get the product group selected in the contract record.
        for(Contract cont :contractMap.values()){
			Set<String> contractProductsSet = new Set<String>();
            if(cont.Product_Groups__c.indexOf(';') != -1){
                contractProductsSet.addAll(cont.Product_Groups__c.split(';'));
            }else{
                contractProductsSet.addAll(new Set<String>{cont.Product_Groups__c});
            }
            
            contractProductGroupMap.put(cont.Id,contractProductsSet);            
        }
        // Now compare the values of product group in MSC record with the product group in Contract.
        // If it doesnt match, throw the error.
        for(Minimum_Spend_Commitment__c msc :newList){
            system.debug(contractProductGroupMap.get(msc.Contract__c));
            system.debug(mscProductGroupMap.get(msc.Name));
            if(!contractProductGroupMap.get(msc.Contract__c).containsAll(mscProductGroupMap.get(msc.Name))){
                msc.addError(Label.ContractMSCProductGroupError);
            }
        }
               
    }
    
    // Method to uncheck the field MSC excluded on Contract when a minimum spend commitment record is created
    // and MSC excluded is checked before.
    public static void updateMSCExcludedOnContract(List<Minimum_Spend_Commitment__c> newList){
        List<Id> contractIds = new List<Id>();
        for(Minimum_Spend_Commitment__c msc :newList){
            contractIds.add(msc.Contract__c);
        }
        // get the contract record associated to MSC record.
        Map<Id,Contract> contractMap = new Map<Id,Contract>([Select Id,MSC_Excluded__c from Contract
                                                            Where Id IN :contractIds]);
        
        // If the Contract record has the MSC_Excluded checkbox checked, then uncheck it after the creation of MSC record.
        List<Contract> contractList = new List<Contract>();
        for(Minimum_Spend_Commitment__c msc :newList){
            if(contractMap.get(msc.Contract__c).MSC_Excluded__c){
                contractList.add(contractMap.get(msc.Contract__c));
            }
        }
        if(contractList.size() > 0){
            for(Contract cont :contractList){
                cont.MSC_Excluded__c = false;
            }
        }
        UtilityController.updateSObjectRecords(contractList,'Minimum Spend Commitment Process',false); 
    }
    
 
}