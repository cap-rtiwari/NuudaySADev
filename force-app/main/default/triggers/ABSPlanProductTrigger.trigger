/*********************************************************************************************************************
* Author    : Uday Kumar  - Nuuday
* Date      : 23rd Aug 2019
* Purpose   : Trigger to validate the access to create records
*******************************************************************************************************************/

trigger ABSPlanProductTrigger on ABSplan_Product__c (before Insert) {
    
    // Validating the user is part of the SPOC OR Secret account group OR Administrator
    for (ABSplan_Product__c abs: Trigger.new) {
        if( ! AccountsAssociationController.validateUserAccess() ){
            abs.addError(System.Label.Insufficint_rights);
        }
    } 
    
}