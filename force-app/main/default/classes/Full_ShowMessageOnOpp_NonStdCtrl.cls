/*
*    @author Srinath Vallab - Accenture
*    @Date    13/11/2019
*    @Purpose Controller for full_ShowMessageOnOpp_NonStd. This class serves a method getMessageOnOpp which verifies if there are approved non standard terms.
*/ 
public with sharing class Full_ShowMessageOnOpp_NonStdCtrl {

    //Method to fetch list of all non standard terms under the given account. This list will be used to display as a table on product overview page.
    @AuraEnabled(cacheable=true)
    public static Boolean getMessageOnOpp(String oppId) {
        
        for(Case c: [SELECT Id,General_Salesforce_Terms_Update__c  
                    FROM Case 
                    WHERE Opportunity__c =:oppId
                    AND Opportunity__r.IsClosed !=true
                    AND General_Salesforce_Terms_Update__c = 'Yes'
                    AND ((recordtype.DeveloperName = 'Bid_Intelligence_Handling' AND Working_Area__c = 'Pricing')
                        OR (recordtype.DeveloperName = 'SignOff_Customer_Care'))]){
            return true;
                    
        }
        
        for(Finance_Sign_off__c f: [SELECT Id,RecordType.developername 
                                    FROM Finance_Sign_off__c 
                                    WHERE Opportunity__c =:oppId 
                                    AND Opportunity__r.IsClosed !=true
                                        AND RecordType.developername= 'Payment_Terms_Approval'
                                        AND Status__c = 'Approved']){
                                            return true;
        }
        
        
        for(Opportunity Opp: [SELECT ContractId,Contract.Framework_Agreement__c,Contract.Status FROM Opportunity WHERE Id =:oppId AND StageName NOT IN ('Closed Won','Closed Lost','Order Processed')]){
            
            if(Opp.Contract.Framework_Agreement__c != null && Opp.Contract.Status == 'Active'){
                return true;
            }
        }
        
        return false;
    }
    
    @AuraEnabled(cacheable=true)
    public static String getContractInfoOnOpp(String oppId) {
        
        
        Id ContractId = [SELECT ContractId 
                         FROM Opportunity 
                         WHERE Id =:oppId ].ContractId;
       
        return ContractId;
    }
    
}