/*********************************************************************************************************************

* Modification Log  : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Vishal Nayak              21/July/2020        SFT-3139: Implementation of Trigger framework for Case
**********************************************************************************************************************/

trigger CaseTrigger on Case (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
	
	//Check if the trigger has been deactivated from the custom metadata type, Trigger config.
	if( !(UtilityController.checkTriggerConfigForDeactivation())){
		new CaseTriggerHandler().run();
	}	
}