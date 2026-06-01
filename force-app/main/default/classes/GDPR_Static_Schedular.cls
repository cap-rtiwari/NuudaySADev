global without Sharing class GDPR_Static_Schedular implements Schedulable {
    
    global void execute(SchedulableContext ctx) {
		//Fetching the GDPR_Batch_Config__mdt record. This custom metadata will have only 1 record.
        GDPR_Batch_Config__mdt gdprBatchConfig = [SELECT Static_Objects__c,Enable_GDPR_Batch_Execution__c
                                                 FROM GDPR_Batch_Config__mdt
                                                 LIMIT 1];
        if(!gdprBatchConfig.Enable_GDPR_Batch_Execution__c){
            system.debug('Enable_GDPR_Batch_Execution__c field in GDPR_Batch_Config__mdt is false. GDPR_Batch is not executed.');
            return;
        }
        
        List<String> objectList = new list<String>();
        String tempStr = gdprBatchConfig.Static_Objects__c;
        if(tempStr.contains(',')){
            for(String objName : tempStr.split(',')){
                objectList.add(objName.trim());
            }
        }else{
            objectList.add(gdprBatchConfig.Static_Objects__c.trim());
        }
        system.debug('objectList:::'+objectList);
        Database.executeBatch(new GDPR_Static_Batch(objectList,0));
    }
}