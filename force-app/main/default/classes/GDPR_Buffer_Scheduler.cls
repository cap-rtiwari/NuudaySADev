/*
*   Author  :Accenture-Srinath Vallab
*   Date    :17/Apr/2018
*   Purpose :This scheduler will process the records available in GDPR Buffer Table
*/
global class GDPR_Buffer_Scheduler implements Schedulable {
    global void execute(SchedulableContext ctx) {
        //Finding if the scheduler should be executed
        GDPR_Batch_Config__mdt gdprBatchConfig = [SELECT Enable_GDPR_Buffer_table_Batch_Execution__c,No_of_Buffer_Table_records_to_Process__c
                                                  FROM GDPR_Batch_Config__mdt
                                                  LIMIT 1];
        if(!gdprBatchConfig.Enable_GDPR_Buffer_table_Batch_Execution__c){
            system.debug('Enable_GDPR_Buffer_table_Batch_Execution__c is unchecked in "Batch Execution Configuration" record of "GDPR Batch Config" CMT....');
            return;
        }
        system.debug('--');
        //Verify if there is a processing record in the Buffer table. If true, then stop the scheduler execution.
        if(GDPR_Util.hasProcessingRecord()){
            system.debug('There is a processing record. So, exiting the scheduler logic....');
            return;
        }
        system.debug('--');
        //Finding the sObject type based on the oldest record to process
        list<GDPR_Buffer_Table__c> bufferTableList = [SELECT Id,Object_Name__c,Operation_Type__c
                                                 FROM GDPR_Buffer_Table__c 
                                                 WHERE (Status__c = 'Ready' OR Status__c = 'Retry')
                                                 ORDER BY LastModifiedDate ASC limit 1];
        system.debug('bufferTableList::'+bufferTableList);
        if(bufferTableList == null || bufferTableList.isEmpty()){
            system.debug('There is no record in \'Ready\' or \'Retry\' status. Therefore exiting the scheduler logic....');
            return;
        }
        String objectType = bufferTableList[0].Object_Name__c;
        String operationType = bufferTableList[0].Operation_Type__c;
        // Query stamping config to determine number of buffer records to process.
        GDPR_Stamping__mdt stampingConfig = [SELECT Id, No_of_Buffer_Table_records_to_Process__c
                                             FROM GDPR_Stamping__mdt
                                             WHERE Object_Name__c = :objectType
                                             LIMIT 1];
        Integer soqlLimitValue = GDPR_Util.calculateNumberOfRecordsToProcess(gdprBatchConfig, stampingConfig);
        GDPR_Util.processBufferTableRecords(objectType,operationType,soqlLimitValue);
    }
}