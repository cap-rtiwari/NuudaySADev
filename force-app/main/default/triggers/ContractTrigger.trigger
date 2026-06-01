trigger ContractTrigger on Contract (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
    //Check if the trigger has been deactivated from the custom metadata type, Trigger config.
    // SFT-7670 22-06-2023
    if( !(UtilityController.checkTriggerConfigForDeactivation())){
        new ContractTriggerHandler().run();
    }
}