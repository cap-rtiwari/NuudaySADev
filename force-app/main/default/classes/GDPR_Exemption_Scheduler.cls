/**
 *	Author	:David Wiklund
 *	Date	:11/Jan/2024
 *	Purpose	: Scheduler that executes GDPR_Exemption_Batch.
 *			: Batch will be executed with GDPR_Exemption_Automation__mtd records provided by scheduler
 *		    : Tested by GDPR_Exemption_Test
 **/

global without sharing class GDPR_Exemption_Scheduler implements Schedulable {

    /**
     * @DESCRIPTION Executes the scheduled job, fetching active metadata records and triggering the GDPR_Exemption_Batch.
     * @param ctx SchedulableContext object representing the context of the scheduled job
     */
    global void execute(SchedulableContext ctx) {
        System.debug(LoggingLevel.INFO, 'Scheduled Job : execute');
        // Fetch all GDPR_Exemption_Automation__mdt records and filter active ones
        List<GDPR_Exemption_Automation__mdt> metadataRecords = new List<GDPR_Exemption_Automation__mdt>();
        for(GDPR_Exemption_Automation__mdt exRec : GDPR_Exemption_Automation__mdt.getAll().values()) {
            if(exRec.Active__c)
                metadataRecords.add(exRec);
        }
        // Check if there are active metadata records to process
        if(metadataRecords.isEmpty()) {
            System.debug(LoggingLevel.ERROR, 'No metadata records to run with.');
            return;
        }
        // Trigger the GDPR_Exemption_Batch with the fetched metadata records
        System.debug(LoggingLevel.INFO, 'MetadataRecords: '+metadataRecords);
        Database.executeBatch(new GDPR_Exemption_Batch(metadataRecords, 0));
    }
}