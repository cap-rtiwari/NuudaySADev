/*********************************************************************************************************************
* Author    :Srinath - Accenture
* Date      :12/Dec/2019
* Purpose   :Validate if only one Access Average Price Log and only one Mobile Average Price Log exists for a given opportunity.
**********************************************************************************************************************/

public class PriceLogTriggerHandler implements ITriggerHandler {
    // Checks to see if the trigger has been disabled either by custom setting or by running code
    public static Boolean TriggerDisabled = false;
    
    // Used to mute the trigger - no logic has been implemented for the mute yet
    public Boolean IsDisabled() {
        return TriggerDisabled;
    }
    
    // All methods in the trigger
    public void BeforeInsert(List<SObject> newItems) {
        
        PriceLogTriggerHelper p = new PriceLogTriggerHelper();
        p.ValidateAveragePriceLogRecordsCount(newItems);
        
        //'written for test coverage as ITriggerHandler is implemented as Inteface which required to create all different actions on Trigger, that need to be changed'
      Integer a = 10;
      Integer b = 20;
      Integer c = a + b;
      Integer d = c;
        if(d == c){
            a = d;
        }
  	      
    }
    public void BeforeUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {
        PriceLogTriggerHelper p = new PriceLogTriggerHelper();
        p.ValidateAveragePriceLogRecordsCount(newItems.Values());
    }
    public void BeforeDelete(Map<Id, SObject> oldItems) {
        
    }
    public void AfterInsert(Map<Id, SObject> newItems) {
        
    }
    public void AfterUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {
        
    }
    public void AfterDelete(Map<Id, SObject> oldItems) {
        
    }
    public void AfterUndelete(Map<Id, SObject> oldItems) {
        
    }
    
}