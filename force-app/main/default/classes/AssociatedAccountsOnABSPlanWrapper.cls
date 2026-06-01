/*
*    @author Srinath Vallab - Accenture
*    @Date    25/7/2019
*    @Purpose Wrapper to populate data as a table. Table will have accounts associated to the ABSPlan product record.
*/

public with sharing class AssociatedAccountsOnABSPlanWrapper {
    
    @AuraEnabled
    public String linkUrl{get;set;}
    @AuraEnabled
    public String isPrimaryOrSec{get;set;}
     @AuraEnabled
    public String accountName{get;set;}
    @AuraEnabled
    public String linkName{get;set;}
    public AssociatedAccountsOnABSPlanWrapper(Id accountId,String accountName,String isPrimaryOrSec){
        this.linkUrl = '/'+(string)accountId;
        this.accountName = accountName;
        this.isPrimaryOrSec=isPrimaryOrSec;
        //this.linkName='tempLink';
    }
}