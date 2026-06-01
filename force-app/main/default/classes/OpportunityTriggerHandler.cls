/*
*   Author  :Accenture-Nicky Torstensson/Sigmar Bjarni Sigurdarson
*   Date    :22/Jan/2020
*/

public class OpportunityTriggerHandler implements ITriggerHandler{
    public static Boolean TriggerDisabled = false;
    
    //Used to mute the trigger - no logic has been implemented for the mute yet
    public Boolean IsDisabled() {
        return TriggerDisabled;
    }
    
    // Generic method to getting the Opportunity objects instead of Sobjects
    private Map<Id, Opportunity> castingMapToMap(Map<Id, SObject> opportunitySobjects){
        Map<Id, Opportunity> opportunityMap = new Map<Id, Opportunity>();
        
        for (Id key : opportunitySobjects.keySet()){
            Opportunity oppty = (Opportunity) opportunitySobjects.get(key);
            opportunityMap.put(key, oppty);
        }
        
        return opportunityMap;
    }
     
    private List<Opportunity> castingMapToList(Map<Id, SObject> opportunitySobjects){
        List<Opportunity> opportunityList = new List<Opportunity>();
        
        for (SObject sobj : opportunitySobjects.values()){
            Opportunity oppty = (Opportunity) sobj;
            opportunityList.add(oppty);
        }
        
        return opportunityList;
    }
    
    // The interface methods
    public void BeforeInsert(List<SObject> newItems) {}
    public void BeforeUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {}
    public void BeforeDelete(Map<Id, SObject> oldItems) {}
    public void AfterInsert(Map<Id, SObject> newItems) {}
    public void AfterUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {
        Map<Id, Opportunity> newMap = castingMapToMap(newItems);
        Map<Id, Opportunity> oldMap = castingMapToMap(oldItems);
        createAccountContractTermInfoRecordsAll(oldMap, newMap);
    }
    public void AfterDelete(Map<Id, SObject> oldItems) {
        List<Opportunity> oldList = castingMapToList(oldItems);
        if (!oldList.isEmpty()) {
            gdprHandleManualOpptyDeletion(oldList);
            gdprHandleGDPRProcessFromTrigger(oldList);   
        }
    }
    public void AfterUndelete(Map<Id, SObject> oldItems) {
        List<Opportunity> newList = castingMapToList(Trigger.newMap);
        if (!newList.isEmpty()) {
            gdprHandleGDPRProcessFromTrigger(newList);   
        }
    }
    
    // The actual methods
    public void gdprHandleManualOpptyDeletion(List<Opportunity> oldList){
        if (!System.isBatch()){
            GDPR_Util.handleManualOppDelete(oldList);
        }
    }
    
    public void gdprHandleGDPRProcessFromTrigger(List<Opportunity> oppList){
        if(Trigger.isUnDelete)
            GDPR_Util.handleGDPRProcessFromTrigger(null, oppList, Trigger.isDelete, Trigger.isUnDelete, Trigger.isAfter);
        else
            GDPR_Util.handleGDPRProcessFromTrigger(oppList, null, Trigger.isDelete, Trigger.isUnDelete, Trigger.isAfter);
    }
    
    public void createAccountContractTermInfoRecordsAll(Map<Id, Opportunity> oldMap, Map<Id, Opportunity> newMap){
        // If the contract terms controller needs to run only once (flag is true), we continue
        if (ContractTermsController.runOnce){
            List<Opportunity> opptyList = new List<Opportunity>();
            
            // If the stage has changed to Closed Won and WOW Categorization is Non Standard, we add the opportunity to a list for processing        
            for (Opportunity newOppty : newMap.values()){
                Opportunity oldOppty = oldMap.get(newOppty.Id);
                if (oldOppty.StageName != newOppty.StageName && 
                    newOppty.StageName == Dictionary.OPPORTUNITY_STAGENAME_CLOSED_WON && 
                    newOppty.WOW_Categorization__c == Dictionary.OPPORTUNITY_WOW_CATEGORIZATION_NON_STANDARD){
                    opptyList.add(newOppty);
                }
            }
            
            // If the list to process is not empty, we create the account contract terms
            if (!opptyList.isEmpty()){
                ContractTermsController.runOnce = FALSE;
                ContractTermsController.createAccountContractTermInfoRecordsAll(opptyList); 
            }
        }
    }
}