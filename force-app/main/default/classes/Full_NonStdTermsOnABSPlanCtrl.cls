/**
* @File Name          : Full_NonStdTermsOnABSPlanCtrl.cls
* @Description        : 
* @Author             : Srinath Vallab - Accenture
* @Group              : 
* @Last Modified By   : ChangeMeIn@UserSettingsUnder.SFDoc
* @Last Modified On   : 9.3.2020 13.44.52
* @Modification Log   : 
* Ver       Date            Author              Modification
* 1.0      8/8/2019        Uday Kmar           Added active - inactive logic
* 2.0      12/13/2019      Srinath Vallab      Added Other Non Standard Terms column
**/

public with sharing class Full_NonStdTermsOnABSPlanCtrl {
    //Method to fetch list of all non standard terms under the given account. This list will be used to display as a table on product overview page.
    @AuraEnabled(cacheable=true)
    public static list<NonstandardWrapperClass> getNonStdTerms(String accountId,String absPlanId) {
        
        list<ABSPlan_product__c> currentABSPlan = [SELECT Id,RecordType.developername 
                                                   FROM ABSPlan_product__c
                                                   WHERE Id =:absPlanId];
        
        //Fetching the configuration from custom metadata: To show only those non standard terms which are related to given record type of customer agreement.
        list<Non_Standard_Terms_Product__mdt> relavantProductsMDT = [SELECT RecordTypeOfCustomerAgreement__c,Business_Connections__c, DeveloperName, Employee_Concepts_Broadband__c, Employee_Concepts_Mobile__c, Home_Office_Connections__c, Id, Indoor_Mobile_Coverage_VIP_Sites__c, IoT__c, Landline_Telephony__c, Mobile_Broadband__c, Mobile_Phones__c, Mobile_Telephony__c,Security_Solutions__c, Unified_Communications__c 
                                                                     FROM Non_Standard_Terms_Product__mdt
                                                                     WHERE RecordTypeOfCustomerAgreement__c = :currentABSPlan[0].RecordType.developername];
        if(relavantProductsMDT == null || relavantProductsMDT.isEmpty()){
            //Returning empty list
            return new list<NonstandardWrapperClass>();
        }
        Set<String> applicableProducts = getApplicableProducts(relavantProductsMDT[0]);
        
        list<AccountContractTermInfo__c> NSTermsList= [SELECT Name,Id,IsActive__c, Cancellation_term__c,Commitment_term__c,Payment_term__c , toLabel(Contract_term_info_Master_Detail__r.Product_Group__c)
                                                       FROM AccountContractTermInfo__c
                                                       WHERE Account_Master_Detail__c=:accountId AND IsAssociatedInHierarchy__c = true 
                                                       AND Product_Group__c IN :applicableProducts
                                                       AND IsActive__c = true
                                                       AND Contract_term_info_Master_Detail__r.Contract__r.Framework_Agreement__c != null
                                                       ORDER BY CreatedDate DESC];
        System.debug(NSTermsList.size());
        //Fetching only applicable non standard terms of the given account.
        for(AccountContractTermInfo__c ac:  [SELECT Name,Id,IsActive__c, Cancellation_term__c,Commitment_term__c,Payment_term__c , toLabel(Contract_term_info_Master_Detail__r.Product_Group__c)
                                                       FROM AccountContractTermInfo__c
                                                       WHERE Account_Master_Detail__c=:accountId AND IsAssociatedInHierarchy__c = true 
                                                       AND Product_Group__c IN :applicableProducts
                                                       AND IsActive__c = true
                                             ORDER BY CreatedDate DESC]){
                                               NSTermsList.add(ac);
                                             }
        
System.debug(NSTermsList.size());
        
        Map<String, NonstandardWrapperClass> prodMap = new map<String, NonstandardWrapperClass>();
        
        
        if(NSTermsList != null && !NSTermsList.isEmpty()){
            
            for(AccountContractTermInfo__c NST:NSTermsList){
                
                NonstandardWrapperClass tempWrap =new NonstandardWrapperClass();
                //Filtering the latest NON Standard terms
                if(!prodMap.containskey(NST.Contract_term_info_Master_Detail__r.Product_Group__c) ){ //&& applicableProducts.contains(NST.Product_Group__c)
                    tempWrap.ProductGroupName = NST.Contract_term_info_Master_Detail__r.Product_Group__c;
                    tempWrap.CancellationTerm = NST.Cancellation_term__c;
                    tempWrap.CommitmentTerm = NST.Commitment_term__c;
                    tempWrap.PaymentTerm = NST.Payment_term__c;
                    prodMap.put(NST.Contract_term_info_Master_Detail__r.Product_Group__c,tempWrap);
                }
                //system.debug('prodMap::::'+prodMap.values());
            }
            return prodMap.values();
        }else{
            return new list<NonstandardWrapperClass>();
        }
    }
    
    //Method to create a set of applicable product group names based on the custom metadata
    public static Set<String> getApplicableProducts(sObject relavantProductsMDT){
        Set<String> applicableProducts = new Set<String>();
        //Getting fields of the custom metadata 
        Map<String, Schema.SObjectField> fieldMap  = Schema.getGlobalDescribe().get('Non_Standard_Terms_Product__mdt').getDescribe().fields.getMap();
        //Filtering the applicable product groups based on the configuration of the fields in the custom metadata
        for (String fieldName: fieldMap.keySet()) {
            System.debug('##Field API Name='+fieldName);// list of all field API name
            Schema.DescribeFieldResult dfr = fieldMap.get(fieldName).getDescribe();
            if(dfr.getName().endsWith('__c') && relavantProductsMDT.get(dfr.getName()) instanceof Boolean &&  (Boolean)relavantProductsMDT.get(dfr.getName())){   //relavantProductsMDT.containsKey(dfr.getName()) &&
                applicableProducts.add(dfr.getLabel());
            }
        }
        system.debug('applicableProducts:::'+applicableProducts);
        return applicableProducts;
    }
    
    
    @AuraEnabled(cacheable=true)
    public static List<NonstandardWrapperClass> getAllNonStdTerms(String accountId) {
        
        Map<Id,AccountContractTermInfo__c> AccountContractTermInfosMap = new Map<Id,AccountContractTermInfo__c>();
        Map<Id,Opportunity> OpportunitiesMap = new Map<Id,Opportunity>();
        List<NonstandardWrapperClass> nonstandardWrapperList = new List<NonstandardWrapperClass>();
        Set<String> productSet = new Set<String>();
        
        
        list<AccountContractTermInfo__c> NSTermsList= [SELECT Name,Id,IsActive__c,Account_Master_Detail__c, Cancellation_term__c,Commitment_term__c,Payment_term__c,Contract_term_info_Master_Detail__r.Contract__c,toLabel(Contract_term_info_Master_Detail__r.Product_Group__c),IsAssociatedInHierarchy__c,
                                                       Contract_term_info_Master_Detail__r.Immediate_Credit__c,  Contract_term_info_Master_Detail__r.RTILBA__c, Contract_term_info_Master_Detail__r.Exemption_from_using_SE__c, Contract_term_info_Master_Detail__r.Whitelisted_Customers__c,
                                                       Contract_term_info_Master_Detail__r.Wait_Listed__c, Contract_term_info_Master_Detail__r.Exemption_for_specific_fees__c,Contract_term_info_Master_Detail__r.Other_Non_Standard_Term__c,Contract_term_info_Master_Detail__r.Contract__r.SourceOpportunity__c, Customer_First_Approval__c
                                                       FROM AccountContractTermInfo__c
                                                       WHERE Account_Master_Detail__c=:accountId AND IsAssociatedInHierarchy__c = true
                                                       AND  Contract_term_info_Master_Detail__r.Contract__r.Framework_Agreement__c != null
                                                       ORDER BY CreatedDate DESC];
        
        for(AccountContractTermInfo__c act : [SELECT Name,Id,IsActive__c,Account_Master_Detail__c, Cancellation_term__c,Commitment_term__c,Payment_term__c,Contract_term_info_Master_Detail__r.Contract__c,toLabel(Contract_term_info_Master_Detail__r.Product_Group__c),IsAssociatedInHierarchy__c,
                                                       Contract_term_info_Master_Detail__r.Immediate_Credit__c,  Contract_term_info_Master_Detail__r.RTILBA__c, Contract_term_info_Master_Detail__r.Exemption_from_using_SE__c, Contract_term_info_Master_Detail__r.Whitelisted_Customers__c,
                                                       Contract_term_info_Master_Detail__r.Wait_Listed__c, Contract_term_info_Master_Detail__r.Exemption_for_specific_fees__c,Contract_term_info_Master_Detail__r.Other_Non_Standard_Term__c,Contract_term_info_Master_Detail__r.Contract__r.SourceOpportunity__c, Customer_First_Approval__c
                                                       FROM AccountContractTermInfo__c
                                                       WHERE Account_Master_Detail__c=:accountId AND IsAssociatedInHierarchy__c = true
                                                       AND  Contract_term_info_Master_Detail__r.Contract__r.Framework_Agreement__c = null
                                                       ORDER BY CreatedDate DESC]){
                                                
            NSTermsList.add(act);
        }
        system.debug('NSTermsList:::'+NSTermsList);
        list<AccountContractTermInfo__c> finalNSTermsList = new list<AccountContractTermInfo__c>();
        //Grouping the result to store only one NST per product.
        for(AccountContractTermInfo__c NST:NSTermsList){
            AccountContractTermInfosMap.put(NST.Contract_term_info_Master_Detail__r.Contract__c,NST);
            system.debug('Contract_term_info_Master_Detail__r.Contract__c' + NST.Contract_term_info_Master_Detail__r.Contract__c);
            finalNSTermsList.add(NST);
        }
        
        system.debug('AccountContractTermInfosMap' + AccountContractTermInfosMap);
        
        for(Opportunity Opp: [Select Id,Opportunity_Number__c,Name,ContractId FROM Opportunity 
                              WHERE ContractId IN: AccountContractTermInfosMap.KeySet()]){
                                  OpportunitiesMap.put(Opp.ContractId, Opp);
                              }
        
        //Grouping the result to store only one NST per product.
        for(AccountContractTermInfo__c NST:finalNSTermsList){
            
            NonstandardWrapperClass obj = new NonstandardWrapperClass();
            obj.ProductGroupName = NST.Contract_term_info_Master_Detail__r.Product_Group__c;
            obj.Name = NST.Name;
            
            obj.PaymentTerm = String.isNotBlank(String.valueOf(NST.Payment_term__c)) ? String.valueOf(NST.Payment_term__c) : '';
            obj.CommitmentTerm = String.isNotBlank(String.valueOf(NST.Commitment_term__c)) ? String.valueOf(NST.Commitment_term__c) : '';
            obj.CancellationTerm = String.isNotBlank(String.valueOf(NST.Cancellation_term__c)) ? String.valueOf(NST.Cancellation_term__c) : '';
            obj.isActive = NST.IsActive__c ? Dictionary.TRUE_VALUE : '';
            
            
            if((NST.Contract_term_info_Master_Detail__r.Contract__c!= Null ) &&  OpportunitiesMap.containsKey(NST.Contract_term_info_Master_Detail__r.Contract__c)){
                obj.OpportunityId = (String) OpportunitiesMap.get(NST.Contract_term_info_Master_Detail__r.Contract__c).Id ;
                obj.OpportunityName = OpportunitiesMap.get(NST.Contract_term_info_Master_Detail__r.Contract__c).Opportunity_Number__c;
            }	
            
            if(obj.OpportunityId == null){
                obj.OpportunityId = ''; 
            }
            
            if(obj.OpportunityName == null || obj.OpportunityName == '' ){
                obj.OpportunityName= Label.No_opportunity_found_for_Terms;
            }
            
            //Non standard sign off customer care fields
            obj.Immediate_Credit = NST.Contract_term_info_Master_Detail__r.Immediate_Credit__c ? Dictionary.TRUE_VALUE : '';
            obj.RTILBA = NST.Contract_term_info_Master_Detail__r.RTILBA__c ? Dictionary.TRUE_VALUE : '';
            obj.Exemption_from_using_SE = NST.Contract_term_info_Master_Detail__r.Exemption_from_using_SE__c ? Dictionary.TRUE_VALUE : '';
            obj.Whitelisted_Customers = NST.Contract_term_info_Master_Detail__r.Whitelisted_Customers__c ? Dictionary.TRUE_VALUE : '';
            obj.Wait_Listed = NST.Contract_term_info_Master_Detail__r.Wait_Listed__c ? Dictionary.TRUE_VALUE : '';
            obj.Exemption_for_specific_fees = NST.Contract_term_info_Master_Detail__r.Exemption_for_specific_fees__c ? Dictionary.TRUE_VALUE : '';
            obj.Other_Non_Standard_Term = NST.Contract_term_info_Master_Detail__r.Other_Non_Standard_Term__c == 'true'? Dictionary.TRUE_VALUE : '';
            obj.CustomerFirstApproval = NST.Customer_First_Approval__c== true ? Dictionary.TRUE_VALUE : '';
            
            
            nonstandardWrapperList.add(obj);
        }
        return nonstandardWrapperList;
    }
    
    @AuraEnabled(cacheable=true)
    public static list<NonstandardWrapperClass> getAllNonStdTermsWrapper(String accountId) {
        
        List<NonstandardWrapperClass> nonstandardList = new List<NonstandardWrapperClass>(getAllNonStdTerms(accountId));
        system.debug('nonstandardList All' + nonstandardList);
        return nonstandardList;
    }
    
    public class NonstandardWrapperClass{
        
        @AuraEnabled
        public String ProductGroupName{get;set;}
        @AuraEnabled
        public String Name{get;set;}
        @AuraEnabled
        public String PaymentTerm{get;set; }
        @AuraEnabled
        public String CommitmentTerm{get;set;}
        @AuraEnabled
        public String CancellationTerm{get;set;}
        @AuraEnabled
        public String isActive{get;set;}
        @AuraEnabled
        public String Immediate_Credit{get;set;}
        @AuraEnabled
        public String RTILBA{get;set;}
        @AuraEnabled
        public String Exemption_from_using_SE{get;set;}
        @AuraEnabled
        public String Whitelisted_Customers{get;set;}
        @AuraEnabled
        public String Wait_Listed{get;set;}
        @AuraEnabled
        public String Exemption_for_specific_fees{get;set;}
        @AuraEnabled
        public String Other_Non_Standard_Term{get;set;}
        @AuraEnabled
        public String OpportunityId{get;set;}
        @AuraEnabled
        public String OpportunityName{get;set;}
        @AuraEnabled
        public String CustomerFirstApproval{get;set;}
        
    }
    
}