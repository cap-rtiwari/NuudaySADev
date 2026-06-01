/*********************************************************************************************************************
* Author    :Srinath Vallab
* Date      :7th May, 2019
* Purpose   :Contains helper methods to be called as part of Care Implementation.

Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Srinath Vallab            7/May/2019          Original Version
* Kristian Hede             13/Jun/2019         Added reopenedBeforeThreshold SFT-1493 (Reopen case within 4 days from closed)
* Lars Østergaard			25/Feb/2020			SFT-2854: Removed/commented out system.debug
**********************************************************************************************************************/
public class Care_Util {
    /*
    *   Method      :processResults
    *   Purpose     :To process the results after insert or update. This method will insert process transaction records if there is any exception.
    */
    public static void processResults(Database.SaveResult[] srList,list<sObject> sObjectsUpdated){
        // Processing errors in deletion
        list<ProcessTransaction__c> errorlogsToInsert = new list<ProcessTransaction__c>();
        for(Integer i = 0;i<srList.size();i++) {
            Database.SaveResult dr = srList[i];
            if (!dr.isSuccess()){
                // Operation failed, so get all errors                
                for(Database.Error err : dr.getErrors()) {
                    // Add the error transaction as a ProcessTransaction record
					ProcessTransaction__c  pt = UtilityController.createProcessTransactionRecord('Salesforce Care',err.getMessage(),String.valueOf(err.getStatusCode()),sObjectsUpdated[i].Id);
                    errorlogsToInsert.add(pt);
                }
            }
        }
        //Inserting error records in the process transaction object.
        if(!errorlogsToInsert.isEmpty()){
            insert errorlogsToInsert;
        }
    }
    
    /*
    *   Method      :reopenedBeforeThreshold
    *   Purpose     :Evaluates whether or not a case has been reopened within a certain threshold or not. This evaluation is done using business hours
    *   @return     :Returns true if the case was reopened within the threshold value or no case handling history records were found for the case, and false otherwise. 
    *                   This evaluation is done using business hours
    *   @cases      :List of reopened cases to be processed
    *   @threshold  :Threshold for how long a case should be closed for. It's set in business hours
    */
    public static Map<Id, Boolean> reopenedBeforeThreshold(List<Case> cases, Decimal threshold) {
        system.debug('Entered reopenedBeforeThreshold');
        //Return results
        Map<Id, Boolean> caseResults = new Map<Id, Boolean>();
        //Millisecond per hour is 3.600.000
        Long msPerHour = 3600000;
        //Calculcate threshold value in milliseconds
        Long thresholdInMs = msPerHour * (Long)threshold;
        
        //Initialize all results to true for all cases
        Set<Id> caseIds = (new Map<Id,SObject>(cases)).keySet();
        for(Id caseId : caseIds) {
            caseResults.put(caseId, true);
        }
        
        //Get the latest closed date for all cases
        List<AggregateResult> caseAndClosedDates=[Select Case__c,MAX(CreatedDate) maxDate, MAX(Case__r.BusinessHoursId) businessHoursId
                                                  from Case_Handling_History__c 
                                                  where Case__c IN :caseIds AND Status__c = 'Closed' 
                                                  group by Case__c];
        
        //Evaluate the threshold for each case, and overwrite the return results
        for(AggregateResult caseAndClosedDate : caseAndClosedDates) {
            Id caseId = (Id)caseAndClosedDate.get('Case__c');
            Id businessHoursId = (Id)caseAndClosedDate.get('businessHoursId');
            DateTime latestClosedDate = (DateTime)caseAndClosedDate.get('maxDate');
            
            //Get diff in Milliseconds, using BusinessHours, and evaluate the results
            Long businessHoursDiffInMs = System.BusinessHours.diff(businessHoursId, latestClosedDate, System.Datetime.now());
            caseResults.put(caseId, (businessHoursDiffInMs < thresholdInMs));
            
            //Debug logs
            /*
            system.debug('reopenedBeforeThreshold threshold in ms: ' + thresholdInMs);
            system.debug('reopenedBeforeThreshold businessHoursDiffInMs in ms: ' + businessHoursDiffInMs);
            system.debug('reopenedBeforeThreshold latestCloseDate : ' + latestClosedDate);
            system.debug('reopenedBeforeThreshold DateTime.now() : ' + System.Datetime.now());
			*/
        }
        return caseResults;
    }
}