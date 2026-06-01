/*
*   Author  :Accenture-Srinath Vallab // Mads Dupont Heidemann (Fulfillment)
*   Date    :17/OCt/2019 // 11-02-2020 // 
*   Purpose :SFT-2446 - To allow SPOC users to remove a file from the customer agreement record. For this SPOC users are made collaborators for files created on file.
*   Purpose :SFT-2294 - Change: Allow Technical Documentation users to remove files from the Technical Documentation record.
    Purpose :SFT-8601 - Change: Change rules for minimum spend commitment registration when using QT and Docusign - NPSW-18313.
*/

public class ContentDocumentTriggerHandler implements ITriggerHandler {
    
    public static Boolean bBypassTrigger = false; 
    
    //This static parameter is used to override in test class execution.
    public static String chatterGroupNameSPOC = 'SPOC Chatter Group';
    public static String chatterGroupNameTechnicalDoc = 'Technical Documentations Members Group';
    public static String manualCase = 'Manual';

    // Checks to see if the trigger has been disabled either by custom setting or by running code
    public static Boolean TriggerDisabled = false;

    public static List<Case> csLst = new List<Case>();

    public static List<EmailMessage> emList = new List<EmailMessage>();

    public static List<Case> getCaseLst() {
        return csLst;
    }

    public static void setCaseLst(List<Case> cLst) {
        csLst = cLst;
    }

    public static List<EmailMessage> getEmailLst() {
        return emList;
    }

    public static void setEmailLst(List<EmailMessage> emLst) {
        emList = emLst;
    }


    // Used to mute the trigger - no logic has been implemented for the mute yet
    public Boolean IsDisabled() {
        return TriggerDisabled;
    }

    // All methods in the trigger
    public void BeforeInsert(List<SObject> newItems) {
        
        if (ContentDocumentTriggerHandler.bBypassTrigger) { 
            return; 
        }
        
        isValidAttachment(newItems);
    }
    public void BeforeUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {
    }

    public void BeforeDelete(Map<Id, SObject> oldItems) {
    }

    public void AfterInsert(Map<Id, SObject> newItems) {
        shareContentDocuments(newItems.values());
        createCongaDocumentEvent(newItems.values());
        isValidCaseAttachment(newItems.values());
        

        // sObject to new ContentDocumentLink records
        Map<Id, ContentDocumentLink> newCDLMap = new Map<Id, ContentDocumentLink>();
        for (SObject cdl : newItems.values()) {
            newCDLMap.put((Id) cdl.Id, (ContentDocumentLink) cdl);
        }
        System.debug('newCDLMap after population: ' + newCDLMap);
        // Get the Content Document information from the CDL record.
        //List<Id> contentDocIds = new List<Id>();
        List<Id> contentDocQuoteIds = new List<Id>();
        List<Id> contentDocOpportunityIds = new List<Id>();

        String quotePrefix = SBQQ__Quote__c.sObjectType.getDescribe().getKeyPrefix();
        String opportunityPrefix = Opportunity.sObjectType.getDescribe().getKeyPrefix();
        String accountPrefix = Account.sObjectType.getDescribe().getKeyPrefix();

        List<Id> quoteIdList = new List<Id>();
        List<Id> opportunityIdList = new List<Id>();
        Map<Id, Id> cdlAccountMap = new Map<Id, Id>();

        // Check from where document has been referenced
        for (ContentDocumentLink cdl : newCDLMap.values()) {
            //contentDocIds.add(cdl.ContentDocumentId);
            if (String.valueOf(cdl.LinkedEntityId).substring(0, 3) == quotePrefix) {
                quoteIdList.add(cdl.LinkedEntityId);
                contentDocQuoteIds.add(cdl.ContentDocumentId);
            } 

            if (String.valueOf(cdl.LinkedEntityId).substring(0, 3) == opportunityPrefix){
                opportunityIdList.add(cdl.LinkedEntityId);
                contentDocOpportunityIds.add(cdl.ContentDocumentId);
            }
            
            if (String.valueOf(cdl.LinkedEntityId).substring(0, 3) == accountPrefix){
                        cdlAccountMap.put(cdl.Id, cdl.LinkedEntityId);
                    }
        }
        
        // Account
        if(!cdlAccountMap.isEmpty()){   
            System.debug('in account');
            AccountCDLHelper.processDocumentLinks(cdlAccountMap);
        }

        // Opportunity
        if (!opportunityIdList.isEmpty()) {
            Map<Id, ContentDocument> cdMapOpportunity = new Map<Id, ContentDocument>([Select Id, Title from ContentDocument where Id IN :contentDocOpportunityIds]);
            List<ContentVersion> cvList = [SELECT VersionData, FileExtension, Owner.Name, Owner.Email FROM ContentVersion WHERE ContentDocumentId = :cdMapOpportunity.values()  AND IsLatest = true];
            //Removed security enforced
            List<CustomNotificationType> cnType = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Docusign_Access_Document_Signed'];
            List<Id> opportunityIds = new List<Id>();
            List<ContentDocumentLink> updatedCDLListOpp = new List<ContentDocumentLink>();
            List<ContentVersion> cvEmailList = new List<ContentVersion>();
            List<Id> feedList = new List<Id>();

            for (ContentDocumentLink cdl : newCDLMap.values()) {
                if (cdMapOpportunity.get(cdl.ContentDocumentId).Title != null) {
                    if (cdMapOpportunity.get(cdl.ContentDocumentId).Title.contains('Skriveadgang')) {
                        updatedCDLListOpp.add(cdl);
                        opportunityIds.add(cdl.LinkedEntityId);

                        if(cdMapOpportunity.get(cdl.ContentDocumentId).Title.contains(System.label.ConditionMessage) && (String.valueOf(cdl.LinkedEntityId).substring(0, 3) == opportunityPrefix)) {
                            cvEmailList.add(cvList[0]);
                            feedList.add(opportunityIds[0]);
                     }
                    }
                }
            }

            // Send Email
            if(!cvEmailList.isEmpty()) {
                sendEmailToNet(cvEmailList);
            }

            // Create Notification item
            if(!feedList.isEmpty()) {
                createChatterMessage(feedList, cnType);
            }

            if(!updatedCDLListOpp.isEmpty()){

                // Create Technical Document record and add contentdocument
                CreateTechDocFromSignedAccess.createTechDocFromOpportunity(opportunityIds);

                Map<Id, Id> oppIdTechIdMap = new Map<Id, Id>();    
                
                List<Technical_Documentations__c> techDocList = [SELECT Id, Name, Opportunity__c FROM Technical_Documentations__c WHERE Opportunity__c IN :opportunityIds];

                for (Technical_Documentations__c techDocument :techDocList ){
                        oppIdTechIdMap.put(techDocument.Opportunity__c,techDocument.Id);
                }

                 if(!oppIdTechIdMap.isEmpty()) {
                    createContractContentDocumentLink(updatedCDLListOpp, oppIdTechIdMap);
                }
            }
        }

        // Quote
        if (!quoteIdList.isEmpty()) {
            // Create a Map of Content document record to get the Title information.
           // handleMSProductsDocs(quoteIdList);
            Map<Id, ContentDocument> cdMap = new Map<Id, ContentDocument>([Select Id, Title from ContentDocument where Id IN :contentDocQuoteIds]);
            List<Id> quoteIds = new List<Id>();
            List<Id> msQuoteIds = new List<Id>();
            List<Id> X5GQuoteIds = new List<Id>();
            String X5GAdvanceDoc= Label.X5GAdvanceServicesName;
            String MsProductDoc = Label.MsDocTermsofSaleName;
            Map<Id, Id> quoteDocMap = new Map<Id, Id>();
            List<ContentDocumentLink> updatedCDLList = new List<ContentDocumentLink>();
            // Get the Content Document records that are associated to the quote and title of the document is completed(Signed documents)
            for (ContentDocumentLink cdl : newCDLMap.values()) {
                if (cdMap.get(cdl.ContentDocumentId).Title != null) {
                    if (cdMap.get(cdl.ContentDocumentId).Title.contains('completed.pdf')) {
                        updatedCDLList.add(cdl);
                        quoteIds.add(cdl.LinkedEntityId);
                        if(cdMap.get(cdl.ContentDocumentId).Title.contains(MsProductDoc)){
                            msQuoteIds.add(cdl.LinkedEntityId);
                        }
                    }
                    if (cdMap.get(cdl.ContentDocumentId).Title.contains(X5GAdvanceDoc) && String.valueOf(cdl.LinkedEntityId).substring(0, 3) == quotePrefix) {
                        quoteDocMap.put(cdl.LinkedEntityId, cdl.ContentDocumentId);
                    }
                }
            }
        
        if (!updatedCDLList.isEmpty()) {
                // Create the Contract record for the quote with the signed document under quote.
                CreateContractFromSignedQuote.createContractFromQuote(quoteIds);
                // Get the Contract info from quote and create a map.
                Map<Id, Id> quoteIdContractIdMap = new Map<Id, Id>();
                Map<Id, Id> quoteIdOppIdMap = new Map<Id, Id>();

                List<SBQQ__Quote__c> quoteList = [
                        SELECT Id,Product_Groups__c,MSProductQuote__c,SBQQ__Opportunity2__c,Prisaftale_Agreement__c, SBQQ__Opportunity2__r.ContractId,SBQQ__Opportunity2__r.Contract.MSC_Excluded__c, Parent_Products__c,Monthly_Subscription_Price_after_disc__c
                        FROM SBQQ__Quote__c
                        WHERE Id IN :quoteIdList
                ];
                 List<SBQQ__QuoteLineGroup__c> quoteGroupList = [SELECT Id,SBQQ__Quote__c, Campaign_Agreement__c FROM SBQQ__QuoteLineGroup__c where SBQQ__Quote__c IN :quoteIdList];
                 Map<Id, List<SBQQ__QuoteLineGroup__c>> quoteIdToGroupsMap = new Map<Id, List<SBQQ__QuoteLineGroup__c>>();

            for (SBQQ__QuoteLineGroup__c quotelinegroup : quoteGroupList) {
                if (!quoteIdToGroupsMap.containsKey(quotelinegroup.SBQQ__Quote__c)) {
                    quoteIdToGroupsMap.put(quotelinegroup.SBQQ__Quote__c, new List<SBQQ__QuoteLineGroup__c>());
                }
                quoteIdToGroupsMap.get(quotelinegroup.SBQQ__Quote__c).add(quotelinegroup);
            }
            Boolean isMSCExcluded = true;
            // Loop through each quote in the provided list
            for (SBQQ__Quote__c quote : quoteList) {
                
                if(quote.MSProductQuote__c){
                    quoteIdOppIdMap.put(quote.Id, quote.SBQQ__Opportunity2__c);
                }
                
                // Retrieve the associated contract ID from the related opportunity
                Id contractId = quote.SBQQ__Opportunity2__r.ContractId;
                
                // Proceed only if a contract is linked to the quote
                if (contractId != null) {
                    // Map the quote ID to its contract ID for reference
                    quoteIdContractIdMap.put(quote.Id, contractId);
                    
                    // Flag to track whether an MSC record was created for this quote
                    Boolean mscCreated = false;
                    
                    
                    // Get the related quote line groups for this quote
                    List<SBQQ__QuoteLineGroup__c> relatedGroups = quoteIdToGroupsMap.get(quote.Id);
                    
                    // If there are related groups, check each for a campaign agreement
                    if (!relatedGroups.isEmpty()) {
                        for (SBQQ__QuoteLineGroup__c quoteLineGroupRec : relatedGroups) {
                            system.debug('quoteLineGroupRec'+quoteLineGroupRec);
                            // If the group has a campaign agreement, create an MSC record
                            if (quoteLineGroupRec.Campaign_Agreement__c != null) {
                               mscCreated = createMSCRecord(
                                    quoteLineGroupRec.Campaign_Agreement__c,              
                                    contractId,                                   
                                    Double.valueOf(quote.Monthly_Subscription_Price_after_disc__c),
                                    quote.Product_Groups__c                     
                                );                           
                                isMSCExcluded = false;
                            }
                        }
                    }
                    system.debug('mscCreated'+mscCreated +'Prisaftale_Agreement__c'+quote.Prisaftale_Agreement__c);
                    // If no MSC record was created from groups, fall back to quote-level agreement
                    if (!mscCreated && quote.Prisaftale_Agreement__c != null) {
                        mscCreated = createMSCRecord(
                            quote.Prisaftale_Agreement__c,// Agreement from quote
                            contractId,
                            Double.valueOf(quote.Monthly_Subscription_Price_after_disc__c),
                            quote.Product_Groups__c
                        );
                        isMSCExcluded = false;
                    }
                    
                } 
                // If no contract is linked but the quote has a specific parent product type, map it to opportunity
                else if (quote.Parent_Products__c == '[C]') {
                    quoteIdOppIdMap.put(quote.Id, quote.SBQQ__Opportunity2__c);
                }
            }
                if (!quoteIdContractIdMap.isEmpty()) {
                    // Create the Content document of the signed document and associate it to the Contract created.
                    Set<Id> contractList = createContractContentDocumentLink(newItems.values(), quoteIdContractIdMap);
                    if (!contractList.isEmpty()) {
                        // Activate the Contract
                        updateContractStatusToActive(contractList,isMSCExcluded);
                    }
                }
                
                if(!quoteIdOppIdMap.isEmpty()) {
                    System.debug('quoteIdOppIdMap fina' );
                    createContractContentDocumentLink(newItems.values(), quoteIdOppIdMap);
                }
            }

            if(msQuoteIds!=null){
                CDLNotificationHandler.handleMSProductsDocs(msQuoteIds);
            }
            if(!quoteDocMap.keySet().isEmpty()){
                CDLNotificationHandler.handle5GAdvanceDocs(quoteDocMap);
            }
        }

    }
    public void AfterUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {
    }
    public void AfterDelete(Map<Id, SObject> oldItems) {
        unShareContentDocuments(oldItems.values());
    }
    public void AfterUndelete(Map<Id, SObject> oldItems) {
    }
        /**
     * Creates Minimum Spend Commitment (MSC) records based on provided agreements and contract details.
     *
     * @param campaignPriceAgreement  Price agreement from campaign
     * @param prisaftaleAgreement     Price agreement from prisaftale
     * @param contractId              ID of the related contract
     * @param contractAmount          Total contract amount
     * @param productGroups           Associated product groups
     */
    public boolean createMSCRecord(
        String campaignPriceAgreement,
        String contractId,
        Double contractAmount,
        String productGroups
    ) {
        try{
        // Use descriptive variable names and proper casing
        List<Minimum_Spend_Commitment__c> mscRecords = new List<Minimum_Spend_Commitment__c>();
    
        // Query all relevant custom metadata records
        List<PriceAgreement_MSC_mapping__mdt> mappingRecords = [
            SELECT MasterLabel,Price_Agreement_Number__c,
                   MSC_Year1_Percentage__c,
                   MSC_Year2_Percentage__c,
                   MSC_Year3_Percentage__c,
                   Term__c
            FROM PriceAgreement_MSC_mapping__mdt
        ];
    
        for (PriceAgreement_MSC_mapping__mdt mapping : mappingRecords) {         
            String agreementNumber = String.valueOf(mapping.MasterLabel);
             
            // Check if the agreement matches either input
            if (campaignPriceAgreement == agreementNumber) {
                Minimum_Spend_Commitment__c msc = new Minimum_Spend_Commitment__c();
                msc.Contract__c = contractId;
    
                // Calculate MSC values based on percentage and term
                msc.MSC_Year1__c = mapping.MSC_Year1_Percentage__c != null ? ((mapping.MSC_Year1_Percentage__c * contractAmount) / 100) * mapping.Term__c : null;
                msc.MSC_Year2__c = mapping.MSC_Year2_Percentage__c != null ? ((mapping.MSC_Year2_Percentage__c * contractAmount) / 100) * mapping.Term__c : null;
                msc.MSC_Year3__c = mapping.MSC_Year3_Percentage__c != null ? ((mapping.MSC_Year3_Percentage__c * contractAmount) / 100) * mapping.Term__c : null;
    
                msc.Product_Group__c = productGroups;
                mscRecords.add(msc);
            }
        }
    
        // Insert records securely if any were created
        if (!mscRecords.isEmpty()) {
            insert Security.stripInaccessible(AccessType.CREATABLE, mscRecords).getRecords();
            return true;
        }
            return false; // No records created
        }catch(Exception e){
            system.debug('Exception'+e.getMessage());
            return false; // Return false on exception
        }
    }

   
    // Send Email to TDC Net
    public void sendEmailToNet(List<ContentVersion> cvList){
        System.debug('ContentVersion: ' + cvList);
        List<Messaging.SingleEmailMessage> mailList = new List<Messaging.SingleEmailMessage>();
        for(ContentVersion cv: cvList) {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {System.label.Docusign_Access_Document_Signed};
            mail.setToAddresses(toAddresses);
            mail.setSenderDisplayName(System.label.EmailSenderDisplayName);
            mail.setSubject(System.label.EmailSubject);
            mail.setBccSender(false);
            mail.setPlainTextBody(System.label.Textbody1 + ' ' + System.label.Textbody2 + ' ' + cv.Owner.Name + ' (' + cv.Owner.Email + ')');              
            Blob fileData = cv.VersionData;
            Messaging.EmailFileAttachment emlAtt = new Messaging.EmailFileAttachment();
            emlAtt.setFilename(System.label.Filename);
            emlAtt.setBody(fileData);
            mail.setFileAttachments(new Messaging.EmailFileAttachment[] {emlAtt});
            mailList.add(mail);
        }

        try {
        Messaging.sendEmail(mailList);
        } catch(Exception e){
            System.debug('Problem sending Email: ' + e.getMessage());
            
        }

    }

    // Send Notification message to User
    public void createChatterMessage(List<Id> feedList, List<CustomNotificationType> cnType){

        Id userId = Userinfo.getUserId();
        String recordId = feedList[0];
        Messaging.CustomNotification customNotificationObj = new Messaging.CustomNotification();
        customNotificationObj.setBody(System.label.NotificationBody);
        customNotificationObj.setTitle(System.label.NotificationTitle);
        customNotificationObj.setNotificationTypeId(cnType[0].Id);
        customNotificationObj.setSenderId(userId);
        customNotificationObj.setTargetId(recordId);

        try {
            customNotificationObj.send(new Set<String> {userId});
        } catch(Exception e){
            System.debug('Problem sending notification: ' + e.getMessage());
        }
    }


    // Method to publish a platform event Conga_Document_Status__e when a content document is created 
    // under a contract(SFT-5598)
    public void createCongaDocumentEvent(list<ContentDocumentLink> newList) {
        List<Conga_Document_Status__e> cdsEvents = new List<Conga_Document_Status__e>();
        for (ContentDocumentLink cdl : newList) {
            if (Contract.sobjecttype.getDescribe().getKeyPrefix() == String.valueOf(cdl.LinkedEntityId).substring(0, 3) ||
                    SBQQ__Quote__c.sobjecttype.getDescribe().getKeyPrefix() == String.valueOf(cdl.LinkedEntityId).substring(0, 3)) {
                Conga_Document_Status__e cds = new Conga_Document_Status__e();
                cds.Record_id__c = cdl.LinkedEntityId;
                cds.File_Id__c = cdl.ContentDocumentId;
                cdsEvents.add(cds);
            }
        }
        if (cdsEvents.size() > 0) {
            List<Database.SaveResult> results = EventBus.publish(cdsEvents);
        }

    }

    //Helper method to share files inserted on Customer agreement for SPOC chatter group 
    private void shareContentDocuments(list<ContentDocumentLink> newList) {

        // Customer Agreement
        Set<Id> ContentDocumentIdSet = new Set<Id>();
        Set<Id> customerAgreementIdSet = new Set<Id>();

        // Technical Documentation
        Set<Id> TechDocumentIdSet = new Set<Id>();
        Set<Id> TechDocIdSet = new Set<Id>();


        // Get prefix Id from objects 
        Schema.DescribeSObjectResult a = ABSPlan_Product__c.SObjectType.getDescribe();
        String ABSkeyPrefix = a.getKeyPrefix();

        Schema.DescribeSObjectResult b = Technical_Documentations__c.SObjectType.getDescribe();
        String TechkeyPrefix = b.getKeyPrefix();

        for (ContentDocumentLink cdl : newList) {

            // Executing logic only for files of Customer Agreement records
            if (String.valueOF(cdl.LinkedEntityId).subString(0, 3).equalsIgnoreCase(ABSkeyPrefix)) {
                customerAgreementIdSet.add(cdl.LinkedEntityId);

            }

            // Executing logic for files of Technical Documentation records 
            if (String.valueOF(cdl.LinkedEntityId).subString(0, 3).equalsIgnoreCase(TechkeyPrefix)) {
                TechDocIdSet.add(cdl.LinkedEntityId);
            }

        }

        // Customer Agreement
        if (!customerAgreementIdSet.isEmpty()) {
            //Finding if any given customer agreement belongs to secret account
            map<Id, ABSPlan_Product__c> secretCustomerAgreementList = new map<Id, ABSPlan_Product__c>([
                    SELECT Id
                    FROM ABSPlan_Product__c
                    WHERE Id IN :customerAgreementIdSet AND IsSecretAccount__c = true
            ]);
            for (ContentDocumentLink cdl : newList) {

                //Executing logic only for files of Customer Agreement records
                if (String.valueOF(cdl.LinkedEntityId).subString(0, 3).equalsIgnoreCase(ABSkeyPrefix) && !secretCustomerAgreementList.keySet().contains(String.valueOF(cdl.LinkedEntityId))) {
                    ContentDocumentIdSet.add(cdl.ContentDocumentId);
                }

            }
        }

        // Technical Documentation 
        if (!TechDocIdSet.isEmpty()) {

            //Finding if any given Technical Documentation belongs to secret account
            map<Id, Technical_Documentations__c> secretTechDocList = new map<Id, Technical_Documentations__c>([
                    SELECT Id
                    FROM Technical_Documentations__c
                    WHERE Id IN :TechDocIdSet AND Account__r.Secret_Account__c = true
            ]);
            for (ContentDocumentLink tecdl : newList) {

                //Executing logic only for files of Technical Documentation records
                if (String.valueOF(tecdl.LinkedEntityId).subString(0, 3).equalsIgnoreCase(TechkeyPrefix) && !secretTechDocList.keySet().contains(String.valueOF(tecdl.LinkedEntityId))) {
                    TechDocumentIdSet.add(tecdl.ContentDocumentId);
                }

            }
        }

        // Customer Agreement   
        if (!ContentDocumentIdSet.isEmpty()) {

            insertDocument(chatterGroupNameSPOC, ContentDocumentIdSet);

        }

        // Customer Agreement   
        if (!TechDocumentIdSet.isEmpty()) {

            insertDocument(chatterGroupNameTechnicalDoc, TechDocumentIdSet);

        }

    }

    // Generic method for handling the insert of the files
    @TestVisible
    private void insertDocument(String chatterGroup, Set<Id> DocIDset) {

        list<CollaborationGroup> nameChatterGroup = [SELECT id, name FROM CollaborationGroup WHERE name = :chatterGroup LIMIT 1];

        //Fetching all existing shares for given files to the chatter group
        //As there is already share for the chatter group, there is no need to share again
        if (nameChatterGroup.size() > 0) {

            for (ContentDocumentLink ecdl : [
                    SELECT Id, LinkedEntityId, ContentDocumentId
                    FROM ContentDocumentLink
                    WHERE ContentDocumentId IN :DocIDset AND LinkedEntityId = :nameChatterGroup[0].Id
            ]) {
                DocIDset.remove(ecdl.ContentDocumentId);
            }


            // Import the finale list     
            if (!DocIDset.isEmpty()) {
                list<contentdocumentlink> CDLinksToInsert = new list<contentdocumentlink>();

                //Creating shares to files for the chatter group
                for (Id contentDocumentId : DocIDset) {
                    contentdocumentlink cdLink = new contentdocumentlink(ContentDocumentId = contentDocumentId, LinkedEntityId = nameChatterGroup[0].Id, sharetype = 'C');
                    CDLinksToInsert.add(cdLink);
                }

                if (!CDLinksToInsert.isEmpty()) {
                    system.debug('CDLinksToInsert:::' + CDLinksToInsert);
                    insert CDLinksToInsert;
                }
            }
        }


    }

    //Helper method to unshare files on Customer agreement for SPOC chatter group when the given file is removed from the record.
    // Add: For Technical Documentation chatter group users.

    //Helper method to unshare files on Customer agreement for SPOC chatter group when the given file is removed from the record.
    @TestVisible
    private void unShareContentDocuments(list<ContentDocumentLink> deleteList) {


        // Customer Agreements
        Set<Id> ContentDocumentIdSet = new Set<Id>();
        Set<Id> customerAgreementIdSet = new Set<Id>();

        // Technical Documentation
        Set<Id> TechContentDocumentIdSet = new Set<Id>();
        Set<Id> TechDocumentationIdSet = new Set<Id>();

        // Get prefix Id from objects 
        Schema.DescribeSObjectResult a = ABSPlan_Product__c.SObjectType.getDescribe();
        String ABSkeyPrefix = a.getKeyPrefix();

        Schema.DescribeSObjectResult b = Technical_Documentations__c.SObjectType.getDescribe();
        String TechkeyPrefix = b.getKeyPrefix();


        for (ContentDocumentLink cdl : deleteList) {

            //Executing logic only for files of Customer Agreement records
            if (String.valueOF(cdl.LinkedEntityId).subString(0, 3).equalsIgnoreCase(ABSkeyPrefix)) {
                customerAgreementIdSet.add(cdl.LinkedEntityId);
                ContentDocumentIdSet.add(cdl.ContentDocumentId);
            }

            if (String.valueOF(cdl.LinkedEntityId).subString(0, 3).equalsIgnoreCase(TechkeyPrefix)) {
                TechDocumentationIdSet.add(cdl.LinkedEntityId);
                TechContentDocumentIdSet.add(cdl.ContentDocumentId);
            }

        }


        if (!ContentDocumentIdSet.isEmpty()) {

            list<CollaborationGroup> SPOCChatterGroup = [SELECT id, name FROM CollaborationGroup WHERE name = :chatterGroupNameSPOC LIMIT 1];


            //Verifying the chatter group is getting share to content document from other customer agreement. If yes, we should not remove the share (share of file to chatter group)
            for (ContentDocumentLink ecdl : [
                    SELECT Id, LinkedEntityId, ContentDocumentId
                    FROM ContentDocumentLink
                    WHERE ContentDocumentId IN :ContentDocumentIdSet AND LinkedEntityId != :SPOCChatterGroup[0].Id
                    order by LinkedEntityId desc
            ]) {
                system.debug('ecdl::::' + ecdl);
                if (String.valueOf(ecdl.LinkedEntityId).subString(0, 3).equalsIgnoreCase(ABSkeyPrefix)) {
                    ContentDocumentIdSet.remove(ecdl.ContentDocumentId);
                }
            }

            if (!ContentDocumentIdSet.isEmpty()) {

                //As chatter group is not getting share to file from other customer agreement, share to chatter group can be deleted.
                list<ContentDocumentLink> cdlsToDelete = [
                        SELECT Id
                        FROM ContentDocumentLink
                        WHERE ContentDocumentId IN :ContentDocumentIdSet AND LinkedEntityId = :SPOCChatterGroup[0].Id
                ];
                if (!cdlsToDelete.isEmpty()) {
                    system.debug('cdlsToDelete:::' + cdlsToDelete);
                    delete cdlsToDelete;
                }
            }
        }

        if (!TechContentDocumentIdSet.isEmpty()) {

            list<CollaborationGroup> TechChatterGroup = [SELECT id, name FROM CollaborationGroup WHERE name = :chatterGroupNameTechnicalDoc LIMIT 1];

            //Verifying the chatter group is getting share to content document from other customer agreement. If yes, we should not remove the share (share of file to chatter group)
            for (ContentDocumentLink Techcdl : [
                    SELECT Id, LinkedEntityId, ContentDocumentId
                    FROM ContentDocumentLink
                    WHERE ContentDocumentId IN :TechContentDocumentIdSet AND LinkedEntityId != :TechChatterGroup[0].Id
                    order by LinkedEntityId desc
            ]) {

                if (String.valueOf(Techcdl.LinkedEntityId).subString(0, 3).equalsIgnoreCase(TechkeyPrefix)) {
                    TechContentDocumentIdSet.remove(Techcdl.ContentDocumentId);
                }
            }

            if (!TechContentDocumentIdSet.isEmpty()) {

                //As chatter group is not getting share to file from Technical Documentation, share to chatter group can be deleted.
                list<ContentDocumentLink> TechcdlsToDelete = [
                        SELECT Id
                        FROM ContentDocumentLink
                        WHERE ContentDocumentId IN :TechContentDocumentIdSet AND LinkedEntityId = :TechChatterGroup[0].Id
                ];
                if (!TechcdlsToDelete.isEmpty()) {
                    system.debug('cdlsToDelete:::' + TechcdlsToDelete);
                    delete TechcdlsToDelete;
                }
            }
        }

    }

    // Create the Content document of the signed document and associate it to the Contract created.
    @TestVisible
    private static Set<Id> createContractContentDocumentLink(List<ContentDocumentLink> cdlList, Map<Id, Id> quoteIdContractIdMap) {
        List<ContentDocumentLink> contractCdlList = new List<ContentDocumentLink>();
        Set<Id> contIdSet = new Set<Id>();
        for (ContentDocumentLink cdl : cdlList) {
            if (quoteIdContractIdMap.containsKey(cdl.LinkedEntityId)) {
                ContentDocumentLink cdlCreate = new ContentDocumentLink();
                cdlCreate.LinkedEntityId = quoteIdContractIdMap.get(cdl.LinkedEntityId);
                cdlCreate.ContentDocumentId = cdl.ContentDocumentId;
                cdlCreate.ShareType = 'V';
                contractCdlList.add(cdlCreate);
                contIdSet.add(quoteIdContractIdMap.get(cdl.LinkedEntityId));
            }

        }
        if (!contractCdlList.isEmpty()) {
            //insert Security.stripInaccessible(AccessType.CREATABLE, contractCdlList).getRecords();
            insert contractCdlList;
            System.debug(contractCdlList);
        }
        return contIdSet;
    }

    // Activate the Contract record after the document is attached.
    @TestVisible
    private static void updateContractStatusToActive(Set<Id> contIdList,boolean isMSCExcluded) {

        List<Contract> contrList = new List<Contract>();

        if (!contIdList.isEmpty()) {
            for (Id contrID : contIdList) {
                Contract c = new Contract();
                c.Id = contrID;
                c.status = 'Active';
                c.MSC_Excluded__c = isMSCExcluded;
                contrList.add(c);
            }

        }
        if (!contrList.isEmpty()) {
            System.debug(contrList);
            Update Security.stripInaccessible(AccessType.UPDATABLE, contrList).getRecords();
        }
    }

    /**
    * 
    * @description - Method used to validate whether the attachment is valid or not
    * @param - contDocLnk - List of file attachments
    * @return - void
    * 
    */
    @TestVisible
    private void isValidAttachment(List<ContentDocumentLink> contDocLnk) {
        List<String> contDocLnkIdLst = new List<String>();
        List<ContentDocumentLink> tmpContDocLnk = new List<ContentDocumentLink>();
        Map<String, String> caseLinkedEntIdMap = new Map<String, String>();
        List<String> caseManualLst = new List<String>();
        String emlCdl = '';
        String usrCdl = '';

        Set<String> invalidExtensions = getInvalidFileExt();

        Boolean found = false;
        Boolean isEmailtoCase = false;

        if (contDocLnk != null && contDocLnk.size() > 0) {

            for (ContentDocumentLink cd : contDocLnk) {
                contDocLnkIdLst.add(cd.ContentDocumentId);
                if (cd.LinkedEntityId!= null && cd.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Case')
                    caseLinkedEntIdMap.put(cd.LinkedEntityId, cd.ContentDocumentId);

                if (cd.LinkedEntityId!= null && cd.LinkedEntityId.getSObjectType().getDescribe().getName() == 'EmailMessage') {
                    emlCdl = cd.ContentDocumentId;
                }
                if (cd.LinkedEntityId!= null && cd.LinkedEntityId.getSObjectType().getDescribe().getName() == 'User') {
                    usrCdl = cd.ContentDocumentId;
                }
                if (usrCdl != null && emlCdl != null && usrCdl == emlCdl) {
                    isEmailtoCase = true;
                }
            }

            if (!isEmailtoCase) {

                if (!Test.isRunningTest())
                    csLst = [Select id, Origin from Case where id in :caseLinkedEntIdMap.keySet()];
                else
                        csLst = getCaseLst();
                for (Case cs : csLst) {
                    if (cs.Origin == manualCase) {
                        caseManualLst.add(caseLinkedEntIdMap.get(cs.id));
                    }
                }
            }
            if (contDocLnkIdLst.size() > 0 && !isEmailtoCase) {
                List<ContentVersion> cv = [Select id, ContentDocumentId, Title, FileExtension from ContentVersion where ContentDocumentId in :contDocLnkIdLst];
                for (ContentVersion cver : cv) {
                    for (String ext : invalidExtensions) {
                        if (cver.FileExtension != null) {
                            if (found = cver.FileExtension.containsIgnoreCase(ext)) {
                                for (ContentDocumentLink tmpCd : contDocLnk) {
                                    if (cver.ContentDocumentId == tmpCd.ContentDocumentId)
                                        tmpContDocLnk.add(tmpCd);
                                }
                                break;
                            }
                        }
                    }

                }

                if (found) {
                   System.debug('Found in isValidAttachment_found: '+found);
                    for (ContentDocumentLink cdLnk : tmpContDocLnk) {
                        if (cdLnk.LinkedEntityId != null && cdLnk.LinkedEntityId.getSObjectType().getDescribe().getName() == 'EmailMessage') {
                            emlCdl = cdLnk.ContentDocumentId;
                        }
                        if (cdLnk.LinkedEntityId != null && cdLnk.LinkedEntityId.getSObjectType().getDescribe().getName() == 'User') {
                            usrCdl = cdLnk.ContentDocumentId;
                        }
                        if (caseManualLst.contains(cdLnk.ContentDocumentId) || (cdLnk.LinkedEntityId != null && cdLnk.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Case')) {
                            cdLnk.addError(Label.ErrorMessage_InvalidFile);
                            break;
                        }
                        else if (cdLnk.LinkedEntityId != null && cdLnk.LinkedEntityId.getSObjectType().getDescribe().getName() == 'User') {
                            cdLnk.addError(Label.ErrorMessage_InvalidFile);
                            break;
                        }
                        else if (cdLnk.LinkedEntityId.getSObjectType().getDescribe().getName() != 'Case' && cdLnk.LinkedEntityId.getSObjectType().getDescribe().getName() != 'User' && cdLnk.LinkedEntityId.getSObjectType().getDescribe().getName() != 'EmailMessage') {
                            System.debug('MADS');
                            cdLnk.addError(Label.ErrorMessage_InvalidFile);
                            break;
                        }
                    }
                }
            }
        }

    }


    /**
     * 
     * @description - Method used to validate whether the attachment is valid or not for email-to-case scenarios
     * @param - contDocLnk - List of attachments
     * @return - void
     * 
     */
    @TestVisible
    private void isValidCaseAttachment(List<ContentDocumentLink> contDocLnk) {
        Map<Id, Id> emailLinkedEntIdMap = new Map<Id, Id>();
        Set<Id> conIdSet = new Set<Id>();

        Set<String> invalidExtensions = getInvalidFileExt();

        for (ContentDocumentLink cd : contDocLnk) {
            conIdSet.add(cd.ContentDocumentId);
            if (cd.LinkedEntityId!= null && cd.LinkedEntityId.getSObjectType().getDescribe().getName() == 'EmailMessage')
                emailLinkedEntIdMap.put(cd.LinkedEntityId, cd.ContentDocumentId);
        }

        if (!System.isFuture() && !System.isBatch()) {
            boolean callStackLimitExceeded = Limits.getFutureCalls() >= Limits.getLimitFutureCalls();
            if (!callStackLimitExceeded)
                delAttachment (invalidExtensions, emailLinkedEntIdMap, conIdSet);
            else
                    DataBase.executeBatch(new InvalidFilesBatch(invalidExtensions, emailLinkedEntIdMap, conIdSet));
        }
    }

    /**
     * @description - Method used to delete the invalid case attachments
     * @param - csCommSet - Set of Case records, linkedEntIdSet - Set of LinkedEntityIds
     * @return - void
     */
    @TestVisible
    @future
    private static void delAttachment(Set<String> invalidExtensions, Map<Id, Id> emailLinkedEntIdMap, Set<Id> contIdSet) {
        Map<Id, Id> contDocLnkIdMap = new Map<Id, Id>();
        Set<String> contDocLinkedIdSet = new Set<String>();
        Map<String, String> contDelDocIdMap = new Map<String, String>();
        List<ContentDocumentLink> tmpContDocLnk = new List<ContentDocumentLink>();
        Map<Id, Id> emailMsgIdMap = new Map<Id, Id>();
        Map<Id, Id> caseLinkedEntIdMap = new Map<Id, Id>();
        Boolean found = false;

        emList = [SELECT id, ParentID FROM EmailMessage WHERE id in :emailLinkedEntIdMap.keySet()];
       
        for (EmailMessage em : emList) {
            caseLinkedEntIdMap.put(em.ParentId, emailLinkedEntIdMap.get(em.Id));
            emailMsgIdMap.put(emailLinkedEntIdMap.get(em.Id), em.Id);
        }

        csLst = [Select id, Origin from Case where id in :caseLinkedEntIdMap.keySet()];
        
        for (Case cs : csLst) {
            if (cs.Origin != manualCase) {
                contDocLnkIdMap.put(caseLinkedEntIdMap.get(cs.Id), cs.Id);
            }
        }

        if (emailMsgIdMap.size() > 0) {
            List<ContentDocumentLink> contDocLnk = [Select id, LinkedEntityId, ContentDocumentId from ContentDocumentLink where ContentDocumentId in :contIdSet];
            List<ContentVersion> cv = [Select id, ContentDocumentId, Title, FileExtension from ContentVersion where ContentDocumentId in :emailMsgIdMap.keySet()];

            for (ContentVersion cver : cv) {
                for (String ext : invalidExtensions) {
                    if (cver.FileExtension != null) {
                        system.debug('---cver.FileExtension:' + cver.FileExtension);
                        if (found = cver.FileExtension.containsIgnoreCase(ext)) {
                            for (ContentDocumentLink tmpCd : contDocLnk) {
                                if (cver.ContentDocumentId == tmpCd.ContentDocumentId) {
                                    tmpContDocLnk.add(tmpCd);

                                }
                            }
                            break;
                        }
                    }
                }

            }
        }

        if (found) {

            for (ContentDocumentLink cd : tmpContDocLnk) {
                contDocLinkedIdSet.add(contDocLnkIdMap.get(cd.ContentDocumentId));
                contDelDocIdMap.put(emailMsgIdMap.get(cd.ContentDocumentId), cd.ContentDocumentId);
            }

            List<FeedItem> csComNewlst = new List<FeedItem>();

            for (Case cs : [Select Id from case where Id in :contDocLinkedIdSet]) {
                FeedItem fi = new FeedItem();
                fi.Parentid = cs.id;
                fi.type = 'TextPost';
                fi.body = Label.Invalid_CaseFileError;
                csComNewlst.add(fi);
            }

            List<ContentDocumentLink> conDocLst = [Select id, LinkedEntity.Name, ContentDocumentId from ContentDocumentLink where ContentDocumentId in :contDelDocIdMap.values() AND LinkedEntityId in :contDelDocIdMap.keySet()];

            if (csComNewlst.size() > 0) {
                insert csComNewlst;
                delete conDocLst;
            }
        }
    }


    /**
     * @description - Method to fetch the invalid file extensions from Custom metadata type
     * @return - Set of file extensions
     */
    private static Set<String> getInvalidFileExt() {
        List<invalidFileExtensions__mdt> fExtLst = [Select id, FileExtension__c from invalidFileExtensions__mdt];

        Set<String> fExtSet = new Set<String>();

        for (invalidFileExtensions__mdt cdt : fExtLst)
            fExtSet.add(cdt.FileExtension__c);

        return fExtSet;
    }    
}