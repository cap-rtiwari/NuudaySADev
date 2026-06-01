/* Author :Srinath - Accenture, Uday
*  Date   :12/Dec/2019
*  Purpose:Validate if only one Access Average Price Log and only one Mobile Average Price Log exists for a given opportunity.
*/
trigger PriceLogTrigger on Price_Log__c (before insert, before update) {
    TriggerDispatcher.Run(new PriceLogTriggerHandler());
}