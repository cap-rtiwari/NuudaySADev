/*********************************************************************************************************************
* Author    		: Abhilash P G
* Date      		: 9th November, 2020
* Description      : Trigger for Subsidy sObject (SFT-4275:Implementation of Subsidy process for SMB)
**********************************************************************************************************************/

trigger SubsidyTrigger on Subsidy__c (before insert,before update,after insert,after update) {	
        
    //Check if the trigger has been deactivated from the custom metadata type, Trigger config.
    if( !(UtilityController.checkTriggerConfigForDeactivation())){
        new SubsidyTriggerHandler().run(); 
    }
    
}