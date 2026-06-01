/*********************************************************************************************************************
* Author    :Vinay Tej
* Date      :December, 2018
* Purpose   :Contains the customer care custom milestone timer calculation for case milestones.

Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Vinay Tej                 ?/Dec/2018          Original Version, SFT-1432
* Kristian Hede             13/Jun/2019         Refactoring and SFT-1493 (Reopen case within 4 days from closed)
* Lars Østergaard			25/Feb/2020			SFT-2854: Removed/commented out system.debug
* Lars Østergaard           26/Jun/2020         SFT-3655: Rewrote most of the class to now return correct values, which is the time from CaseMilestone StartDate to EndDate
*                                               More documentation on this functionality on Wiki: https://wiki.tdc.dk/x/0fgUEw
* Lars Østergaard           22/Juli/2020        SFT-3757: Moved several parts into seperate private methods to and rewrote class to correctly consider 
*                                               certain re-open scenarios as described in the jira ticket
**********************************************************************************************************************/
global without sharing class CustomerCareMilestoneTimeCalculator implements Support.MilestoneTriggerTimeCalculator {   
    
    //max amount of miliseconds between close and re-open dates to be considered 
    private static long reOpenMiliseconds;
    //use the same business hours for all calculations
    private static id businessHoursId;

    global Integer calculateMilestoneTriggerTime(String caseId, String milestoneTypeId){
        calculateReOpenMiliseconds();
        setBusinessHoursId(caseId);

        //Get related Case Handling History records to make sure we can get all the right CaseMilestone records later
        List<Case_Handling_History__c> chhList = new List<Case_Handling_History__c>([SELECT Id, Status__c, Case_Cycle_ID__c, CreatedDate 
                                                                                    FROM Case_Handling_History__c
                                                                                    WHERE Case__c = :CaseId
                                                                                    ORDER BY CreatedDate DESC]);

        //Will hold the index of the oldest re-opened chh record to consider. Default set to the oldest index
        Integer oldestIndexToConsider = chhList.size() - 1;
        //Will hold the index of the closed chh record prior to re-opening
        Integer priorClosedIndex;
        
        if(!chhList.isEmpty()){
            //Loop through chh records from newest to oldest
            for(Integer i = 0; i < chhList.size(); i++){
                //If Status is Re-opened or New then save the first occurence of Re-opened or New index within the same Case_Cycle_ID__c
                if(chhList[i].Status__c == Label.Status_Re_opened || chhList[i].Status__c == Label.Status_New){
                    oldestIndexToConsider = oldestIndexWithSameStatusAndCaseCycleId(i, chhList);
                }
                //If Status is Closed then save the first occurence of Closed index within the same Case_Cycle_ID__c
                else if(chhList[i].Status__c == Label.Status_Closed && oldestIndexToConsider != (chhList.size() - 1)){
                    priorClosedIndex = oldestIndexWithSameStatusAndCaseCycleId(i, chhList);
                    //If it is not re-opened within the threshold then stop looping
                    if(!isReOpenedWithinThreshold(chhList, oldestIndexToConsider, priorClosedIndex)){
                        break;
                    }
                }
            }
        }
		Integer minutesElapsed;
        if(!chhList.IsEmpty())
        minutesElapsed = minutesElapsed(caseId, chhList[oldestIndexToConsider].CreatedDate);
        //Value to return
        Integer minutesToTarget;

        //On re-open a new CaseMilestone record is created with StartDate = Re-open time
        //If this happened before threshold we need to substract already elapsed time
        //If this happened after threshold or if it was never re-opened we count from scratch using MinutesToCompleteMilestone__c
        //If the Case was never re-opened, then also count from scratch using MinutesToCompleteMilestone__c        
        if(minutesElapsed != null) {
            minutesToTarget = defaultMinutesToComplete(milestoneTypeId) - minutesElapsed;
        }
        else {
            minutesToTarget = defaultMinutesToComplete(milestoneTypeId);
        }

        //If the timerResult is less than 1 then return 1, as only positive Integers are supported as return value
        return minutesToTarget > 0 ? minutesToTarget : 1;
    }

    /**
    * @description: Sets the reOpenMiliseconds based on the defined value in Customer_First_Service_Settings__mdt
    * @author Lars Østergaard | 07-22-2020 
    **/
    private static void calculateReOpenMiliseconds(){       
        //Get the reopen threshold value from the custom metadata settings
        List<Customer_First_Service_Settings__mdt> customerFirstSettings = new List<Customer_First_Service_Settings__mdt>(
                                                                        [SELECT Reopen_Threshold__c 
                                                                        FROM Customer_First_Service_Settings__mdt 
                                                                        WHERE DeveloperName = 'CF_Service_Settings_Default']);
        
        reOpenMiliseconds = (customerFirstSettings[0].Reopen_Threshold__c*3600000).longValue();
    }

    /**
    * @description: Sets businessHoursId equal to the BusinessHours related to the Case
    * @author Lars Østergaard | 07-22-2020 
    **/
    private static void setBusinessHoursId(String caseId){
        //The BusinessHoursId is needed to calculate if threshold
        List<Case> businessHoursIdsList = new List<Case>([SELECT BusinessHoursId FROM Case WHERE Id = :caseId]);
        if(!businessHoursIdsList.isEmpty()){
            businessHoursId = businessHoursIdsList[0].BusinessHoursId;
        }
    }

    /**
    * @description: Returns the chhList index of the oldest chh record with the same Case_Cycle_ID__c and Status__c as startIndex
    *               This ensures that if chh records was created was created after the close or re-open happened, but those were
    *               not created due to Status change on the Case, we consider the correct chh record
    * @author Lars Østergaard | 07-22-2020 
    **/
    private static Integer oldestIndexWithSameStatusAndCaseCycleId(Integer startIndex, List<Case_Handling_History__c> chhList){
        String statusToCheck = chhList[startIndex].Status__c;
        String cycleIdToCheck = chhList[startIndex].Case_Cycle_ID__c;
        Integer oldestIndex = startIndex;
        for(Integer i = startIndex + 1; i < chhList.size(); i++){
            if(chhList[i].Status__c == statusToCheck && chhList[i].Case_Cycle_ID__c == cycleIdToCheck){
                oldestIndex = i;
            }
            else{
                Break;
            }
        }
        return oldestIndex;
    }
    
    /**
    * @description: Returns true if re-open happened within threshold defined in reOpenMiliseconds, counting in BusinessHours
    * @author Lars Østergaard | 07-22-2020 
    **/
    private static Boolean isReOpenedWithinThreshold(List<Case_Handling_History__c> chhList, Integer reOpenedIndex, Integer closedIndex){
        Datetime reopenThreshold = System.BusinessHours.add(businessHoursId, chhList[reOpenedIndex].createdDate, -reOpenMiliseconds);
        return chhList[closedIndex].createdDate >= reopenThreshold ? true : false;
    }

    /**
    * @description: Returns SUM of ActualElapsedTimeInMins for any Completed CaseMilestone records
    *               CaseMilestone records are set to complete when the Case is closed or changes Type/Sub-Type
    * @author Lars Østergaard | 07-22-2020 
    **/
    private static Integer minutesElapsed(String caseId, DateTime dateTimeLimit){
        List<AggregateResult> aggregatedCaseMilestones = new List<AggregateResult>(
                                                            [SELECT SUM(ActualElapsedTimeInMins) minutesElapsed
                                                            FROM CaseMilestone
                                                            WHERE CaseId = :caseId AND IsCompleted = true AND CompletionDate >= :dateTimeLimit]);
        
        List<CaseMilestone> caseMilestoneList = new List<CaseMilestone>([SELECT Id, StartDate, CompletionDate, ActualElapsedTimeInMins FROM CaseMilestone WHERE CaseId = :caseId]);
        
        return !aggregatedCaseMilestones.isEmpty() ? Integer.valueOf(aggregatedCaseMilestones[0].get('minutesElapsed')) : null;
    }


    /**
    * @description: Returns the minutes to complete the Milestone as defined in Case_Milestone_Type__mdt
    * @author Lars Østergaard | 07-22-2020 
    **/
    private static Integer defaultMinutesToComplete(String milestoneTypeId){
        //Get milestone configurations to find MinutesToCompleteMilestone__c
        MilestoneType milestoneType = [SELECT Name FROM MilestoneType WHERE Id=:milestoneTypeId];
        List<Case_Milestone_Type__mdt> caseMilestoneMetaData = new List<Case_Milestone_Type__mdt>([SELECT MinutesToCompleteMilestone__c 
                                                                                                    FROM Case_Milestone_Type__mdt 
                                                                                                    WHERE Label = :milestoneType.Name]);

        return Integer.valueOf(caseMilestoneMetaData[0].MinutesToCompleteMilestone__c);
    }
}