/*********************************************************************************************************************
* Author    		: Abhilash P G
* Date      		: 9th November, 2020
* Description      : Trigger for Subsidy Line Item sObject (SFT-4275:Implementation of Subsidy process for SMB)
**********************************************************************************************************************/

trigger SubsidyLineItemTrigger on Subsidy_Line_Item__c (before insert,before update,after insert,after update,before delete) {	
        
    //Check if the trigger has been deactivated from the custom metadata type, Trigger config.
    if( !(UtilityController.checkTriggerConfigForDeactivation())){
        new SubsidyLineItemTriggerHandler().run(); 
    }
    
}