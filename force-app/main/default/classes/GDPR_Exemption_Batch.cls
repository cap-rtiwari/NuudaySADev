/**
*	Author	:David Wiklund
*	Date	:11/Jan/2024
*	Purpose	: Batch to control GDPR_Exemption__c for records with relations to un-triggerable objectes
*			:
*  	Change	:
*/

global class GDPR_Exemption_Batch implements Database.Batchable<SObject> {

    // Stores metadata for GDPR exemption automation
    global final List<GDPR_Exemption_Automation__mdt> automationMetadata;
    // Index to track the current metadata being processed
    global final Integer metadataIndex;

    /**
     * @DESCRIPTION Constructor to initialize the batch with metadata and index.
     * @param incomingMetadata List of GDPR_Exemption_Automation__mdt records
     * @param index Index of the current metadata record being processed
     */
    global GDPR_Exemption_Batch(List<GDPR_Exemption_Automation__mdt> incomingMetadata, Integer index) {
        this.automationMetadata = incomingMetadata;
        this.metadataIndex = index;
    }

    /**
     * @DESCRIPTION Start method to provide the query locator for the batch.
     * @param BC Database.BatchableContext
     * @return Database.QueryLocator
     */
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String scopeQuery = 'SELECT Id FROM Account Limit 1';
        return Database.getQueryLocator(scopeQuery);
    }

    /**
     * @DESCRIPTION Execute method to process the GDPR exemptions for parent and related child objects.
     * @param BC Database.BatchableContext
     * @param scope List of SObject records
     */
    global void execute(Database.BatchableContext BC, List<SObject> scope) {
        // Retrieve metadata for the current index
        GDPR_Exemption_Automation__mdt metadataRecord = automationMetadata[metadataIndex];
        // Holds child object api names
        List<String> childObjToConsider = new List<String>();
        Map<String, List<String>> childObjToParentAndFiltersMap = new Map<String, List<String>>();
        // Find out what objects to query
        if (metadataRecord.Static_Child_Objects_to_Consider__c.contains(',')) {
            childObjToConsider = metadataRecord.Static_Child_Objects_to_Consider__c.split(',');
        }
        else {
            childObjToConsider.add(metadataRecord.Static_Child_Objects_to_Consider__c);
        }
        for (String tempStr : childObjToConsider) {
            List<String> tempList = tempStr.split(':');
            String tempObject = tempList[0];
            tempList.remove(0);
            childObjToParentAndFiltersMap.put(tempObject, tempList);
        }
        // Querying child objects with possible filters. Query in for-loop but is limited by field in custom metadata so will not go out of hand
        Set<Id> parentIdSet = new Set<Id>();
        for (String childObj : childObjToParentAndFiltersMap.keySet()) {
            String parentIdField = childObjToParentAndFiltersMap.get(childObj)[0];
            String filterField = childObjToParentAndFiltersMap.get(childObj).size() == 3 ? childObjToParentAndFiltersMap.get(childObj)[1] : null;
            String filterValue = childObjToParentAndFiltersMap.get(childObj).size() == 3 ? childObjToParentAndFiltersMap.get(childObj)[2] : null;
            String query = 'SELECT Id, ' + parentIdField + ' FROM ' + childObj;
            if (filterField != null && filterValue != null) {
                query += ' WHERE ' + filterField + ' =: filterValue';
            }
            List<SObject> childRecords = Database.query(query);
            for (SObject cR : childRecords) {
                parentIdSet.add((Id) cR.get(parentIdField));
            }
        }
        // Find parent object records
        String scopeQuery = 'Select Id, GDPR_Exemption__c, GDPR_Static_Exemption__c FROM ' + metadataRecord.Object_API_Name__c + ' WHERE (GDPR_Exemption__c = TRUE AND GDPR_Static_Exemption__c = TRUE) OR Id IN: parentIdSet';
        List<SObject> parentObjects = Database.query(scopeQuery);
        List<SObject> recordsToUpdate = new List<SObject>();
        // Check to see if GDPR_Exemption__c should be changed
        for(SObject rec : parentObjects) {
            if(parentIdSet.contains((Id)rec.get('Id')) && (Boolean)rec.get('GDPR_Exemption__c') == false) {
                rec.put('GDPR_Exemption__c', true);
                rec.put('GDPR_Static_Exemption__c', true);
                recordsToUpdate.add(rec);
            }
            if((Boolean)rec.get('GDPR_Static_Exemption__c') == true && (Boolean)rec.get('GDPR_Exemption__c') == true && !parentIdSet.contains((Id)rec.get('Id'))) {
                rec.put('GDPR_Exemption__c', false);
                rec.put('GDPR_Static_Exemption__c', false);
                recordsToUpdate.add(rec);
            }
        }
        // Update the records in Salesforce
        System.debug(LoggingLevel.DEBUG, 'recordsToUpdate: '+recordsToUpdate);
        UtilityController.updateSObjectRecords(recordsToUpdate, 'Salesforce GDPR', false);
    }

    /**
     * @DESCRIPTION Finish method to execute after all batches have been processed.
     * @param BC Database.BatchableContext
     */
    global void finish(Database.BatchableContext BC) {
        System.debug(LoggingLevel.DEBUG, 'In finish. ListIndex: ' + metadataIndex);
        // Check if there are more metadata records to process
        if (metadataIndex < (automationMetadata.size() - 1)) {
            // Queue the next batch for processing
            if (!Test.isRunningTest()) {
                Database.executeBatch(new GDPR_Exemption_Batch(automationMetadata, metadataIndex + 1));
            }
        }
    }

}