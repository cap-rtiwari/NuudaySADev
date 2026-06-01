/*********************************************************************************************************************
* Author    :Kristian Hede
* Date      :19th August, 2019
* Purpose   :Uses the standard BusinessHours.diff method to calculate the elapsed time on a Case Handling History record,
			also taking the business hours and holidays into account.

Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Kristian Hede	            19/August/2019      Original Version, SFT-1519
**********************************************************************************************************************/
public class CaseHandlingHistoryUpdateBH {
    @InvocableMethod(label='Update elapsed time business hours' description='Updates the elapsed time in business hours on the Case Handling History records for the case')
    public static void updateElapsedTime(List<Case> cases) {
        Set<Id> caseIds = (new Map<Id,SObject>(cases)).keySet();
        List<Case_Handling_History__c> caseHandlingHistoriesUpdate = new List<Case_Handling_History__c>();
        /* SFT-2206 Optimization
        	List<Case_Handling_History__c> caseHandlingHistories = [SELECT Id, Case__c, Case__r.Entitlement.BusinessHoursId, Elapsed_Time_BusinessHours_Mins__c, Start_Time__c, End_Time__c FROM Case_Handling_History__c WHERE Case__c in :caseIds AND End_Time__c != null AND Elapsed_Time_BusinessHours_Mins__c = null];
		*/

        //Get all Case Handling History records for cases, where the elapsed time business hours is not set, and it's not the latest one (End time != null)
        //For each Case Handling History record, calculate the elapsed time with business hours. Divide by 60000 to get minutes from miliseconds
        if(!caseIds.isEmpty()){
            for(Case_Handling_History__c caseHandlingHistory : [SELECT Id, Case__c, Case__r.Entitlement.BusinessHoursId, Elapsed_Time_BusinessHours_Mins__c, Start_Time__c, End_Time__c FROM Case_Handling_History__c WHERE Case__c in :caseIds AND End_Time__c != null AND Elapsed_Time_BusinessHours_Mins__c = null]) {
                if(caseHandlingHistory.Case__r.Entitlement.BusinessHoursId != null) {
                    caseHandlingHistory.Elapsed_Time_BusinessHours_Mins__c = Math.round((BusinessHours.diff(caseHandlingHistory.Case__r.Entitlement.BusinessHoursId, caseHandlingHistory.Start_Time__c, caseHandlingHistory.End_Time__c))/60000.0);
                    caseHandlingHistoriesUpdate.add(caseHandlingHistory);
                }
            }
        }
        try{
            update caseHandlingHistoriesUpdate;
        }catch(Exception e){
            System.debug('Error updating the Case Handling History: '+e);
        }
    }
}