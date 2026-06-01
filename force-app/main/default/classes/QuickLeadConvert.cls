/**
 * Allows auto-conversion of Leads.
 * Developed by Robbert Dekker/Shravan Kumar Rachapalli
 * Based on https://github.com/nithesh1992/LightningLeadConversion
 * Created Date: 26-11-2018
* Modification Log : 
* ---------------------------------------------------------------------------------------
* Developer                     Date                Description
* -----------------------       -------------       ----------------
* Vishal Nayak                  15-11-2020          SFT-4302 
* Carsten Stage                 01-06-2022          SFT-4620 added ProcessTransaction handling several places  
* Marco Parisi                  27-04-2026          BSA-61 Populate Partner Account and Partner Responsible on Opportunities originated from Partner Leads
*/
public without sharing class QuickLeadConvert {
    @AuraEnabled
    public static String convertIt(String recordId) {
        Id OpportunityEnterpriseSalesRTId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Enterprise_Sales').getRecordTypeId();
        Id OpportunityActimizerRTId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Actimizer_Record_Type').getRecordTypeId();
        
        List<Opportunity> opportunityList = New  List<Opportunity>();
        
        Database.LeadConvertResult result = null; 
        Opportunity convertedOpp = null;
        /*As a part of change quering 'Account_Segment_Level_2__c' field in Lead query for SFT-7813*/
        Lead lead = [SELECT Id,LastName,firstName, Web_Email__c, Phone, Company, MobilePhone,  Email,Status,OwnerId,Lead_Creation_Date__c,
                            Source_URL__c,LeadSource, Account_name__c,Account_name__r.Name, Contact__c, Lead_Type__c, Installation_Address__c, 
                            Contact__r.Email, Contact__r.Name,Account_Segment_Level_2__c, PartnerAccountId, CreatedById 
                     FROM Lead 
                     WHERE Id =:recordId LIMIT 1];
        
        if(lead.Account_name__c == null){
            throw new AuraHandledException(System.Label.MissingAccountLeadConversion); 
        }else if(lead.Email == null && lead.Web_Email__c == null && lead.Contact__c == null){
            throw new AuraHandledException(System.Label.MissingEmailContactLeadConversion); 
        }
        try{
            if(lead.Email == null && lead.Web_Email__c == null && lead.Contact__c != null){
                lead.Email = lead.Contact__r.email;
                update lead; 
            }else if(lead.Web_Email__c != null && lead.Email == null) {
                lead.Email = lead.Web_Email__c;
                update lead; 
            } 
        } catch(Exception e){
            throw new AuraHandledException(e.getMessage()); 
        } 
        Database.LeadConvert ldconvert = new Database.LeadConvert(); 
        ldconvert.setLeadId(lead.id);
        if(string.valueOf(lead.OwnerId).startsWith('005')) {
            ldconvert.setOwnerId(lead.OwnerId);
        }
        else {
            ldconvert.setOwnerId(UserInfo.getUserId());
        }
        //Set the Opportunity name for IOT Queue
        if(string.valueOf(lead.Lead_Type__c) == 'IoT'){
            ldconvert.opportunityname = Label.IOT_Solution + ' - ' + lead.Account_name__r.Name;
        }
        else { //Set the Opportunity name for Digital Demand Engine
               ldconvert.opportunityname = lead.Lead_Type__c + ' - ' + lead.Account_name__r.Name;     
        }           
        ldconvert.setAccountId(lead.Account_name__c);
               
        List<Contact> contactList = [SELECT Id, AccountId FROM Contact WHERE AccountId =:lead.Account_name__c and email =:lead.email];
        ldconvert.ConvertedStatus = 'Converted';
        ldconvert.setSendNotificationEmail(false);
        if(contactList.isEmpty()) {
            Database.DMLOptions dml = new Database.DMLOptions();
            dml.DuplicateRuleHeader.AllowSave = true;
            result = Database.convertLead(ldconvert, dml);
        }else{
            ldconvert.setContactId(contactList[0].id);
            result = Database.convertLead(ldconvert); 
        }

        //show error
        if (!result.getErrors().isEmpty()) {
            throw new AuraHandledException(result.getErrors()[0].getMessage() + '. ' +  System.Label.Contact_and_Account_on_Lead_not_releated);
        }
        
        Lead convertedLeadObj = [SELECT ConvertedContactId,ConvertedAccountId,ConvertedOpportunityId
                                 FROM Lead WHERE Id =:recordId LIMIT 1];
       
        /*New changes START SFT-7813*/
        try{
            //BSA-61: Populate partner-originated opportunities fields 
            convertedOpp = new Opportunity(Id = convertedLeadObj.ConvertedOpportunityId);
            if(convertedLeadObj.ConvertedOpportunityId != NULL && lead.PartnerAccountId != NULL){
                convertedOpp.PartnerAccountId = lead.PartnerAccountId;
                convertedOpp.Partner_Responsible__c = lead.CreatedById;
            }

            if(convertedLeadObj.ConvertedOpportunityId != NULL && lead.Account_Segment_Level_2__c == System.Label.Account_Segment_Level2_Enterprise_Solutions){
                convertedOpp.RecordTypeId = OpportunityEnterpriseSalesRTId;
                opportunityList.add(convertedOpp); 
            } else if(convertedLeadObj.ConvertedOpportunityId != NULL && (lead.Account_Segment_Level_2__c == System.Label.Account_Head_Segment_Actimizer || lead.Account_Segment_Level_2__c == System.Label.Account_Head_Segment_SEL)) {
                convertedOpp.RecordTypeId = OpportunityActimizerRTId;
                opportunityList.add(convertedOpp); 
            } 

            if(OpportunityList.size() > 0){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(
                                         AccessType.UPDATABLE, opportunityList);
                update securityDecision.getRecords(); 
            }            

        }catch(Exception e){
     system.debug('An unexpected error has occurred: '+e.getMessage());
}
  /*New changes END SFT-7813*/
        
        return String.valueOf(convertedLeadObj.ConvertedOpportunityId);
    }
}