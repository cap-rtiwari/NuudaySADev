/*********************************************************************************************************************
* Author    		: Sigmar Bjarni Sigurdarson
* Date      		: 4th of November, 2019
* Modification      : 8th of July, 2020, Uday karekallu
**********************************************************************************************************************/
public class TaskTriggerHandler extends TriggerHandler{
    
    // The variables of the records in the trigger context
    private List<Task> newList;
    
    // In the constructor you populate the variables with the records
    public TaskTriggerHandler() {
        this.newList = (List<Task>) Trigger.new;
    }
    
    // Here you write, which methods will be used and in which order
    // The content of the methods are written below
    // In here you also specify the order of execution of logic
    public override void beforeInsert() {
        //setAccountAndContactOnTask(newList);
    }
    
    public override void afterInsert() {
        List<Task> smsTaskList = new List<Task>();  // Added for SMS logic
        Id smsRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('SMS Task').getRecordTypeId();
        
        for (Task t : newList){
            if(t.recordTypeId== smsRecordTypeId){
                smsTaskList.add(t);
            }
            handleSmsTaskRecord(smsTaskList);
        }
        
    }
      
  /*    
    private void setAccountAndContactOnTask(List<Task> newList) {
        System.debug('Inside setAccountAndContactOnTask');
        
        String taskSubjectLowercase;
        Boolean isOutboundCall = false;
        Boolean isInboundCall = false;
        
        //Get the Recordtype Ids
       Id callRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('Call Task').getRecordTypeId();
        
        // We gather the tasks, which are associated to an Account Campaign Member via the WhatId
        List<Task> outboundCallRelatedToACM = new List<Task>();
        List<Task> inboundCallNoAccIdOnACM = new List<Task>();
        
        Set<Id> outboundAcmIds = new Set<Id>();
        Set<Id> inboundAcmNoAccIds = new Set<Id>();
        
        List<Task> outboundCallRelatedToOpportunity = new List<Task>();
        Set<Id> outboundOppIds = new Set<Id>();
        if(!newList.isEmpty()){
            for (Task t : newList){
                if(!String.isBlank(t.Subject) ) {
                    taskSubjectLowercase = t.Subject.toLowerCase();
                    
                    if(taskSubjectLowercase.contains('outbound') && t.CallType == Dictionary.TASK_CALLTYPE_OUTBOUND ) {
                        isOutboundCall = true;
                    }
                    
                    if(taskSubjectLowercase.contains('inbound') && t.CallType == Dictionary.TASK_CALLTYPE_INBOUND ) {
                        isInboundCall = true;
                    }
                }
                
                if (t.WhoId != null && !String.isBlank(t.Subject) && isOutboundCall) {
                    String relatedWhoIdName = t.WhoId.getSObjectType().getDescribe().getName();
                    if (relatedWhoIdName == 'Lead') {
                        List<Lead> leadList = [SELECT Id, Account_Name__c, Contact__c FROM Lead WHERE Id =: t.WhoId];
                        if(!leadList.isEmpty()) {
                            t.Account_Copy__c = leadList[0].Account_Name__c;
                            t.WhoId = leadList[0].Contact__c != null ? leadList[0].Contact__c : t.WhoId;
                        }
                    }  
                }
                //added Subject validation as part of SFT-3686
                if (t.WhatId != null && !String.isBlank(t.Subject) && isOutboundCall) {
                    String relatedToSObject = t.WhatId.getSObjectType().getDescribe().getName();
                    
                    if (relatedToSObject == 'Case') {
                        List<Case> caseList = [SELECT Id, AccountId, ContactId FROM Case WHERE Id =: t.WhatId];
                        if(!caseList.isEmpty()) {
                            t.Account_Copy__c = caseList[0].AccountId;
                            t.WhoId = caseList[0].ContactId;
                        }
                        
                    } else if (relatedToSObject == 'Account_Campaign_Member__c') {
                        // We are only interested in tasks, which are related to ACM's and of types outbound calls.
                        outboundCallRelatedToACM.add(t);
                        outboundAcmIds.add(t.WhatId);
                    } else if(relatedToSObject == 'Opportunity') {
                        outboundCallRelatedToOpportunity.add(t);
                        outboundOppIds.add(t.WhatId);
                    }
                }
                // We are only interested in tasks, which are related to ACM's and of types inbound calls 
                // and don't have the AccountId populated
                if(t.WhatId != null && isInboundCall && !String.isBlank(t.Subject)) {
                    String relatedToSObject = t.WhatId.getSObjectType().getDescribe().getName();
                    if (t.AccountId == null || t.AccountId == '') {
                        if (relatedToSObject == 'Account_Campaign_Member__c') {
                            inboundCallNoAccIdOnACM.add(t);
                            inboundAcmNoAccIds.add(t.WhatId);
                        } 
                    }
                }
            }
            
            System.debug(' outboundCallRelatedToACM  ----------> ' + outboundCallRelatedToACM);

            // If there are any Tasks of call type related to ACM, we set the ACM's contact on the task
            if (!outboundCallRelatedToACM.isEmpty()){
                Map<Id, Account_Campaign_Member__c> acms = new Map<Id, Account_Campaign_Member__c>([SELECT Id, Account__c, Contact__c, Contact__r.AccountId, CampaignType__c FROM Account_Campaign_Member__c WHERE Id IN: outboundAcmIds]);
                List<Id> ACMIdList = new List<Id>();
                for (Task t : outboundCallRelatedToACM){
                    if(t.WhoId == null){
                        t.WhoId = acms.get(t.WhatId).Contact__c;                    
                    }
                    if((t.AccountId == null || t.AccountId == '')){
                        t.Account_Copy__c = acms.get(t.WhatId).Account__c;
                    }
                    
                    if(t.CallDurationInSeconds > 60){
                        ACMIdList.add(t.WhatId);
                    }
                    
                }
                List<Account_Campaign_Member__c> ACMList = [Select Id from Account_Campaign_Member__c
                                                            Where Id IN :ACMIdList];
                for(Account_Campaign_Member__c acm :ACMList){
                    acm.IsOverTime__c = true;
                }
                UtilityController.updateSObjectRecords(ACMList,'tnps Confirm Contact Process',false); 
            }
            
            // If there are any Tasks of call type related to ACM, we set the ACM's Account on the task
            if (!inboundCallNoAccIdOnACM.isEmpty()){
                Map<Id, Account_Campaign_Member__c> acmNoAccs = new Map<Id, Account_Campaign_Member__c>([SELECT Id, Account__c FROM Account_Campaign_Member__c WHERE Id IN: inboundAcmNoAccIds]);
                List<Id> ACMNoAccIdList = new List<Id>();
                for (Task t : inboundCallNoAccIdOnACM){
                    if(t.AccountId == null){
                        t.Account_Copy__c = acmNoAccs.get(t.WhatId).Account__c;
                        t.WhatId = acmNoAccs.get(t.WhatId).Account__c;
                    }
                    
                }
            } 
            
            if(!outboundOppIds.isEmpty()) {
                Map<Id, Opportunity> opps = new Map<Id, Opportunity>([
                    SELECT Id, Account_Campaign__r.Status__c
                    From Opportunity
                    where Account_Campaign__r.Status__c = 'Interested'
                    AND Account_Campaign__r.CampaignType__c != 'Fiber'
                    AND TnpsRecordCreated__c = false
                    AND Id IN: outboundOppIds
                ]);
                List<Opportunity> OppList = new List<Opportunity>();
                
                for (Task t : outboundCallRelatedToOpportunity) {
                    if(!t.Cloned_from_ACM__c && t.CallDurationInSeconds > 120 && opps.get(t.WhatId) != null) {
                        opps.get(t.WhatId).IsOverTime__c = true;
                        System.debug('opps.Id: ' + opps.get(t.WhatId).Id + ' | '+ 'IsOverTime__c' + opps.get(t.WhatId).IsOverTime__c);
                        OppList.add(opps.get(t.WhatId));
                    }
                }
                System.debug('two update on tnps Confirm Contact Process');
                UtilityController.updateSObjectRecords(OppList,'tnps Confirm Contact Process',false);
            } 
        } 
    }
    */
    private void handleSmsTaskRecord(List<Task> smsTaskList){
        if(!smsTaskList.isEmpty()){
            for(task t:smsTaskList){
                if(!Test.isRunningTest()) {
                    SmsService.sendSms(t.SMSMobile__c , t.Message__c,t.WhatId, true);	
                }
            }
        }
    }
}