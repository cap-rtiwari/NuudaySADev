/*
*    @author Srinath Vallab - Accenture
*    @Date    2/9/2019
*    @Purpose Wrapper to populate file as a table. Table will have files available on the ABS plan product record.
*/
public with sharing class Full_ContentDocumentWrapper {
    @AuraEnabled
    public Id cdId{get;set;}
    @AuraEnabled
    public String title{get;set;}
    @AuraEnabled
    public String filetype{get;set;}
    @AuraEnabled
    public String createdBy{get;set;}
    @AuraEnabled
    public Integer size{get;set;}
    
    public Full_ContentDocumentWrapper(Id cdId,String title,String filetype,String createdBy, Integer size){
        this.cdId = cdId;
        this.title = title;
        this.filetype = filetype.removeEndIgnoreCase('_X');
        this.createdBy = createdBy;
        this.size = size;
    }
}