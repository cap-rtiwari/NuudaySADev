/**************************************************************
Author: Abhilash P G
Date: 02 April 2020
Release: Super 9 - Sprint 6
Description: Controller class get all the Billing Account based on Search key in the custom lookup on Opp and ABS Plan..
**************************************************************/

public class BillingAccountLookupController {

   // Method to perform the SOSL on the searchkey from custom component and return all the Billing Account associated.
     @AuraEnabled(cacheable = true)
    public static List<Billing_Account__c> fetchBillingAccounts(String searchKey, String parentId, String filterCriteria){
        List<Billing_Account__c> firstbillingAccList = new List<Billing_Account__c>();
        List<Billing_Account__c> baList = new List<Billing_Account__c>();
        // Get the Account information from the Opportunity or Customer agreement id attached to parent Id.
        Id accId ;
    if(!String.isBlank(parentId)) {
        if(parentId.substring(0,3) == '006'){
            List<Opportunity> oppList = [Select Id,AccountId from Opportunity where Id = :parentId LIMIT 1];
            accId = oppList[0].AccountId;            
        }else{
            List<ABSPlan_Product__c> caList = [Select Id,Account__c from ABSPlan_Product__c where Id = :parentId LIMIT 1];
            accId = caList[0].Account__c;
        }
    }
    
        // Perform SOSL on the searchkey.
        if(searchKey != null && searchKey != ''){
            String searchKeyword = searchKey + '*';
            String returningQuery = 'Billing_Account__c ( BAN_Id__c,BAN_Name__c,EAN__c,Email__c,Billing_Circuit__c,EDI_Address_Ref__c,Concerning__c,Manual_Address__c,Method__c WHERE Is_Inactive__c = false )';
            String query = 'FIND :searchKeyword IN ALL FIELDS RETURNING '+returningQuery+' LIMIT 100';
            
            List<List<sObject>> sobjectList = Search.query(Query);
                        
            firstbillingAccList = ((List<Billing_Account__c>)sobjectList[0]);
            List<Billing_Account__c> filteredBaList = new List<Billing_Account__c>();
            if(filterCriteria == 'all'){
                baList.addAll(firstbillingAccList); 
            }else{
                if(filterCriteria == 'withinAccount'){
                    filteredBaList = getAccountsList(false,accId);
                }else if(filterCriteria == 'withinAssoAccount'){
                    filteredBaList = getAccountsList(true,accId);
                }
                Set<Id> baIdsList = new Set<Id>();
                for(Billing_Account__c ba :filteredBaList){
                    baIdsList.add(ba.Id);
                }
                for(Billing_Account__c ba :firstbillingAccList){
                    if(baIdsList.contains(ba.Id)){
                        baList.add(ba);
                    }
                }            
            }  
        }else if (filterCriteria == 'withinAccount' || filterCriteria == 'withinAssoAccount'){            
            if(filterCriteria == 'withinAccount'){
                baList = getAccountsList(false,accId);     
            }else if(filterCriteria == 'withinAssoAccount'){
                baList = getAccountsList(true,accId);
            }
        
        } else if(filterCriteria == 'all'){
            baList = [Select Id,BAN_id__c, BAN_Name__c, Billing_Circuit__c, Concerning__c, EAN__c,
                      EDI_Address_Ref__c, Manual_Address__c, Method__c, Payment_Term__c, Email__c 
                      from Billing_Account__c WHERE Is_Inactive__c = false  LIMIT 100];
        }
        return baList;
             
    }
    // Method to get the Billing Accounts associated to the Account id. 
    // If isHierarchy is true, then get the Billing account associated to all Accounts in the Hierarchy.
    public static List<Billing_Account__c> getAccountsList(Boolean isHierarchy,Id accountId){
        List<Billing_Account__c> billingAccList = new List<Billing_Account__c>();
        // Check on the Hierarchy
        if(isHierarchy){
             List<Account> accselected =[Select Id,UltimateMotherKIS__c from Account where Id =:accountId LIMIT 1];
             List<Account> allAccList = [Select Id from Account where UltimateMotherKIS__c =:accselected[0].UltimateMotherKIS__c];
                
             billingAccList = [Select Id,BAN_id__c, BAN_Name__c, Billing_Circuit__c, Concerning__c, EAN__c,
                      			EDI_Address_Ref__c, Manual_Address__c, Method__c, Payment_Term__c, Email__c 
                      			from Billing_Account__c where Salesforce_Account__c IN :allAccList AND Is_Inactive__c = false LIMIT 100];
        }else{
             billingAccList = [Select Id,BAN_id__c, BAN_Name__c, Billing_Circuit__c, Concerning__c, EAN__c,
                      			EDI_Address_Ref__c, Manual_Address__c, Method__c, Payment_Term__c, Email__c 
                      			from Billing_Account__c where Salesforce_Account__c = :accountId AND Is_Inactive__c = false LIMIT 100];     
        }
        return billingAccList;
    }
    
    // Method to get the Billing Account associated with the parent record that needs to be removed.
    @AuraEnabled
    public static String getBillingAccountToBeRemoved(String parentId){
        String banId;
        if(parentId != null && parentId != '' && parentId.substring(0,3) == '006'){
            Opportunity opp = [Select Id,Billing_Account__c,Billing_Account__r.BAN_id__c from Opportunity where Id =:Id.valueOf(parentId)];
        	banId = opp.Billing_Account__r.BAN_id__c;
        }else{
            ABSplan_Product__c absplan = [Select Id,Billing_Account_Lookup__c,Billing_Account_Lookup__r.BAN_id__c 
                                         from ABSplan_Product__c where Id =:Id.valueOf(parentId)];
            banId = absplan.Billing_Account_Lookup__r.BAN_id__c;
        }
        return banId;
    }
    
    
    //Method to save the Opportunity and ABS Plan record with the Billing account Id selected in the custom lookup component.
    @AuraEnabled
    public static String associateBillingAccount(String billingAccSelected, String parentId){
        String transactionMessage = 'Success';
        if(parentId != null && parentId != '' && parentId.substring(0,3) == '006'){
            Opportunity opp = new Opportunity();
            opp.Id = Id.valueOf(parentId);
            if(billingAccSelected != '' && billingAccSelected != null){
            	opp.Billing_Account__c = Id.valueOf(billingAccSelected);
            }else{
                opp.Billing_Account__c = null;
            }
            try{
            	update opp;
            }catch(Exception e){
                transactionMessage = e.getMessage();
            }
        }else{
            ABSplan_Product__c absplan = new ABSplan_Product__c();
            absplan.Id = Id.valueOf(parentId);
            if(billingAccSelected != '' && billingAccSelected != null){
                absplan.Billing_Account_Lookup__c = Id.valueOf(billingAccSelected);
            }else{
                absplan.Billing_Account_Lookup__c = null;
            }
 			try{
            	update absplan;
            }catch(Exception e){
                transactionMessage = e.getMessage();
            }
        }
        
        return transactionMessage;
        
    }
        
}