/**
 * @description       : Make Service Contacts inactive, if they have not been updated in the past N days 
 *                      and if all of their relevant child relations defined in Custom Metadata Contact_deactivation_relation__mdt 
 *                      have not been updated in the past N days
 *                      N is defined in Custom Setting GlobalConfig__c.Contact_deactivation_days_limit__c
 * @author            : Lars Østergaard
 * @group             : 
 * @last modified on  : 07-20-2020
 * @last modified by  : Lars Østergaard
 * Modifications Log 
 * Ver   Date           Author            Modification
 * 1.0   09-Juli-2020   Lars Østergaard   Initial Version, SFT-1172
**/
public without sharing class ServiceContactDeactivationBatch implements Database.Batchable<sObject>{
    public Database.QueryLocator start(Database.BatchableContext bc){
        String query = 'SELECT Id'
                        + ' FROM Contact'
                        + ' WHERE ' + dateFieldForScope() + ' < LAST_N_DAYS:' + daysLimitForScope()
                        + ' AND Created_by_assisted_contact_creation__c = true'
                        + ' AND Inactive__c = false';

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Contact> scope){
        //get the relations to check and add them to String list, as they must be Strings to be used in the getObjects() method later 
        List<Contact_deactivation_relation__mdt> objectsToConsider = new List<Contact_deactivation_relation__mdt>([SELECT MasterLabel FROM Contact_deactivation_relation__mdt]);
        List<String> objectsToConsiderString = new List<String>();
        for(Contact_deactivation_relation__mdt cdr : objectsToConsider){
            objectsToConsiderString.add(cdr.MasterLabel);
        }

        //Construct query to get all the child records according to what is configured in Custom Metadata
        String query = 'SELECT Id';
        for(Contact_deactivation_relation__mdt cdr : objectsToConsider){
            query += ', (SELECT Id'
                        + ' FROM ' + cdr.MasterLabel
                        + ' WHERE ' + dateFieldForScope() + ' = LAST_N_DAYS:' + daysLimitForScope() + ')';
        }
        query += ' FROM Contact WHERE Id IN :scope';
        
        //will contain ids of the Contacts to make inactive
        List<Id> limitedScopeList = new List<Id>();

        //loop through all the Contacts
        for(SObject con : Database.query(query)){
            Boolean hasChildObjectReferences = false;
            //loop through the child relations for each Contact
            for(String childObject : objectsToConsiderString){
                //if there is any child relations in the query result, then Contact should not be made inactive
                if(con.getSObjects(childObject) != null){
                    hasChildObjectReferences = true;
                    break;
                }
            }
            //if there are no child relations in the query result it is part of scope to make inactive
            if(!hasChildObjectReferences){
                limitedScopeList.add(con.Id);
            }
        }
        
        if(!limitedScopeList.isEmpty()){
            //get the Contacts to make inactive - this cannot be done in the query that returns SObjects records, it must be done on Contact records 
            List<Contact> contactsToUpdateList = new List<Contact>([SELECT Id, Inactive__c FROM Contact WHERE Id IN :limitedScopeList]);
            for(Contact con : contactsToUpdateList){
                con.Inactive__c = true;
            }
            //save the inactive Contacts and process any errors
            Database.SaveResult[] srList = Database.update(contactsToUpdateList, false);
            Care_Util.processResults(srList, contactsToUpdateList);
        }
    }
    
    public void finish(Database.BatchableContext bc){
    }

    //in test scope we use CreatedDate instead of LastModifiedDate, as LastModifiedDate cannot be manipulated back in time
    private String dateFieldForScope(){
        return Test.isRunningTest() ? 'CreatedDate' : 'LastModifiedDate';
    }

    //in test scope we use 0, as that is "today" for the limit, to make time manipulation simpler
    private Integer daysLimitForScope(){
        return Test.isRunningTest() ? 0 : Integer.valueOf(GlobalConfig__c.getOrgDefaults().Contact_deactivation_days_limit__c);
    }
}