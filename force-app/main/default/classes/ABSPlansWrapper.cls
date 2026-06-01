/*
*    @author Srinath Vallab - Accenture
*    @Date    6/8/2019
*    @Purpose Wrapper to populate data as a table. Table will have ABS plan product records on account record .

*/

public with sharing class ABSPlansWrapper {
    @AuraEnabled
    public String accountRecord{get;set;}
    
    @AuraEnabled
    public Boolean isActive{get;set;}
    
    @AuraEnabled
    public String absName{get;set;}
    
    @AuraEnabled
    public String RecordType{get;set;}
    
    @AuraEnabled
    public String ProductList{get;set;}
    
    @AuraEnabled
    public String AssociationType{get;set;}
    
    @AuraEnabled
    public String SpecialNotes{get;set;}
    
    @AuraEnabled
    public Boolean isDocumentAvailable{get;set;}

    @AuraEnabled
    public String absRecord{get;set;}

    @AuraEnabled
    public String token{get;set;}
    
    public ABSPlansWrapper(Id absRecordId, Id accountId, String token, String absName, Boolean isActive, String RecordType, String ProductList, String AssociationType, Boolean isDocumentAvailable, String SpecialNotes){
        
        this.absName = absName;
        this.absRecord = (string)absRecordId;
        this.accountRecord = (string)accountId;
        this.token = (string)token;
        this.isActive= isActive;
        this.RecordType= RecordType;
        this.ProductList= ProductList;
        this.AssociationType= AssociationType;
        this.isDocumentAvailable= isDocumentAvailable;
        this.SpecialNotes= SpecialNotes;
    }
}