/* Author:  Nicky Torstensson
 * Date:    24-09-2019
 * Purpose: Contains methods, which runs on account campaign members. 
 *          Importantly, does not contain methods, which are run by an account campaign member trigger.
 *          Only contains methods, which are called from other apex classes.
 */ 

public without sharing class AccountCampaignMemberService {
    
    /* Scenario: An ACM record is rescheduled (Rescheduled Time set)
     * Then the priority is lowered (medium) until shortly before the Rescheduled Time
     * Then this method updates the ACM record's Priority to Urgent and Status to New
     * Important: The scheduled job, which references this method should run more often than xMinutesInTheFuture
     */ 
    public void updateAcmsCloseToRescheduledTime(){
        // The query gets all ACMs, which are upcoming for the rescheduled time
        DateTime now = System.now();
        Integer xMinutesInTheFuture = 11;
        DateTime aBitInTheFuture = now.addMinutes(xMinutesInTheFuture);
        
        List<Account_Campaign_Member__c> acms = [SELECT Id, Status__c, Priority__c FROM Account_Campaign_Member__c 
                                                 WHERE RescheduledTime__c <=: aBitInTheFuture AND RescheduledTime__c >: now 
                                                 AND Status__c =: Dictionary.ACM_STATUS_RESCHEDULED];
        
        // We go through each record and set the values
        for (Account_Campaign_Member__c acm : acms){
            acm.Status__c = Dictionary.ACM_STATUS_PLANNED;
            if(acm.Priority__c == Dictionary.ACM_PRIORITY_MEDIUM){
            acm.Priority__c = Dictionary.ACM_PRIORITY_URGENT;
            }
        }
        
        update acms;
    }
}