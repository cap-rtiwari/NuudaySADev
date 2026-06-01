/**
*  Trigger for Marketing Automation Drop2 Project
*/
/**********************************************************************************************************************
* @author Accenture
* @date 02-Feb-2018
* @description - Trigger on IBM_UBX__UBX_Email_Activity__c in which we are calling Batch class which creates Zip files. 
**********************************************************************************************************************/
trigger MA_UBXEmailActivityTrigger on IBM_UBX__UBX_Email_Activity__c(after insert, after update) {

   /* if(Trigger.isAfter && Trigger.isInsert) {
        MA_TriggerHelper.EmailActivityAfterInsert(Trigger.new);
    }*/
    
    if(Trigger.isAfter && Trigger.isUpdate) {
        MA_TriggerHelper.EmailActivityAfterUpdate(Trigger.new);
    }

}