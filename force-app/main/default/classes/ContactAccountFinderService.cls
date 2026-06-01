/***************************************************************************************************************
* Author     : Chaitali Mistry
* Date       : 01 April, 2025
* Purpose    : This class is explicitly used for finding Account and Contact on Lead based on Web_CVR and Email fields
               on Leads..
* Test Class : LeadMappingServiceTest..
* Modification Logs :
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------

***************************** *****************************************************************************************/
public with sharing class ContactAccountFinderService {
    
    /*********************************************************************************************************
     *   Method    : passLead
     *   Purpose   : Iterate new leads and check if any Account and Contact exist based on given Web CVR and Email on Lead
     *   @param newLeads - List of new leads.
     *   @return validatedContactMap - Map of <String, Contact> as (CVR_Email, Contact)
************************************************************************************************************/
    public static Map<String, Contact> passLeads(List<Lead> newLeads) {
        Map<String, Contact> cvrEmailMap = new Map<String, Contact>();

        // Step 1: Extract CVRs & Emails from Leads
        Set<String> cvrSet = new Set<String>();
        Set<String> emailSet = new Set<String>();
        Map<String, String> leadCVREmailMap = new Map<String, String>(); // Stores valid CVR-Email combinations from leads

        for (Lead l : newLeads) {
            if (String.isNotBlank(l.Web_CVR__c) && String.isNotBlank(l.Email)) {
                cvrSet.add(l.Web_CVR__c);
                String email;
                if(l.Email!=l.Web_Email__c && l.Web_Email__c!=null){
                    emailSet.add(l.Web_Email__c);
                    leadCVREmailMap.put(l.Web_CVR__c + '_' + l.Web_Email__c, l.Web_CVR__c);
                    emailSet.add(l.Email);
                    leadCVREmailMap.put(l.Web_CVR__c + '_' + l.Email, l.Web_CVR__c);
                }
                else if(l.Email!=null){
                    emailSet.add(l.Email);
                    leadCVREmailMap.put(l.Web_CVR__c + '_' + l.Email, l.Web_CVR__c);
                }
                //leadCVREmailMap.put(l.Web_CVR__c + '_' + l.Email, l.Web_CVR__c); // Store valid combinations
                System.debug('&%& passLeads leadCVREmailMap put :'+l.Web_CVR__c + '_' + l.Email+','+ l.Web_CVR__c);
            }
        }

        if (cvrSet.isEmpty() || emailSet.isEmpty()) {
            return cvrEmailMap; // Return empty if no valid leads
        }

        // Step 2: Query Accounts matching CVRs
        Map<Id, String> accountIdToCvrMap = new Map<Id, String>();
        getAccountIdToCvrMap(cvrSet,accountIdToCvrMap); // AccountId -> CVR mapping
        

        if (accountIdToCvrMap.isEmpty()) {
            return cvrEmailMap; // No matching Accounts
        }

        // Step 3: Query Contacts that belong to the matching Accounts and Emails
        Map<String, Contact> validatedContactsMap = getValidContactsMap(emailSet,accountIdToCvrMap,leadCVREmailMap); // Stores only valid contacts
        return validatedContactsMap;
    }
    
    
/*********************************************************************************************************
     *   Method    : getAccountIdToCvrMap
     *   Purpose   : To get account information for the Web CVR's passed on Leads
     *   @param cvrSet - Set of CVR.
     *   @accountIdToCvrMap - Its an empty map of Map<Id, String>
     *   @return accountIdToCvrMap - Map of Map<Id, String>as (AccountId, Account.CVR__c)
************************************************************************************************************/
    public static Map<Id, String> getAccountIdToCvrMap(Set<String> cvrSet,Map<Id, String> accountIdToCvrMap) {
        if (Schema.sObjectType.Account.isAccessible()) {
    for (Account acc : [SELECT Id, CVR__c FROM Account WHERE CVR__c IN :cvrSet]) {
            accountIdToCvrMap.put(acc.Id, acc.CVR__c);
        }
        }
        return accountIdToCvrMap;
    }
    
 
/*********************************************************************************************************
     *   Method    : getValidContactsMap
     *   Purpose   : Based on Email, find contact which are related to Supplied CVR. 
     *   @param emailSet - Set of emails on new leads.
     *   @accountIdToCvrMap - Map of AccountId and its CVR
     *   @leadCVREmailMap - Map of <String, String> as(WebCVR_Email,WebCVR)
     *   @return accountIdToCvrMap - Map of Map<Id, String>as (AccountId, Account.CVR)
************************************************************************************************************/
    
    public static Map<String, Contact> getValidContactsMap(Set<String> emailSet,Map<Id, String> accountIdToCvrMap, Map<String, String> leadCVREmailMap){
        Map<String, Contact> validContactsMap = new Map<String, Contact>();  
        if (Schema.sObjectType.Contact.isAccessible()) {
        for (Contact con : [
            SELECT Id, Email, AccountId, Account.CVR__c, Email_Opt_In__c, Inactive__c
            FROM Contact
            WHERE Email IN :emailSet AND AccountId IN :accountIdToCvrMap.keySet()
        ]) {
            String cvrEmailKey = accountIdToCvrMap.get(con.AccountId) + '_' + con.Email;
			 System.debug('&%& passLeads cvrEmailKey :'+cvrEmailKey);
            // Ensure the Contact's CVR-Email exists in Leads' CVR-Email list
            if (leadCVREmailMap.containsKey(cvrEmailKey)) {
                if (!validContactsMap.containsKey(cvrEmailKey) || !con.Inactive__c) {
                    
                    validContactsMap.put(cvrEmailKey, con); // Prioritize active contacts
                }
            }
        }
        }

        return validContactsMap;
    }
}