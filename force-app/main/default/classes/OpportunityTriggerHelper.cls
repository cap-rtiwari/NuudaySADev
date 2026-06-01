/***********************************************************************************************************************
*   Author  :Uday Kumar karekallu
*   Date    :09/November/2020
*   Purpose :1. Created this class to have helper methods called from Opportunity Handler
*   Modified: 03/07/2023 - David Wiklund, Cap - Added autogeneration of OrderDocument SFT-7691
***********************************************************************************************************************/
public class OpportunityTriggerHelper {

    /****
    *   Method   : CreateSubsidyFullfilmentLineItems
    *   Purpose  : Create Subsidy fulfillment line items for Approved Subsidy
    *   Param    : List of Opportunities.
    */
    public static Boolean runonce = true;

    public static void CreateSubsidyFullfilmentLineItems(Map<Id, Opportunity> OpportunityMap) {

        //Variable to store newly created fulfillment line items
        List<Subsidy_Line_Item__c> FulfillmentLineItems = new List<Subsidy_Line_Item__c>();
        Set<Id> SubsidyIds = new Set<Id>();

        //getting subsidies associated to all opportunities which are related to Small, medium and segment level 2 as B.
        for (Subsidy__c sub : [
                SELECT Id, Contract_duration__c, Contract_Start_Date__c, Contract_End_Date__c, Final_Subsidy_Amount__c
                FROM Subsidy__c
                WHERE Status__c = 'Approved'
                AND RecordtypeId = :SubsidyProcessHelper.getSMBSubsidyRecordtype()
                AND (Opportunity__r.Account.Segment_level2__c = 'B' OR Opportunity__r.Account.Segment_level2__c = 'KA')
                AND Opportunity__c IN :OpportunityMap.keySet()
        ]) {

            //getting all subsidy ids to check if they have existing fulfillment lineitems
            SubsidyIds.add(sub.Id);
            //If Contract duration is 1 OR Final Subsidy is less than 30000 then create only one record
            if (Integer.valueOf(sub.Contract_duration__c) == 1 || sub.Final_Subsidy_Amount__c < 30000) {
                Subsidy_Line_Item__c sli = new Subsidy_Line_Item__c();
                sli.Terminaltilskud__c = sub.id;
                sli.Fulfillment_Subsidy__c = sub.Id;
                sli.RecordTypeId = getfulfillmentSubsidyLineItemRecordtype();
                sli.Start_Date__c = sub.Contract_Start_Date__c ;
                sli.End_Date__c = sub.Contract_End_Date__c ;
                sli.Subsidy_Amount__c = sub.Final_Subsidy_Amount__c;
                FulfillmentLineItems.add(sli);
            }
            else { //If Contract duration(ex..3) is more than 30000 then we will create multiple records for equal amount of 10000
                //Split amount is used to calculate the difference, if we divide 31000 into 3 parts it will be 10333 and we will loose 1 kr to add it correct we have used this variable
                Double splitAmount = 0.0;
                Integer duration = Integer.valueOf(sub.Contract_duration__c);
                Date startDate = sub.Contract_Start_Date__c ;
                Date EndDate = sub.Contract_End_Date__c ;
                for (Integer i = 0; i < duration; i++) {
                    Subsidy_Line_Item__c sli = new Subsidy_Line_Item__c();
                    sli.Terminaltilskud__c = sub.id;
                    sli.Fulfillment_Subsidy__c = sub.Id;
                    sli.RecordTypeId = getfulfillmentSubsidyLineItemRecordtype();
                    sli.Start_Date__c = startDate ;
                    EndDate = sli.Start_Date__c.addDays(-1);
                    sli.End_Date__c = EndDate.addYears(1) ;
                    startDate = sli.End_Date__c.addDays(1);

                    if (i == duration - 1) {
                        if(sub.Final_Subsidy_Amount__c != null) { 
                            sli.Subsidy_Amount__c = sub.Final_Subsidy_Amount__c - splitAmount;
                            sli.End_Date__c = sub.Contract_End_Date__c;
                            }
                        else {
                            sli.Subsidy_Amount__c = 0;
                            sli.End_Date__c = sub.Contract_End_Date__c;
                        }
                        }
                    else {
                        //convert the division of amount to Integer so that if there is any spill over amount will be added to the last year
                        if(Integer.valueOf(sub.Final_Subsidy_Amount__c) != null){
                            sli.Subsidy_Amount__c = Integer.valueOf(sub.Final_Subsidy_Amount__c / duration);
                            splitAmount = splitAmount + sli.Subsidy_Amount__c;
                        } else {
                            sli.Subsidy_Amount__c = 0;
                            splitAmount = splitAmount + sli.Subsidy_Amount__c;
                            
                        }
                    }
                    FulfillmentLineItems.add(sli);
                }
            }
        }

        //calling Delete if there are any fulfillment items available
        if (!SubsidyIds.isEmpty()) {
            deleteExistingFulfilmentLineItems(SubsidyIds);
        }

        //Creating new fulfillment line items
        if (!FulfillmentLineItems.isEmpty()) {
            UtilityController.insertSObjectRecords(FulfillmentLineItems, 'Fulfillment Subsidy Inset Process', false);
        }
    }

    /*
    *   Method   : deleteExistingFulfilmentLineItems
    *   Purpose  : Delete Subsidy fulfillment line items for already fulfilled Subsidy if that is reopened
    *   Param    : List of Subsidies.
    */

    private static void deleteExistingFulfilmentLineItems(SET<Id> SubsidyIds) {
        List<Subsidy_Line_Item__c> lineItems = new List<Subsidy_Line_Item__c>([SELECT Id FROM Subsidy_Line_Item__c WHERE Fulfillment_Subsidy__c IN :SubsidyIds]);
        if (!lineItems.isEmpty()) {
            UtilityController.deleteSObjectRecords(lineItems, 'Fulfillment Subsidy Delete Process', false);
        }
    }

    /*
     *   Method   : getSMBSubsidyLineItemRecordtype
     *   Purpose  : Get the recordtype id for the SMB Subsidy Line Item
     */
    private static Id getfulfillmentSubsidyLineItemRecordtype() {
        // Get the recordtype id for the fulfillment Subsidy Line Item
        return RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Subsidy_Line_Item__c', 'Subsidy_Line_Item_Fulfillment');
    }

    /*
    *   Method   : changeOppTypeOnPricebook
    *   Purpose  : Change Opportunity recordtype on selection of the Pricebook on opportunity record.
    * 			   It has to change to Simple Sales Opportunity when Simple Sales pricbook is selected.
    *   Param    : List of Opportunities.
    */
    public static void changeOppTypeOnPricebook(Map<Id, Opportunity> newMap, Map<Id, Opportunity> oldMap) {
        List<Pricebook2> simpleSalesPB = [Select Id, isActive from Pricebook2 where Name = 'Simple Sales Price Book' AND isActive = true LIMIT 1];
        String simpleSalesOppRectype = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Opportunity', 'Simple_Sales_Opportunity');
        String salesOppRecType = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Opportunity', 'Default_Record_Type');
        for (Opportunity opp : newMap.values()) {
            if (opp.Pricebook2Id != oldMap.get(opp.Id).Pricebook2Id) {
                if (opp.Pricebook2Id == simpleSalesPB[0].Id) {
                    opp.RecordtypeId = simpleSalesOppRectype;
                    opp.StageName = 'New';
                }
                else if (oldMap.get(opp.Id).Pricebook2Id == simpleSalesPB[0].Id && opp.Pricebook2Id != simpleSalesPB[0].Id) {
                    opp.RecordtypeId = salesOppRecType;
                }
            }
        }
    }

    public static void autoGenerateOrderDocument(Map<Id, Opportunity> newMap, Map<Id, Opportunity> oldMap) {
        System.debug('Inside autoGenerateOrderDocument');
        Map<Id, String> oppIdsToName = new Map<Id, String>();
        for (Opportunity opp : newMap.values()) {
            //loop through opps to check if any of them should generate order document
            //System.debug('newMap.stagename: ' + opp.StageName + ' :: oldMap.Stagename: ' + oldMap.get(opp.Id).StageName + ' :: opp.PrimaryQuote: ' + opp.SBQQ__PrimaryQuote__c);
            if (opp.StageName == 'Closed Won' && oldMap.get(opp.Id).StageName != 'Closed Won' && opp.SBQQ__PrimaryQuote__c != null) {
                oppIdsToName.put(opp.Id, CongaDocumentGenerationHandler.replaceSpecialCharactersForUrl('TASTEBILAG - ' + opp.Name));
                System.debug('Added to Map: ' + oppIdsToName);
            }
        }
        if (oppIdsToName.isEmpty()) return;
        //Send to future to create endpoints and generate documents
        generateOrderDocumentsFuture(oppIdsToName);
    }


    /*
    *   Method   : createPartnerOpportunitySharing
    *   Purpose  : Create OpportunityShare records for opportunities originated from partner portal leads
    *   Param    : List of Opportunities (Trigger.new from after insert context)
    *   Author   : Marco Parisi
    *   Date     : 29/April/2026
    */    
    public static void filterPartnerOpportunitySharings(List <Opportunity> newOpps, Map<Id, Opportunity> oldOppsMap)
    {
        List <Opportunity> oppsToShare = new List <Opportunity>();
        for(Opportunity opp : newOpps) {
            Opportunity previousOpp = oldOppsMap.get(opp.Id);
            if(opp.PartnerAccountId != null && opp.Partner_Responsible__c != null &&
               previousOpp.PartnerAccountId == null && previousOpp.Partner_Responsible__c == null) {
                oppsToShare.add(opp);
            }
        }

        if(!oppsToShare.isEmpty()) {
            createPartnerOpportunitySharings(oppsToShare);
        }   
    }

    /*
    *   Method   : createPartnerOpportunitySharing
    *   Purpose  : Create OpportunityShare records for opportunities originated from partner portal leads
    *   Param    : List of Opportunities (Trigger.new from after insert context)
    *   Author   : Marco Parisi
    *   Date     : 29/April/2026
    */
    public static void createPartnerOpportunitySharings(List<Opportunity> newOpportunities) {

        List<OpportunityShare> oppSharesToInsert = new List<OpportunityShare>();

        // Filter opportunities that have Partner_Responsible__c populated
        for (Opportunity opp : newOpportunities) {
            if (opp.PartnerAccountId != null && opp.Partner_Responsible__c != null) {
                // Create manual share record with Read access for the Partner Responsible user
                OpportunityShare oppShare = new OpportunityShare();
                oppShare.OpportunityId = opp.Id;
                oppShare.UserOrGroupId = opp.Partner_Responsible__c;
                oppShare.OpportunityAccessLevel = 'Read';
                oppShare.RowCause = Schema.OpportunityShare.RowCause.Manual;
                oppSharesToInsert.add(oppShare);
            }
        }
        
        if (!oppSharesToInsert.isEmpty()) {
            //System.debug('Inserting OpportunityShare records, sharing rec => ' + oppSharesToInsert[0]);
            UtilityController.insertSObjectRecords(oppSharesToInsert, 'Opportunity Partner Sharing Insert Process', false);
        }
    }

    @Future(Callout=true)
    public static void generateOrderDocumentsFuture(Map<Id, String> oppIdsToName) {
        System.debug('Inside generateOrderDocumentsFuture');
        // Building the conga endpoint to generate the document.
        String coreEndpoint = CongaDocumentGenerationHandler.createCoreEndpoint();
        // Map to hold result relating to opportunity request is sent from
        Map<Id, Id> opp2CVIdMap = new Map<Id, Id>();
        List<ProcessTransaction__c> PTtoInsert = new List<ProcessTransaction__c>();
        for (Id oppId : oppIdsToName.keySet()) {
            String queryId = '&QueryId=' + Label.OrderDocumentCongaQueryParameter + '&OFN=' + oppIdsToName.get(oppId) + '&Id=' + oppId + '&DS7=11' + '&DefaultPDF=1' + '&APIMODE=6' + '&AWD=1';
            String endpoint = coreEndpoint + queryId;

            HttpResponse response = CongaDocumentGenerationHandler.httpCalloutforDocumentGeneration(endpoint, CongaDocumentGenerationHandler.SESSION_ID);
            if (response.getStatusCode() == 200) {
                opp2CVIdMap.put(Id.valueOf(response.getBody()), oppId);
            } else {
                ProcessTransaction__c pt = UtilityController.createProcessTransactionRecord('ORDERFORM - Conga http Callout', response.getStatus(), String.valueOf(response.getStatusCode()), oppId);
                PTtoInsert.add(pt);
            }
        }
        if(!PTtoInsert.isEmpty()) {
            insert PTtoInsert;
        }
        if (opp2CVIdMap.isEmpty()) return;
        Boolean connectDocumentToExistingFile = Label.OrderDocument_ConnectToExisting_Document == 'true' ? true : false;
        CongaDocumentGenerationHandler.createCDLCVforCongaDocuments(opp2CVIdMap, 'TASTEBILAG%', connectDocumentToExistingFile);
        // Send notifications to the user that set opp to closed won when documents are generated and to the owner if not same person
        CustomNotificationType notificationType = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Order_Document_Created'];
        if (notificationType == null) return; // Custom Notification missing so skip the notifications
        for (Opportunity opp : [SELECT Id, Name, OwnerId FROM Opportunity WHERE Id IN :opp2CVIdMap.values()]) {
            // Using Custom Labels so they will be translated
            String title = System.Label.Order_Document_Notification_Title;
            String body = 'TASTEBILAG - ' + opp.Name + '.pdf ' + System.Label.Order_Document_Notification_Body + ' ' + opp.Name;
            Set<String> recipient = new Set<String>();
            recipient.add(opp.OwnerId);
            recipient.add(UserInfo.getUserId());
            CongaDocumentGenerationHandler.sendCustomNotification(opp.Id, recipient, notificationType.Id, title, body);
        }
    }
}