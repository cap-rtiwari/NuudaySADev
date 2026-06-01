/**********************************************************
Author: Mads Dupont Heidemann
Date: 18. November 2024 
Description:This scheduler class will call the batch class 'BatchMassDeleteRecord' 
**********************************************************/

global class BatchDeleteDatasharingDataScheduler implements Schedulable {

    global void execute(SchedulableContext sc) {
        try {
             // Scope Data records Datasharing__c 
            String queryStr  = 'SELECT Id FROM Datasharing__c';
            BatchMassDeleteRecord batch = new BatchMassDeleteRecord(queryStr); 
            
            // Call batch with Batch Size 1000
            Database.executeBatch(batch, 1000);   
        } catch (Exception e) {
            // Log fejlen for fejlfindings
            System.debug('Error in batch: ' + e.getMessage());
        }
    }
}