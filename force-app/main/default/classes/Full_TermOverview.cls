/**
 * @File Name          : Full_TermOverview.cls
 * @Description        : Get Non standard terms information for the Terms overview page
 * @Author             : Mads Dupont Heidemann
 * @Group              : 
 * @Last Modified By   : ChangeMeIn@UserSettingsUnder.SFDoc
 * @Last Modified On   : 17.3.2020 14.02.02
 * @Modification Log   : 
 * Ver       Date            Author      		    Modification
 * 1.0    9.3.2020   ChangeMeIn@UserSettingsUnder.SFDoc     Initial Version
**/
public with sharing class Full_TermOverview {
    
    @AuraEnabled(cacheable=true)
    public static Full_TermsOverviewWrapper getTermOverviewData(String nonStandardName) {


        list<AccountContractTermInfo__c>  customerFirst = [SELECT id, Account_Master_Detail__r.Name, Name, IsActive__c, Payment_term__c, Cancellation_term__c, Commitment_term__c, toLabel(Contract_term_info_Master_Detail__r.Product_Group__c) , Contract_term_info_Master_Detail__r.Exemption_for_specific_fees__c,
                                                    Contract_term_info_Master_Detail__r.Exemption_from_using_SE__c, Contract_term_info_Master_Detail__r.Immediate_Credit__c,Contract_term_info_Master_Detail__r.Contract__r.SourceOpportunity__c,
                                                    Contract_term_info_Master_Detail__r.Wait_Listed__c, Contract_term_info_Master_Detail__r.RTILBA__c, Contract_term_info_Master_Detail__r.Other__c,Contract_term_info_Master_Detail__r.Whitelisted_Customers__c, Contract_term_info_Master_Detail__r.Other_Non_Standard_Term__c 
                                                    FROM  AccountContractTermInfo__c WHERE Name =:nonStandardName];
        system.debug('customfirst: '+customerFirst);
        Full_TermOverview.Full_TermsOverviewWrapper termsWrapper = new Full_TermOverview.Full_TermsOverviewWrapper();
        if(customerFirst.size() > 0){
        	termsWrapper = populateTermsWrapper(customerFirst[0]);
        }
        system.debug('wrapper is :'+termsWrapper);
        return termsWrapper;
       
    }
    
     // Method to populate the Terms overview wrapper to display the Non standard terms overview fields.
    public static Full_TermOverview.Full_TermsOverviewWrapper populateTermsWrapper(AccountContractTermInfo__c actiRecord){
        Map<String,String> termsInfo = new Map<String,String>();
        Map<String,String> pricingInfo = new Map<String,String>();
        Map<String,String> financeInfo = new Map<String,String>();
        Map<String,Boolean> customerFirstInfo = new Map<String,Boolean>();
        Map<String,Boolean> isActiveInfo = new Map<String,Boolean>();
        Full_TermOverview.Full_TermsOverviewWrapper termWrap = new Full_TermOverview.Full_TermsOverviewWrapper();
        
        String actiObj ='AccountContractTermInfo__c';
        String ctiObj ='ContractTermInfo__c';
        String contractObj ='Contract';
		// To get the Label value of the sObject fields for Translation.
        Map<String, Schema.SObjectType> schemaMap = Schema.getGlobalDescribe();
        
        Schema.SObjectType actiSchema = schemaMap.get(actiObj);
        Map<String, Schema.SObjectField> actiFieldMap = actiSchema.getDescribe().fields.getMap();
        
        Schema.SObjectType ctiSchema = schemaMap.get(ctiObj);
        Map<String, Schema.SObjectField> ctiFieldMap = ctiSchema.getDescribe().fields.getMap();
        
        Schema.SObjectType contractSchema = schemaMap.get(contractObj);
        Map<String, Schema.SObjectField> contractFieldMap = contractSchema.getDescribe().fields.getMap();
		
        // Populate the Information section of Terms Overview.
        if(actiRecord.Contract_term_info_Master_Detail__r.Product_Group__c != null && actiRecord.Contract_term_info_Master_Detail__r.Product_Group__c != '' ){
        	termsInfo.put(ctiFieldMap.get('Product_Group__c').getDescribe().getLabel(),actiRecord.Contract_term_info_Master_Detail__r.Product_Group__c);
     	}
        if(actiRecord.Contract_term_info_Master_Detail__r.Contract__r.SourceOpportunity__c != null && actiRecord.Contract_term_info_Master_Detail__r.Contract__r.SourceOpportunity__c != '' ){
        	termsInfo.put(contractFieldMap.get('SourceOpportunity__c').getDescribe().getLabel(),actiRecord.Contract_term_info_Master_Detail__r.Contract__r.SourceOpportunity__c);
        }
        
       	if(actiRecord.Contract_term_info_Master_Detail__r.Other_Non_Standard_Term__c != null && actiRecord.Contract_term_info_Master_Detail__r.Other_Non_Standard_Term__c != ''){
        	termsInfo.put(ctiFieldMap.get('Other_Non_Standard_Term__c').getDescribe().getLabel(),actiRecord.Contract_term_info_Master_Detail__r.Other_Non_Standard_Term__c);
        }
      
       // Populate the Pricing section of Terms Overview.
        if(actiRecord.Cancellation_term__c != null && actiRecord.Cancellation_term__c != '' ){
			pricingInfo.put(actiFieldMap.get('Cancellation_term__c').getDescribe().getLabel(),actiRecord.Cancellation_term__c);		
        }
        if(actiRecord.Commitment_term__c != null && actiRecord.Commitment_term__c != '' ){
        	pricingInfo.put(actiFieldMap.get('Commitment_term__c').getDescribe().getLabel(),actiRecord.Commitment_term__c);		
        }
        
        // Populate the Financing section of Terms Overview.
        if(actiRecord.Payment_term__c != null && actiRecord.Payment_term__c != '' ){
        	 financeInfo.put(actiFieldMap.get('Payment_term__c').getDescribe().getLabel(),actiRecord.Payment_term__c);
        }
        
        // Populate the Customer first section of Terms Overview.
        if(actiRecord.Contract_term_info_Master_Detail__r.Immediate_Credit__c){
        	customerFirstInfo.put(ctiFieldMap.get('Immediate_Credit__c').getDescribe().getLabel(),actiRecord.Contract_term_info_Master_Detail__r.Immediate_Credit__c);
        }
        if(actiRecord.Contract_term_info_Master_Detail__r.Exemption_for_specific_fees__c){
        	customerFirstInfo.put(ctiFieldMap.get('Exemption_for_specific_fees__c').getDescribe().getLabel(),actiRecord.Contract_term_info_Master_Detail__r.Exemption_for_specific_fees__c);
        }
        if(actiRecord.Contract_term_info_Master_Detail__r.Exemption_from_using_SE__c){
            customerFirstInfo.put(ctiFieldMap.get('Exemption_from_using_SE__c').getDescribe().getLabel(),actiRecord.Contract_term_info_Master_Detail__r.Exemption_from_using_SE__c);
        }
        if(actiRecord.Contract_term_info_Master_Detail__r.Wait_Listed__c){
            customerFirstInfo.put(ctiFieldMap.get('Wait_Listed__c').getDescribe().getLabel(),actiRecord.Contract_term_info_Master_Detail__r.Wait_Listed__c);
        }
         if(actiRecord.Contract_term_info_Master_Detail__r.Whitelisted_Customers__c){
            customerFirstInfo.put(ctiFieldMap.get('Whitelisted_Customers__c').getDescribe().getLabel(),actiRecord.Contract_term_info_Master_Detail__r.Whitelisted_Customers__c);
        } 
        if(actiRecord.Contract_term_info_Master_Detail__r.RTILBA__c){
            customerFirstInfo.put(ctiFieldMap.get('RTILBA__c').getDescribe().getLabel(),actiRecord.Contract_term_info_Master_Detail__r.RTILBA__c);
        }
        if(actiRecord.Contract_term_info_Master_Detail__r.Other__c){
            customerFirstInfo.put(ctiFieldMap.get('Other__c').getDescribe().getLabel(),actiRecord.Contract_term_info_Master_Detail__r.Other__c);
        }
        // Populate the Non Std term Status value.
        if(actiRecord.IsActive__c){
            isActiveInfo.put(actiFieldMap.get('IsActive__c').getDescribe().getLabel(),actiRecord.IsActive__c);
        }
        if(actiRecord.Account_Master_Detail__r.Name != null && actiRecord.Account_Master_Detail__r.Name != ''){
            termWrap.accountName = actiRecord.Account_Master_Detail__r.Name;
        }
        termWrap.termsInfo = termsInfo;
        termWrap.pricingInfo = pricingInfo;
        termWrap.financeInfo = financeInfo;
        termWrap.customerFirstInfo = customerFirstInfo;
        termWrap.isActive = isActiveInfo;
        
      return termWrap;
    }
    
    // Wrapper class to provide the info for the Terms Overview page.
    public class Full_TermsOverviewWrapper {
  
        @AuraEnabled
        public Map<String,String> termsInfo{get;set;}
        @AuraEnabled
        public Map<String,String> pricingInfo{get;set;}
        @AuraEnabled
        public Map<String,String> financeInfo{get;set;}
        @AuraEnabled
        public Map<String,Boolean> customerFirstInfo{get;set;}
        @AuraEnabled
        public Map<String,Boolean> isActive{get;set;}
        @AuraEnabled
        public String accountName{get;set;}

	}


}