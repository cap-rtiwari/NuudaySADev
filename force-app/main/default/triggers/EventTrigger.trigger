trigger EventTrigger on Event (before insert, before update, before delete) {	

    //Check if the trigger has been deactivated from the custom metadata type, Trigger config.
    if( !(UtilityController.checkTriggerConfigForDeactivation())){
        new EventTriggerHandler().run();
    }
}