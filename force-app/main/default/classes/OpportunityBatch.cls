/**
 *	Author	:David Wiklund
 *	Date	:11/Jan/2024
 *	Purpose	: Batch gets all opportunities that matches requirements. Deletes all quotes connected to it
 **/

global class OpportunityBatch implements Database.Batchable<SObject> {

    /**
     * @DESCRIPTION Start method to provide the query locator for the batch.
     * @param BC Database.BatchableContext
     * @return Database.QueryLocator
     */
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = '';
        if(!Test.isRunningTest()) {
            query = 'SELECT Id FROM Opportunity WHERE StageName = \'Closed Lost\' AND Quote_retentionperiod_for_Closed_Lost__c = TRUE';
        } else {
            query = 'SELECT Id FROM Opportunity WHERE StageName = \'Closed Lost\'';
        }
        return Database.getQueryLocator(query);
    }

    /**
     * @DESCRIPTION Execute method to process the Opportunity Ids from the scope and then get quotes to delete via utilitycontroller
     * @param BC Database.BatchableContext
     * @param scope List of SObject records
     */
    global void execute(Database.BatchableContext BC, List<SObject> scope) {
        Set<Id> opportunityIds = new Set<Id>();
        for (SObject sobj : scope) {
            opportunityIds.add(sobj.Id);
        }
        List<SBQQ__Quote__c> quotesToDelete = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Opportunity2__c IN :opportunityIds];
        UtilityController.deleteSObjectRecords(quotesToDelete, 'OpportunityBatch - Delete Quotes for Closed Lost Opportunities', false);
    }

    /**
     * @DESCRIPTION Finish method to execute after all batches have been processed.
     * @param BC Database.BatchableContext
     */
    global void finish(Database.BatchableContext BC) {
    }

}