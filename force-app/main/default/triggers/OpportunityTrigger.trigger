/*
*   Author  :Accenture-Srinath Vallab, Uday
*   Date    :26/Mar/2018
*   Purpose :1. Created this trigger on opportunity to insert GDPR Audit log when opportunity is deleted manually (not from GDPR Batch)
*            This logic will create GDPR Audit logs records based on the configuration provided in GDPR_Config custom metadata.
*            2. Updates parent Deletion date
*  Modified :03/07/2023 - David Wiklund, Cap - Added autoGenerateOrderDocument to trigger
*  Modified :14-06-2024 - David Wiklund, Cap - Added checkTriggerConfigForDeactivation method to be able to turn off trigger
*  Modified :28-04-2026 - Marco Parisi, Cap - Added logic to share opportunity with partner when opportunity is created from partner lead conversion 
*/
trigger OpportunityTrigger on Opportunity (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
    //Check if the trigger has been deactivated from the custom metadata type, Trigger config.
    if (!(UtilityController.checkTriggerConfigForDeactivation())) {

        //Handles validation of TCV from PLis
        if (Trigger.isbefore && Trigger.isUpdate && OpportunityLineItemUpdateController.updateTCVfromPLI && OpportunityLineItemUpdateController.validationCheck && !System.FeatureManagement.checkPermission('Circumvent_Validation_rules')) {
            system.debug('Trigger: ValidationDurationAndTCV');
            OpportunityLineItemUpdateController.validateDurationAndTCV(Trigger.newMap, Trigger.oldMap);
        }

        // Handles Simple Sales process
        if (Trigger.isbefore && Trigger.isUpdate) {

            OpportunityTriggerHelper.changeOppTypeOnPricebook(Trigger.newMap, Trigger.oldMap);
        }

        //Handles delete of Opportunity record manually(not from GDPR Batch)
        if (Trigger.isAfter && Trigger.isDelete) {
            if (!System.isBatch()) {
                GDPR_Util.handleManualOppDelete(Trigger.old);
            }
        }
        //Handles delete and undelete scenarios for given record and its parents
        if (Trigger.isAfter && (Trigger.isDelete) || (Trigger.isUnDelete)) {
            system.debug('**** in IF ****');
            GDPR_Util.handleGDPRProcessFromTrigger(Trigger.old, Trigger.new, Trigger.isDelete, Trigger.isUnDelete, Trigger.isAfter);
        }

        //Handles updating Contract term info recrods with term values
        if (Trigger.isUpdate && Trigger.isAfter) {
            // Partner Opportunity Sharing
            OpportunityTriggerHelper.filterPartnerOpportunitySharings(Trigger.new, Trigger.oldMap);
            OpportunityTriggerHelper.autoGenerateOrderDocument(Trigger.newMap, Trigger.oldMap);
            Map<Id, Opportunity> OppyListforSubsidy = new Map<Id, Opportunity>();
            List<Opportunity> OppyList = new List<Opportunity>();
            List<Opportunity> opptyList = new List<Opportunity>();
            List<Opportunity> NonStandardopptyList = new List<Opportunity>();
            List<Opportunity> SKIopptyList = new List<Opportunity>();
            MAP<String, String> SKIopptyMap = new MAP<String, String>();
            MAP<Id, Contract> ContractsList = new MAP<Id, Contract>();
            LIST<Id> ContractsId = new LIST<Id>();
            Map<Id, Opportunity> oldMap = Trigger.OldMap;
            Map<Id, Opportunity> newMap = Trigger.Newmap;

            for (Opportunity newOppty : newMap.values()) {
                Opportunity oldOppty = oldMap.get(newOppty.Id);
                if (oldOppty.StageName != newOppty.StageName &&
                        newOppty.StageName == Dictionary.OPPORTUNITY_STAGENAME_CLOSED_WON) {
                    opptyList.add(newOppty);
                    ContractsId.add(newOppty.ContractId);
                }
            }

            for (Contract contr : [SELECT Id, Framework_Agreement__c, SourceOpportunity__c FROM Contract WHERE Id IN :ContractsId]) {

                if (contr.Framework_Agreement__c != null) {
                    SKIopptyMap.put(contr.SourceOpportunity__c, contr.SourceOpportunity__c);
                }
            }


            system.debug(SKIopptyMap);

            for (Opportunity Opp : opptyList) {

                //validating the records with Activated,withterms and Non-standard
                if (ContractTermsController.runOnce && SKIopptyMap.get(Opp.Opportunity_Number__c) == null && opp.WOW_Categorization__c == 'Non-standard') {
                    NonStandardopptyList.add(Opp);
                }

                if (ContractTermsController.runOnce && SKIopptyMap.get(Opp.Opportunity_Number__c) != null) {
                    SKIopptyList.add(Opp);
                }

                if (OpportunityTriggerHelper.runOnce && Trigger.oldMap.get(Opp.Id).StageName != opp.StageName && opp.StageName == 'Closed Won') {
                    OppyListforSubsidy.put(opp.Id, Opp);
                }
            }

            if (!NonStandardopptyList.isEmpty()) {
                ContractTermsController.runOnce = FALSE;
                ContractTermsController.createAccountContractTermInfoRecordsAll(NonStandardopptyList);
                OpportunityLineItemUpdateController.createBCMCase(Trigger.newMap, Trigger.oldMap);
            }

            if (!SKIopptyList.isEmpty()) {

                ContractTermsController.runOnce = FALSE;
                ContractTermsController.createAccountContractTermInfoRecordsSKI(opptyList);
            }

            if (!OppyListforSubsidy.isEmpty()) {
                Set<Id> oppWithOpenSubsidySet = new Set<Id>();
                Recordtype SMBRecType = [select Id, DeveloperName from recordtype where SobjectType = 'Subsidy__c' and DeveloperName = 'Subsidy_SMB_Customers' LIMIT 1];
                // Check for any open Subsidy while Closing the Opportunity.
                List<Subsidy__c> nonApprovedSubsidyList = [
                        Select Id, Opportunity__c
                        from Subsidy__c
                        Where RecordtypeId = :SMBRecType.Id
                        AND Opportunity__c IN :OppyListforSubsidy.keySet()
                        AND (Status__c = 'New' OR Status__c = 'Pending Approval')
                ];
                if (nonApprovedSubsidyList.size() > 0) {
                    for (Subsidy__c s : nonApprovedSubsidyList) {
                        oppWithOpenSubsidySet.add(s.Opportunity__c);
                    }
                    // If there is any open Subsidy, throw an error on save.
                    for (Opportunity opp : OppyListforSubsidy.values()) {
                        if (oppWithOpenSubsidySet.contains(opp.Id)) {
                            opp.addError(Label.OpenSubsidyOnOppClosureError);
                        }
                    }
                }
                OpportunityTriggerHelper.runOnce = FALSE;
                OpportunityTriggerHelper.CreateSubsidyFullfilmentLineItems(OppyListforSubsidy);
            }


            //logic for updating Opportunity Products and Contract with Opportunity Duration
            if (OpportunityLineItemUpdateController.updateDurationCheck && !System.FeatureManagement.checkPermission('Circumvent_Validation_rules')) {
                system.debug('Trigger: updateDurationfromOpportunity');
                OpportunityLineItemUpdateController.updateDurationfromOpportunity(Trigger.newMap, Trigger.oldMap);
            }

        }
    }
}