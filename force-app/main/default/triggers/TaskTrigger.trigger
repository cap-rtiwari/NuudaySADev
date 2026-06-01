/*********************************************************************************************************************
* Author    		: Sigmar Bjarni Sigurdarson
* Date      		: 4th of November, 2019
* Modification      : 8th of July, 2020, Uday karekallu
**********************************************************************************************************************/

trigger TaskTrigger on Task (before insert, after insert) {	
        
    //Check if the trigger has been deactivated from the custom metadata type, Trigger config.
    if( !(UtilityController.checkTriggerConfigForDeactivation())){
        new TaskTriggerHandler().run(); 
    }
    
}