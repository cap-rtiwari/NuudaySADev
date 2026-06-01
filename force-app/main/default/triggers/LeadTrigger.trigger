/************************************************************************************************************************
* Modification Log  : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Vishal Nayak              09/10/2020          SFT-4174: Implementation of Trigger framework for Lead
*************************************************************************************************************************/
trigger LeadTrigger on Lead (before insert, after insert,after update) {   
   
   //Validate if the trigger has been deactivated from the custom metadata type, Trigger config.
   if( !(UtilityController.checkTriggerConfigForDeactivation())){
      new LeadTriggerHandler().run();
   }    
}