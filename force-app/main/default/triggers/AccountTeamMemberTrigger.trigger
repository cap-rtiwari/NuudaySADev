/*********************************************************************************************************************

* Modification Log  : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Jaydeep Gupta              10/Nov/2022        SFT-6269: Account team integration - (log creation / analyze)
**********************************************************************************************************************/

trigger AccountTeamMemberTrigger on AccountTeamMember (before insert, before update, before delete) {
	
	//Check if the trigger has been deactivated from the custom metadata type, Trigger config.
	if( !(UtilityController.checkTriggerConfigForDeactivation())){
		new AccountTeamMemberTriggerHandler().run();
	}	
}