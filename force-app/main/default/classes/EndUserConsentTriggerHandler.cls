/*********************************************************************************************************************
* Author            : Abhilash P G
* Date              : 01 Sept 2021 
* Purpose           : Handler was introduced to implement trigger framework for End User Consent
* Modification Log  : 
**********************************************************************************************************************/

public class EndUserConsentTriggerHandler extends TriggerHandler{
    
    // The variables of the records in the trigger context
    private List<End_User_Consent__c> newList;
    private Map<Id,End_User_Consent__c> newMap;
    private Map<Id, End_User_Consent__c>  oldMap;
    
    // In the constructor you populate the variables with the records
    public EndUserConsentTriggerHandler() {
        this.newList = (List<End_User_Consent__c>)Trigger.new;
        this.newMap = (Map<Id,End_User_Consent__c>) Trigger.newMap;
        this.oldMap = (Map<Id, End_User_Consent__c>) Trigger.oldMap;
    }
   
    public override void beforeInsert() {
        // Store the KIS number associated in the input request to associate the right Account.
        List<String> kisNumberList = new List<String>();
        for(End_User_Consent__c euc :newList){
            kisNumberList.add(euc.Account_KIS_Number__c);
        }
        // Get the Account details.
        List<Account> accList = [Select id,KIS_Number__c from Account where KIS_Number__c IN :kisNumberList];
        // Associate the KIS number and Account Id in a map.
        Map<String,String> kisnumberAccountIdMap = new Map<String,String>();
        for(Account acc :accList){
            kisnumberAccountIdMap.put(acc.KIS_Number__c, acc.Id);
        }
        // Populate the Account Id in End user consent record from the Map, else throw an error message.
		for(End_User_Consent__c euc :newList){
            if(kisnumberAccountIdMap.containsKey(euc.Account_KIS_Number__c)){
                euc.Account__c = kisnumberAccountIdMap.get(euc.Account_KIS_Number__c);
            }else{
                euc.addError('Cannot find the KIS Number!');
            }
        }        
    }

    public override void afterInsert() {
        
    } 
}