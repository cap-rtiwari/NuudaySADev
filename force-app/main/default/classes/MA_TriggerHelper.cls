//
/**********************************************************************************************************************
* @author Accenture
* @date 20-Feb-2018
* @description - Helper class for MA_UBXEmailActivityTrigger
**********************************************************************************************************************/
//
public with sharing class MA_TriggerHelper {
        
    // function to launch the batch job for email send event records
    // do this only on insert and for event records where the ACM is not already populated
    // Do this only for TDC Erhverv
 /*   public static void EmailActivityAfterInsert(List<IBM_UBX__UBX_Email_Activity__c> emailActivity) {        
        Set<Id> eventids = new Set<Id>();
        for(IBM_UBX__UBX_Email_Activity__c ea : emailActivity){
            if(ea.IBM_UBX__Event_Code__c == 'emailSend' 
                && ea.Account_Campaign_Member__c == NULL
                && ea.IBM_UBX__Message_Name__c.startsWith('TDCE')){
                eventids.add(ea.id);   
            }
        }
        
        if(!eventids.isEmpty()){
            //MA_EmailIntegrationBatch eiBatch = new MA_EmailIntegrationBatch(eventids);
             Database.executeBatch(new MA_EmailIntegrationBatch(eventids),10);
        }
    } */
    
    // function to deletes any attachments if the ACM is populated
    public static void EmailActivityAfterUpdate(List<IBM_UBX__UBX_Email_Activity__c> emailActivity) {       
        Set<String> eventIds = new Set<String>();
        for(IBM_UBX__UBX_Email_Activity__c ea : emailActivity) {       
            if(ea.IBM_UBX__Event_Code__c == 'emailSend' && ea.Account_Campaign_Member__c != null) {
                eventIds.add(ea.Id);
            }
        }
        
        if(eventIds.IsEmpty()) {
            return;
        }
        
        List<Attachment> attachments = [SELECT Id FROM Attachment WHERE ParentId IN :eventIds];
        if(!attachments.IsEmpty()) {
            delete attachments;
        }
    }
}