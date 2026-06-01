/**
 * *Author : Chaitali Mistry
 * SFT-8595 - Docusign nec process for empty sim cards (NPSW-18461)
 * Helper class to process ContentDocumentLinks associated with Accounts.
 * It identifies documents with specific keywords, creates related Technical Documentation records,
 * and manages ContentDocumentLink associations accordingly.
 */
public with sharing class AccountCDLHelper {

    // Constants for ShareType and Visibility
    private static final String SHARE_TYPE_VIEWER = 'V';
    private static final String VISIBILITY_ALL_USERS = 'AllUsers';

    // Keyword used to identify relevant documents
    private static final String DOCUMENT_KEYWORD = 'tomme simkort';

    /**
     * Processes a map of ContentDocumentLink IDs to Account IDs.
     * Creates Technical Documentation records and updates ContentDocumentLink associations.
     *
     * @param docLinkToAccountMap Map of ContentDocumentLink Ids to Account Ids
     */
    public static void processDocumentLinks(Map<Id, Id> docLinkToAccountMap) {
        if (docLinkToAccountMap == null || docLinkToAccountMap.isEmpty()) {return;}

        Map<Id, ContentDocumentLink> linkIdToLinkMap = getDocumentLinks(docLinkToAccountMap.keySet());
        Set<Id> contentDocumentIds = extractDocumentIds(linkIdToLinkMap);

        if (contentDocumentIds.isEmpty()) {return;}

        Map<Id, ContentDocument> contentDocumentMap = getContentDocuments(contentDocumentIds);

        List<Technical_Documentations__c> technicalDocsToInsert = new List<Technical_Documentations__c>();
        List<ContentDocumentLink> newLinksToInsert = new List<ContentDocumentLink>();
        List<Id> linksToDelete = new List<Id>();
        List<Id> documentIdsToLink = new List<Id>();

        prepareInsertData(docLinkToAccountMap, linkIdToLinkMap, contentDocumentMap,
                          technicalDocsToInsert, newLinksToInsert, linksToDelete, documentIdsToLink);

        if (technicalDocsToInsert.isEmpty()) {return;}

        insertTechnicalDocs(technicalDocsToInsert);
        insertNewLinks(technicalDocsToInsert, documentIdsToLink, newLinksToInsert);
        deleteOldLinksAsync(linksToDelete);
    }

    /**
     * Queries ContentDocumentLinks by their IDs.
     *
     * @param linkIds Set of ContentDocumentLink IDs
     * @return Map of ContentDocumentLink ID to ContentDocumentLink record
     */
    private static Map<Id, ContentDocumentLink> getDocumentLinks(Set<Id> linkIds) {
        List<ContentDocumentLink> links = [
            SELECT Id, ContentDocumentId, LinkedEntityId
            FROM ContentDocumentLink
            WHERE Id IN :linkIds
        ];
        Map<Id, ContentDocumentLink> linkMap = new Map<Id, ContentDocumentLink>();
        for (ContentDocumentLink link : links) {
            if (link != null && link.Id != null) {
                linkMap.put(link.Id, link);
            }
        }
        return linkMap;
    }

    /**
     * Extracts ContentDocument IDs from a map of ContentDocumentLinks.
     *
     * @param linkMap Map of ContentDocumentLink records
     * @return Set of ContentDocument IDs
     */
    private static Set<Id> extractDocumentIds(Map<Id, ContentDocumentLink> linkMap) {
        Set<Id> documentIds = new Set<Id>();
        for (ContentDocumentLink link : linkMap.values()) {
            if (link.ContentDocumentId != null) {
                documentIds.add(link.ContentDocumentId);
            }
        }
        return documentIds;
    }

    /**
     * Queries ContentDocuments by their IDs.
     *
     * @param docIds Set of ContentDocument IDs
     * @return Map of ContentDocument ID to ContentDocument record
     */
    private static Map<Id, ContentDocument> getContentDocuments(Set<Id> docIds) {
        return new Map<Id, ContentDocument>(
            [SELECT Id, Title FROM ContentDocument WHERE Id IN :docIds]
        );
    }

    /**
     * Prepares data for inserting Technical Documentation and new ContentDocumentLinks.
     *
     * @param docLinkToAccountMap Map of ContentDocumentLink IDs to Account IDs
     * @param linkMap Map of ContentDocumentLink records
     * @param docMap Map of ContentDocument records
     * @param techDocs List to collect Technical Documentation records
     * @param newLinks List to collect new ContentDocumentLink records
     * @param linksToDelete List to collect IDs of links to delete
     * @param docIdsToLink List to collect document IDs to link
     */
    private static void prepareInsertData(
        Map<Id, Id> docLinkToAccountMap,
        Map<Id, ContentDocumentLink> linkMap,
        Map<Id, ContentDocument> docMap,
        List<Technical_Documentations__c> techDocs,
        List<ContentDocumentLink> newLinks,
        List<Id> linksToDelete,
        List<Id> docIdsToLink
    ) {
        for (Id linkId : docLinkToAccountMap.keySet()) {
            ContentDocumentLink link = linkMap.get(linkId);
            if (link == null) {continue;}

            ContentDocument doc = docMap.get(link.ContentDocumentId);
            if (doc == null || String.isBlank(doc.Title)) {continue;}

            if (doc.Title.toLowerCase().contains(DOCUMENT_KEYWORD)) {
                Id accountId = docLinkToAccountMap.get(linkId);

                Technical_Documentations__c techDoc = new Technical_Documentations__c();
                techDoc.Name = doc.Title.substringBefore('.');
                techDoc.Account__c = accountId;

                techDocs.add(techDoc);
                docIdsToLink.add(doc.Id);
                linksToDelete.add(link.Id);
            }
        }
    }

    /**
     * Inserts Technical Documentation records and handles exceptions.
     *
     * @param docs List of Technical_Documentations__c records to insert
     */
    private static void insertTechnicalDocs(List<Technical_Documentations__c> docs) {
        Database.SaveResult[] results = Database.insert(docs, false);
        UtilityController.handleExceptionOnInsertRecords(
            results,
            'AccountCDLHelper - Technical Document insert on Account'
        );
    }

    /**
     * Inserts new ContentDocumentLinks for the created Technical Documentation records.
     *
     * @param docs List of Technical_Documentations__c records
     * @param docIds List of ContentDocument IDs
     * @param links List to collect new ContentDocumentLink records
     */
    private static void insertNewLinks(
        List<Technical_Documentations__c> docs,
        List<Id> docIds,
        List<ContentDocumentLink> links
    ) {
        for (Integer i = 0; i < docs.size(); i++) {
            ContentDocumentLink link = new ContentDocumentLink();
            link.ContentDocumentId = docIds[i];
            link.LinkedEntityId = docs[i].Id;
            link.ShareType = SHARE_TYPE_VIEWER;
            link.Visibility = VISIBILITY_ALL_USERS;
            links.add(link);
        }

        if (!links.isEmpty()) {
            Database.SaveResult[] results = Database.insert(links, false);
            UtilityController.handleExceptionOnInsertRecords(
                results,
                'AccountCDLHelper - Content Document Link insert on Technical Document'
            );
        }
    }

    /**
     * Deletes old ContentDocumentLinks asynchronously.
     *
     * @param linkIds List of ContentDocumentLink IDs to delete
     */
    private static void deleteOldLinksAsync(List<Id> linkIds) {
        if (linkIds.isEmpty()) {return;}
        try {
             DeleteCDLHandler.deleteLinksAsync(linkIds);
        } catch (Exception ex) {
            System.debug('Error calling future method for deletion: ' + ex.getMessage());
        }
    }
}