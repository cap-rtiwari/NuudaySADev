/*********************************************************************************************************************
* Author    :Frederik Nissen, Robbert Dekker
* Date      :25 April, 2019
* Purpose   :Controller for NotificationBanner cmp - Used to query records for specific conditions
Specified by Design Attributes of NotificationBanner cmp
********************************************************************************************************************/
public with sharing class NotificationBanner {
    private static Integer numOfRecords;
    
    @AuraEnabled
    public static Integer getNumOfRecords(string sObj, string condition, string lookupFieldName, string recordId){
        
        //SOQL injection prevention
        sObj = string.escapeSingleQuotes(sObj);
        lookupFieldName = string.escapeSingleQuotes(lookupFieldName);
        recordId = string.escapeSingleQuotes(recordId);
        
        //Try to concatenate SOQL query from Lightning record page configuration and subsequently run.
        try {
            String queryString = 'SELECT count() FROM ' + sObj + ' WHERE  ' + condition + ' AND ' + lookupFieldName + ' =  \'' + recordId + '\'';
            system.debug('QueryString: ' + queryString);
            numOfRecords = Database.countQuery(queryString); //Returns count of records and assigns to variable.
            
        } catch (QueryException ex) {
            system.debug('Query Exception in NotificationBanner: '+ex); //Debugging
        }
        return numOfRecords; //Returns the count of records variable to Lightning Component NotificationBanner that called this class.
    }
    
    @AuraEnabled
    public static Subsidy__c getSubsidyRecordDetails(string recordId){
        List<Contract> contractRec = [Select Id,SBQQ__Opportunity__c from Contract where Id = :recordId and SBQQ__Opportunity__c != null LIMIT 1];
        if(contractRec.size() > 0){
            List<Subsidy__c> sub = [Select Id,Name,Non_Standard_Subsidy_Amount_Entered__c,Status__c from Subsidy__c where Opportunity__c = :contractRec[0].SBQQ__Opportunity__c limit 1];
            if(sub.size() > 0){
                return sub[0];
            }else{
                return null;
            }
            
        }else{
            return null;
        }
        
        
    }
    
}