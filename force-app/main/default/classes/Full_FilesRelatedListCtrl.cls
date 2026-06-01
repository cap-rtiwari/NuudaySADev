/*
*    @author Srinath Vallab - Accenture
*    @Date    30/8/2019
*    @Purpose Controller for Full_FilesRelatedListCmp which will be used on product overview component.
*/
public with sharing class Full_FilesRelatedListCtrl {

    //Method to fetch files data in the form of wrapper class records.
    @AuraEnabled 
    public static List<Full_ContentDocumentWrapper> fetchContentDocument(String absPlanId){
        system.debug('absPlanId:::'+absPlanId);
        //return [Select id,Title,FileType,CreatedBy.Name,ContentSize From contentDocument LIMIT 1000];
        list<Full_ContentDocumentWrapper> wrapList = new list<Full_ContentDocumentWrapper>();
        for(ContentDocumentLink cdLink: [select id,ContentDocument.Title,ContentDocumentId,ContentDocument.FileType,ContentDocument.CreatedBy.Name,ContentDocument.ContentSize  from ContentDocumentLink where LinkedEntityId  =:absPlanId]){
            wrapList.add(new Full_ContentDocumentWrapper(cdLink.ContentDocumentId,cdLink.ContentDocument.title,cdLink.ContentDocument.FileType, cdLink.ContentDocument.CreatedBy.Name,cdLink.ContentDocument.ContentSize));
        }
        return wrapList;
    }
}