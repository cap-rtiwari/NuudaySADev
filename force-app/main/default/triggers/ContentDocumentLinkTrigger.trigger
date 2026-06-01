trigger ContentDocumentLinkTrigger on ContentDocumentLink (before insert, after insert,after delete) {
   
    //Check if the trigger has been deactivated from the custom metadata type, Trigger config.
    if (!(UtilityController.checkTriggerConfigForDeactivation())) {
    TriggerDispatcher.Run(new ContentDocumentTriggerHandler());
    }
    
}