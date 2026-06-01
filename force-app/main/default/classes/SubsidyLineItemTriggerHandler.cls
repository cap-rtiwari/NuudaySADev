/*********************************************************************************************************************
* Author    		: Abhilash P G
* Date      		: 9th November, 2020
* Description      : Trigger handler for SubsidyLintItem Trigger
**********************************************************************************************************************/
public class SubsidyLineItemTriggerHandler extends TriggerHandler{
    
    // The variables of the records in the trigger context
    private List<Subsidy_Line_Item__c> newList;
    
    // In the constructor you populate the variables with the records
    public SubsidyLineItemTriggerHandler() {
        this.newList = (List<Subsidy_Line_Item__c>) Trigger.new;
    }
    
    
    public override void beforeInsert() {
        List<Subsidy_Line_Item__c> SMBSLIList = new List<Subsidy_Line_Item__c>();
        for(Subsidy_Line_Item__c sli :newList){
            if(sli.RecordTypeId == SubsidyProcessHelper.getSMBSubsidyLineItemRecordtype()){
            	SMBSLIList.add(sli);
            }
        }

        SubsidyProcessHelper.calculateSubsidyAmount(SMBSLIList,'insert');

    }

    public override void beforeUpdate() {
        List<Subsidy_Line_Item__c> SMBSLIList = new List<Subsidy_Line_Item__c>();
        for(Subsidy_Line_Item__c sli :newList){
            if(sli.RecordTypeId == SubsidyProcessHelper.getSMBSubsidyLineItemRecordtype()){
                SMBSLIList.add(sli);
            }
        }

        SubsidyProcessHelper.calculateSubsidyAmount(SMBSLIList,'update');
    }

    public override void beforeDelete() {

        SubsidyProcessHelper.preventDeleteOfSubsidyLineItems(newList);
    }

  

}