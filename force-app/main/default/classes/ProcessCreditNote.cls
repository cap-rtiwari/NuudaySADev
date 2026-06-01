/*********************************************************************************************************************
* Author    :Robbert Dekker
* Date      :19 July, 2019
* Purpose   :Controller for ProcessCreditNote cmp - Used to update locked Credit Note records in system mode.
********************************************************************************************************************/
public without sharing class ProcessCreditNote {
    private static String message;
    @AuraEnabled
    //Method Start
    public static String updateCreditNote(string recordId){
        
        //Pass record id to record that needs to be updated and set stage.
        Opportunity oppToUpdate = new Opportunity(Id = recordId , StageName='Credit Note Processed');
        List<Opportunity> listToUpdate = new List<Opportunity>();
        listToUpdate.add(oppToUpdate);
        
        //Update Credit Note
        List<Database.SaveResult> updateResults = Database.update(listToUpdate, false);
        for(Integer i=0;i<updateResults.size();i++){
            if (updateResults.get(i).isSuccess()){
                //System.debug('Successfully update Record ID: '+ updateResults.get(i).getId());
                message = 'Succesfully updated contact!';
            }
            else if (!updateResults.get(i).isSuccess()){
                //System.debug('Did not manage to update record::::'+ message);
                message = updateResults.get(i).getErrors().get(0).getMessage();
            }
        }
        return message; //Returns the message.
    }
}