/**********************************************************
Author: Gaurav Kumar
Date: 24 Mar 2021
Description:This is a batch class which deletes the records in bulk 
**********************************************************/
Global class BatchMassDeleteRecord Implements Database.batchable<sobject>{
     global final string query;
     global BatchMassDeleteRecord(string q){
         
          query=q;
     }
   // Retrieve Scope Data for Query
     global Database.QueryLocator start(Database.BatchableContext BC){

      return Database.getQueryLocator(query);
     }
    //Method to execute to delete records in the scope
     global  void execute(Database.BatchableContext BC,List<SObject> scope){
         delete scope;
    
    }
    global void finish(Database.BatchableContext BC){
    }

 }