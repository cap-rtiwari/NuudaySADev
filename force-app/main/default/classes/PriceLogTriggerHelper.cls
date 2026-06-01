/**
 * @File Name          : PriceLogTriggerHelper.cls
 * @Description        : Trigger helper - has helper methods that will be executed from PriceLogTrigger
 * @Author             : Srinath Vallab
 * @Last Modified By   : Srinath Vallab
 * @Last Modified On   : 12/19/2019, 11:32:03 AM
 * @Modification Log   : 
 * Ver       Date            Author      		    Modification
 * 1.0    12/18/2019   Srinath Vallab     Validate if only one Access Average Price Log and only one Mobile Average Price Log exists for a given opportunity
**/
public class PriceLogTriggerHelper {
    
    Public  void ValidateAveragePriceLogRecordsCount(List<Price_Log__c> newItems){
        //Fetch all parent opportunities with price logs loop over opps and 
        //verify if there is other price log of same record type.If yes, throw error.
        Set<Id> oppIdSet = new Set<Id>();
        Id AvgAccessId = Schema.SObjectType.price_log__c.getRecordTypeInfosByDeveloperName().get('Access_Average_Price_Log').getRecordTypeId(); 
        Id AvgMobileId = Schema.SObjectType.price_log__c.getRecordTypeInfosByDeveloperName().get('Mobile_Average_Price_Log').getRecordTypeId(); 

        for(Price_Log__c priceLog: newItems){
            if(priceLog.Opportunity__c != null){
                oppIdSet.add(priceLog.Opportunity__c);
            }
        }
        // Get all the Price logs associated with the Opportunities.
        Map<Id,List<Price_log__c>> oppPriceLogListMap = new Map<Id,List<Price_log__c>>();
        
        for(Price_log__c prLog :[Select Id,RecordtypeId,Opportunity__c 
                                 From Price_log__c
                                 Where (recordTypeId =:AvgAccessId OR recordTypeId=:AvgMobileId) 
                                 AND Opportunity__c IN :oppIdSet]){
            if(!oppPriceLogListMap.containsKey(prLog.Opportunity__c)){
                oppPriceLogListMap.put(prLog.Opportunity__c, new List<Price_log__c>{prLog});
            }else{
                oppPriceLogListMap.get(prLog.Opportunity__c).add(prLog);
            }
        }
       
        for(Price_Log__c priceLog: newItems){
            if((priceLog.recordTypeId == AvgAccessId || priceLog.recordTypeId == AvgMobileId) && oppPriceLogListMap.containsKey(priceLog.Opportunity__c) && oppPriceLogListMap.get(priceLog.Opportunity__c) != null){
                for(Price_Log__c existingPL : oppPriceLogListMap.get(priceLog.Opportunity__c)){
                    if(priceLog.Id != null && priceLog.Id != existingPL.Id  && existingPL.recordTypeId == priceLog.recordTypeId){
                        priceLog.addError('Opportunity cannot have more than one Access Average OR Mobile Average Price Log');
                    }
                }
            }
        }
    }

}