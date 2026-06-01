/*
*	Author	:Accenture-Srinath Vallab
*	Date	:21/Feb/2018
*	Purpose	:Schedular to execute "GDPR_Batch" batch to Delete or Anonymize the records whose corresponding GDPR date is today.
*			:Batch will be executed recursively until it processed for all objects mentioned in the GDPR_Batch_Config__mdt(custom metadata)
*			:Batch is called by GDPR_Schedule schedular which supplies the object list to process.
*/
global without Sharing class GDPR_Schedule implements Schedulable {
    
    global void execute(SchedulableContext ctx){
        //Fetching the GDPR_Batch_Config__mdt record. This custom metadata will have only 1 record.
        GDPR_Batch_Config__mdt gdprBatchConfig = [SELECT Dynamic_Objects__c,Enable_GDPR_Batch_Execution__c
                                                 FROM GDPR_Batch_Config__mdt
                                                 LIMIT 1];
        if(!gdprBatchConfig.Enable_GDPR_Batch_Execution__c){
            system.debug('Enable_GDPR_Batch_Execution__c field in GDPR_Batch_Config__mdt is false. GDPR_Batch is not executed.');
            return;
        }
        List<String> objectList = new list<String>();
        String tempStr = gdprBatchConfig.Dynamic_Objects__c;
        if(tempStr.contains(',')){
            for(String objName : tempStr.split(',')){
                objectList.add(objName.trim());
            }
        }else{
            objectList.add(gdprBatchConfig.Dynamic_Objects__c.trim());
        }
        system.debug('objectList:::'+objectList);
        Database.executeBatch(new GDPR_Batch(objectList,0));
    }
}