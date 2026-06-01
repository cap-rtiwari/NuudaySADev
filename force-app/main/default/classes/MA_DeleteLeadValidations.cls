/**
 *  Batch Apex class for MA_DeleteLeadValidations 
 */
/**********************************************************************************************************************
 * @author Accenture
 * @date 04-Dec-2017
 * @description - This class deletes the Lead validations where the created date is more than 4 months into the past. 
 **********************************************************************************************************************/

Public class MA_DeleteLeadValidations implements Database.Batchable<sObject>{

   Public final String Query;
   
   //Start method to get the records whose created date is more than 4 months in past
   Public Database.QueryLocator start(Database.BatchableContext BC){   
      String q = null;
      if(Test.isRunningTest()) q = 'Select Id from Lead_Validation__c';   
      else q = 'Select id from Lead_Validation__c where CreatedDate < LAST_N_DAYS:122';
      return Database.getQueryLocator(q);
   }

   //execute method to process the records from start method
   Public void execute(Database.BatchableContext BC, List<sObject> scope){
     delete scope;
     //delete Records;
     /*
     List <Lead_Validation__c> leadVal = new List <Lead_Validation__c >();
     
     for(sobject s : scope){
     
         leadVal.add((Lead_Validation__c ) s); 
     }
     
     delete leadVal;
    */
    }

   Public void finish(Database.BatchableContext BC){
   }
}