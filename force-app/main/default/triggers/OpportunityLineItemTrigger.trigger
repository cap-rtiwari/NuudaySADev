/* Author :Uday Kumar Karekallu
*  Date   :27/Jan/2020
*  Purpose:Update the Duration and Rolling up TCV field on the Opportunity Products from Opportunity
*/

trigger OpportunityLineItemTrigger on OpportunityLineItem (before insert, after update, before update,after insert,before delete, after delete) {

   //logic for updating Duration from Opportunity if there is no value entered at Opp Product level
    if(Trigger.isInsert && Trigger.isBefore ){
        OpportunityLineItemUpdateController.insertDurationfromOpportunity(Trigger.new);
        
    }
    
    //logic for rolling up  TCV from Opportunity Product to Oppy and Contracts
    if((Trigger.isUpdate || Trigger.isInsert) && Trigger.isAfter ){
        OpportunityLineItemUpdateController.updateTCVfromOpportunityProduct(Trigger.newMap);
        if(Trigger.isInsert){
          // Add to the Subsidy Products if there is an already existing subsidy.
          SubsidyProcessHelper.updateSubsidyLineItemOnOLIChange(Trigger.newMap,null);
        }else if(Trigger.isUpdate){
          // Add or update to the Subsidy Products if there is an already existing subsidy.
          SubsidyProcessHelper.updateSubsidyLineItemOnOLIChange(Trigger.newMap,Trigger.oldMap);
        }
      }
   
    //logic for updating Duration flag if there is custom modification
    if(Trigger.isUpdate && Trigger.isBefore && OpportunityLineItemUpdateController.updateCustomflag ){
         OpportunityLineItemUpdateController.udpateCustomDurationflag(Trigger.newMap,Trigger.oldMap);
      }
    
    //logic to stop the deletion on Opportunity line item when Opportunity is Closed Won or Closed Lost
    if(Trigger.isDelete && Trigger.isBefore){
         OpportunityLineItemUpdateController.OpportunityStatusCheckOnDelete(Trigger.oldMap);
        
         // Delete the Subsidy line items if subsidy is not fulfilled yet.
         SubsidyProcessHelper.deleteSubsidyLineItemOnOLIDelete(Trigger.oldMap);
    }

}