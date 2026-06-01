/*********************************************************************************************************************
* Author    : Nicky Torstensson
* Date      : 28th of August 2019
* Purpose   : Holds methods executed in trigger context.
* Purpose   : Read method names for what is done.

* Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Lars Østergaard           11-06-2021          SFT-5182: Changed to use UserService instead of UserUtil
**********************************************************************************************************************/

public class EventTriggerHandler extends TriggerHandler {
    
    // The variables of the records in the trigger context
    private List<Event> newList;
    private List<Event> oldList;
    private Map<Id, Event> oldMap;
    
    // In the constructor you populate the variables with the records
    public EventTriggerHandler() {
        this.newList = (List<Event>) Trigger.new;
        this.oldList = (List<Event>) Trigger.old;
        this.oldMap = (Map<Id, Event>) Trigger.oldMap;
    }
    
    // Here you write, which methods will be used and in which order
    // The content of the methods are written below
    // In here you also specify the order of execution of logic
    public override void beforeInsert() {
        setMAExternalIdOnEventsRelatedToOpptys(newList);
    }
    
    public override void beforeUpdate() {
        setMAExternalIdOnEventsRelatedToOpptys(newList);
    }
    
    public override void beforeDelete() {
        //partnerUsersCannotDeleteEvents(oldList);
    }
    
    /*SFT-8270
    private void partnerUsersCannotDeleteEvents(List<Event> oldList){
        // Partner users are not allowed to delete events.
        // This permission cannot be set on the Partner user profiles.
        // Thus it is made as a trigger validation.
        
        // We get all profile developer names by their ID
        Map<Id, String> mapOfProfileNameById = UserService.getMapOfProfileNamesById();
        String currentUsersProfileName = mapOfProfileNameById.get(UserInfo.getProfileId());
        
        // In priciple we don't need to loop through all events, as there can only be one (the same) user per transaction
        // So if the user has a wrong profile, and is deleting an event, we should throw an error
        // However, it is easier to place the error on the record, thus we do the loop anyway
        for (Event evt : oldList){
            if (currentUsersProfileName == Dictionary.PROFILE_NAME_TDC_PARTNER_USER){
                evt.addError(Label.EventErrorOnPartnerUserDelete);
            }
        }
    }*/
    
    // If events are related to opportunities, then the event's MA_External_Id__c should be equal to that of the related opportunity.
    private void setMAExternalIdOnEventsRelatedToOpptys(List<Event> newEvents){
        Set<Id> opptyIds = new Set<Id>();
        List<Event> eventsRelatedToOpptys = new List<Event>();
        
        // We check all events. If they are related to an opportunity, we add them to a list, and the oppty ids to a set
        for (Event e : newEvents) {
            if(e.WhatId != null && String.valueOf(e.WhatId.getSObjectType()) == 'Opportunity') {
                opptyIds.add(e.WhatId);
                eventsRelatedToOpptys.add(e);
            }
        }
        
        if (!eventsRelatedToOpptys.isEmpty()){
            // Get all opportunities affected
            Map<Id, Opportunity> opptys = new Map<Id, Opportunity>([SELECT Id, MA_External_Id__c FROM Opportunity WHERE Id IN :opptyIds]);
        
            // Then we set the MA_External_Id__c field
            for (Event e : eventsRelatedToOpptys){
                Opportunity relatedOppty = opptys.get(e.WhatId);
                e.MA_External_Id__c = relatedOppty.MA_External_Id__c;
            }
        }
    }
    
}