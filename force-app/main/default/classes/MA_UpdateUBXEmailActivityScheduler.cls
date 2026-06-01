/**
*  Schedule Apex for update of UBX Email Activity 
*/
/**********************************************************************************************************************
* @author Accenture
* @date 04-Dec-2017
* @description - Scheduler class which updates the Email Activities with corresponding ACMs
**********************************************************************************************************************/

public class MA_UpdateUBXEmailActivityScheduler implements Schedulable {
    
    public void execute(SchedulableContext sc){
        // STEP 0: Find all the UBX Email Activity records which do not belong
        // to TDC Erhverv and delete them (message name not starting with TDCE)
        List<IBM_UBX__UBX_Email_Activity__c> lstActivitiesToDelete = [SELECT Id FROM 
                                                                      IBM_UBX__UBX_Email_Activity__c WHERE
                                                                      NOT IBM_UBX__Message_Name__c LIKE 'TDCE%'
                                                                      ORDER BY CreatedDate LIMIT 7000]; 
        
        if(!lstActivitiesToDelete.IsEmpty()) delete lstActivitiesToDelete;
        
        // STEP 1: Find all the UBX Email Activity records where ACM is not populated
        // and for TDC Erhverv only (message name starting with TDCE)
        List<IBM_UBX__UBX_Email_Activity__c> lstActivitiesToUpdate = [SELECT Id FROM 
                                                                      IBM_UBX__UBX_Email_Activity__c WHERE 
                                                                      Account_Campaign_Member__c = NULL 
                                                                      AND IBM_UBX__Message_Name__c LIKE 'TDCE%'
                                                                      AND CreatedDate = LAST_N_DAYS:7
                                                                      ORDER BY CreatedDate LIMIT 1000]; 
        
        // the update will launch a process builder flow which handles linking emailsend activities
        // with the corresponding ACMs
        if(!lstActivitiesToUpdate.IsEmpty()) update lstActivitiesToUpdate;   
        
        // STEP 2: Find all UBX Email Activity records (where event code is equal to emailSend and ACM is populated)
        // Delete the attachments on them as they are no longer needed
        
        List<IBM_UBX__UBX_Email_Activity__c> lstActivities = [SELECT Id,IBM_UBX__Event_Code__c  FROM
                                                              IBM_UBX__UBX_Email_Activity__c WHERE 
                                                              IBM_UBX__Event_Code__c = 'emailSend' 
                                                              AND Account_Campaign_Member__c != NULL
                                                              AND CreatedDate = LAST_N_DAYS:7
                                                              ORDER BY CreatedDate LIMIT 1000];
        
        Set<Id> eventids = new Set<Id>();
        for(IBM_UBX__UBX_Email_Activity__c ea : lstActivities){
            eventids.add(ea.id);   
        }
        
        List<Attachment> attachments = [SELECT Id FROM Attachment WHERE ParentId IN :eventIds LIMIT 1000];
        if(!attachments.IsEmpty()) delete attachments;
        
        
        // STEP 3: Find all UBX Email Activity records (where event code is equal to emailSend and ACM is not populated)
        // Collect the event ids for these email activity records and call the batch job to try again to get html preview
        // Do this only for TDC Erhverv (message name starting with TDCE)       
        eventids = new Set<Id>(); // reset the previous values
        List<IBM_UBX__UBX_Email_Activity__c> lstEmailActivities = [SELECT Id,IBM_UBX__Event_Code__c  FROM
                                                                   IBM_UBX__UBX_Email_Activity__c WHERE 
                                                                   IBM_UBX__Event_Code__c = 'emailSend' 
                                                                   AND Account_Campaign_Member__c = NULL 
                                                                   AND IBM_UBX__Message_Name__c LIKE 'TDCE%' 
                                                                   AND CreatedDate = LAST_N_DAYS:7
                                                                   ORDER BY CreatedDate LIMIT 100];
        
        for(IBM_UBX__UBX_Email_Activity__c ea: lstEmailActivities ){
            eventids.add(ea.id);
        }
        
        if(!eventids.isEmpty()){
            MA_EmailIntegrationBatch eiBatch = new MA_EmailIntegrationBatch(eventids);
            Database.executeBatch(eiBatch, 10);
        }
        
    }
}