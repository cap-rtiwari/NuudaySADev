/*
*	Author	:Accenture-Srinath Vallab
*	Date	:16/Mar/2018
*	Purpose	:This class is used to handle parent change. When appropriate parent is changed(which depends on child record for stamping),
*			 old and new parents are processed for stamping logic.
*/
public class GDPR_ParentChange_Stamping{
    /*
    *	Method		:handleParentChange
    *	Purpose		:This method is called by process builders of various objects. 
	*				 Ex when account is changed on Case, old and new accounts should be processed for Stamping logic.
	*				 In this scenario, old and new account Ids will be sent to below method to process.
    */
    @InvocableMethod(Label='Handle Parent Change' Description='Handles parent change. Calls GDPR_Stamping logic by combining old and new parent Id list.')
    public static void handleParentChange(List<String> concatenatedIdList){
        System.debug('---in populateParentChange');
        List<Id> allParentsList = new List<Id>();
        for(String s : concatenatedIdList){
            if(s == null || s.trim() == '') continue;
            for(String tempId : s.split(';')){
            	if(tempId!=null && tempId.trim()!='') {
                    allParentsList.add(tempId.trim());
                }
            }
        }
        if(!allParentsList.isEmpty()){
            System.enqueueJob(new GDPR_Stamping(allParentsList));
        }
    }

}