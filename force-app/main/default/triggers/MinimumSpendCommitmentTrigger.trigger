trigger MinimumSpendCommitmentTrigger on Minimum_Spend_Commitment__c (before insert,before update,after insert,after update) {
	 //Check if the trigger has been deactivated from the custom metadata type, Trigger config.
    if( !(UtilityController.checkTriggerConfigForDeactivation())){
        new MinimumSpendCommitmentTriggerHandler().run(); 
    }
}