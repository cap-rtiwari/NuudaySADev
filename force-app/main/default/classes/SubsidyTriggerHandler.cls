/*********************************************************************************************************************
* Author    		: Abhilash P G
* Date      		: 9th November, 2020
* Description      : Trigger handler for Subsidy Trigger
**********************************************************************************************************************/
public class SubsidyTriggerHandler extends TriggerHandler{
    
    // The variables of the records in the trigger context
    private List<Subsidy__c> newList;  
    private Map<Id,Subsidy__c> newMap;  
    private Map<Id,Subsidy__c> oldMap;  
    
    // In the constructor you populate the variables with the records
    public SubsidyTriggerHandler() {
        this.newList = (List<Subsidy__c>) Trigger.new;
        this.oldMap = (Map<Id, Subsidy__c>) Trigger.oldMap;
        this.newMap = (Map<Id, Subsidy__c>) Trigger.newMap;
    }

    public override void beforeInsert() {
        // Validate if the Opportunity has an existing Subsidy for SMB Customers.
        SubsidyProcessHelper.validateForSingleSubsidyPerOpportunity(newList);
    }
    
    public override void afterInsert() {
        // Create Subsidy line items for Opportunity Products on insert.
        SubsidyProcessHelper.createSubsidyLineItemOnSubsidyInsert(newList);
    }

    public override void beforeUpdate() {
        List<Subsidy__c> subsidyLimitChangeList = new List<Subsidy__c>();
        // Validate if the Subsidy limit is changed for Standard or Non Standard subsidy.
        for(Subsidy__c sb :newList){
            if(sb.Standard_Subsidy_Limit__c != oldMap.get(sb.Id).Standard_Subsidy_Limit__c ||
                   sb.Non_Standard_Subsidy_Limit__c != oldMap.get(sb.Id).Non_Standard_Subsidy_Limit__c){
                    subsidyLimitChangeList.add(sb);
                }
        }
       SubsidyProcessHelper.updateOnSubsidyLimitChange(subsidyLimitChangeList);
    }

    public override void afterUpdate() {
        // Create Subsidy line items for Opportunity Products on insert.
        SubsidyProcessHelper.calculateSubsidyPerSubscriptionOnSLI(newMap,oldMap);

        // Unlock the Subsidy record when Status changes from Approved to New.
        List<Subsidy__c> statusChangeSubsidyList = new List<Subsidy__c>();
        for(Subsidy__c sb :newList){
            if(sb.Status__c == 'New' && oldMap.get(sb.Id).Status__c == 'Approved'){
                statusChangeSubsidyList.add(sb);
            }
        }
        UtilityController.unlockSObjectRecords(statusChangeSubsidyList, 'Subsidy record Unlock', false);
    }

}