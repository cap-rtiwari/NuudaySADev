/*********************************************************************************************************************
* Modification Log  : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Abhilash P G              01/09/2021          SFT-5404: Implementation of Trigger framework for End user Consent
**********************************************************************************************************************/
trigger EndUserConsentTrigger on End_User_Consent__c (before insert,before update,after insert,after update) {   
   
   //Validate if the trigger has been deactivated from the custom metadata type, Trigger config.
   if( !(UtilityController.checkTriggerConfigForDeactivation())){
      new EndUserConsentTriggerHandler().run();
   }    
}