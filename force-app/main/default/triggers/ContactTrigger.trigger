trigger ContactTrigger on Contact (after insert,after delete,before delete,after update) {

    //Check if the trigger has been deactivated from the custom metadata type, Trigger config.
    if( !(UtilityController.checkTriggerConfigForDeactivation())){
        new ContactTriggerHandler().run();
    }
}