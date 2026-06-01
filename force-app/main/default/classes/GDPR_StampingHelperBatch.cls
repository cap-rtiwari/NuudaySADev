/*
*	Author	:Accenture-Srinath Vallab
*	Date	:21/Feb/2018
*	Purpose	:This batch is to handle the stamping or unstamping of the parent records
*/
global class GDPR_StampingHelperBatch implements Database.Batchable<sObject>{
    global final list<Id> parentIds;
    //stamp_Or_Unstamp takes 'Stamp' or 'UnStamp' if stamping or unstamping logic to be executed respectively.
    global final String stamp_Or_Unstamp;
    global GDPR_StampingHelperBatch(list<Id> parentIds, String stamp_Or_Unstamp){
        this.parentIds=parentIds;
        this.stamp_Or_Unstamp = stamp_Or_Unstamp;
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        string qstr='select id from account limit 1';
        return Database.getQueryLocator(qstr);
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        system.debug('---------in execute method');
        if(stamp_Or_Unstamp == 'Stamp'){
            System.enqueueJob(new GDPR_Stamping(parentIds)); 					
        }else if(stamp_Or_Unstamp == 'UnStamp'){
            System.enqueueJob(new GDPR_UnStamping(parentIds));                    
        }
    }
    
    global void finish(Database.BatchableContext BC){
        system.debug('In finish of GDPR_StampingHelperBatch...');
    }
}