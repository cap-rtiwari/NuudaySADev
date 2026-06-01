/*********************************************************************************************************************

* Modification Log  : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Jaydeep Gupta              10/Nov/2022        SFT-6269: Account team integration - (log creation / analyze)
**********************************************************************************************************************/

public class AccountTeamMemberTriggerHandler extends TriggerHandler{
    
    // The variables of the records in the trigger context
    private List<AccountTeamMember> newList;
    private List<AccountTeamMember> oldList;
    private Map<Id, AccountTeamMember>  oldMap;
    private Map<Id, AccountTeamMember>  newMap;
    
    
    // In the constructor you populate the variables with the records
    public AccountTeamMemberTriggerHandler() {
        this.newList = (List<AccountTeamMember>) Trigger.new;
        this.oldList = (List<AccountTeamMember>) Trigger.old;
        this.oldMap = (Map<Id, AccountTeamMember>) Trigger.oldMap;
        this.newMap = (Map<Id, AccountTeamMember>) Trigger.newMap;
    }
    public override void beforeDelete() {
        
        List<Account_Team_Member_History__c> accountTeamDelList = new List<Account_Team_Member_History__c>();
        
        for(AccountTeamMember acctTeam : oldList){
            
            Account_Team_Member_History__c accountTeamRec = new Account_Team_Member_History__c();
            accountTeamRec.Field_Name__c = 'Deleted';
            accountTeamRec.Account__c = acctTeam.AccountId;
            accountTeamRec.Team_Member__c = acctTeam.UserId;
            accountTeamRec.User_Responsible__c = UserInfo.getUserId();
            accountTeamDelList.add(accountTeamRec);            
            
        }
       UtilityController.insertSObjectRecords(accountTeamDelList, 'Deleted Account Team Member', false );
    }
    
    public override void beforeInsert() {
        
        List<Account_Team_Member_History__c> accountTeamNewList = new List<Account_Team_Member_History__c>();
        
        for(AccountTeamMember acctTeam : newList){
            
            Account_Team_Member_History__c accountTeamRec = new Account_Team_Member_History__c();
            accountTeamRec.Field_Name__c = 'Created';
            accountTeamRec.Account__c = acctTeam.AccountId;
            accountTeamRec.Team_Member__c = acctTeam.UserId;
            accountTeamRec.User_Responsible__c = UserInfo.getUserId();
            accountTeamNewList.add(accountTeamRec);            
            
        }
       UtilityController.insertSObjectRecords(accountTeamNewList, 'Inserted Account Team Member', false );
    }
    
    public override void beforeUpdate() {
        
        List<Account_Team_Member_History__c> accountTeamUpdtList = new List<Account_Team_Member_History__c>();
        Account_Team_Member_History__c accountTeamRecHist = new Account_Team_Member_History__c();
        
        for(AccountTeamMember acctTeam : newList){
            
            if(acctTeam.AccountId != oldMap.get(acctTeam.id).AccountId){
			
			accountTeamRecHist = updateHistoryRecords('Account',oldMap.get(acctTeam.id).AccountId,acctTeam.AccountId,acctTeam.AccountId,acctTeam.UserId);
            accountTeamUpdtList.add(accountTeamRecHist);
			
            }
			
            if(acctTeam.AccountAccessLevel!=oldMap.get(acctTeam.id).AccountAccessLevel){
			
			accountTeamRecHist = updateHistoryRecords('Account Access',oldMap.get(acctTeam.id).AccountAccessLevel,acctTeam.AccountAccessLevel,acctTeam.AccountId,acctTeam.UserId);
			accountTeamUpdtList.add(accountTeamRecHist);

            }
			
            if(acctTeam.CaseAccessLevel!=oldMap.get(acctTeam.id).CaseAccessLevel){
			
			accountTeamRecHist = updateHistoryRecords('Case Access',oldMap.get(acctTeam.id).CaseAccessLevel,acctTeam.CaseAccessLevel,acctTeam.AccountId,acctTeam.UserId);
			accountTeamUpdtList.add(accountTeamRecHist);

            }
			
            if(acctTeam.ContactAccessLevel!=oldMap.get(acctTeam.id).ContactAccessLevel){
			
			accountTeamRecHist = updateHistoryRecords('Contact Access',oldMap.get(acctTeam.id).ContactAccessLevel,acctTeam.ContactAccessLevel,acctTeam.AccountId,acctTeam.UserId);
			accountTeamUpdtList.add(accountTeamRecHist);

            }
			
            if(acctTeam.OpportunityAccessLevel!=oldMap.get(acctTeam.id).OpportunityAccessLevel){
			
			accountTeamRecHist = updateHistoryRecords('Opportunity Access',oldMap.get(acctTeam.id).OpportunityAccessLevel,acctTeam.OpportunityAccessLevel,acctTeam.AccountId,acctTeam.UserId
			);
			accountTeamUpdtList.add(accountTeamRecHist);

            } 
			
            if(acctTeam.TeamMemberRole!=oldMap.get(acctTeam.id).TeamMemberRole){
			
			accountTeamRecHist = updateHistoryRecords('Team Role',oldMap.get(acctTeam.id).TeamMemberRole,acctTeam.TeamMemberRole,acctTeam.AccountId,acctTeam.UserId);
			accountTeamUpdtList.add(accountTeamRecHist);

            }
			
            if(acctTeam.UserId!=oldMap.get(acctTeam.id).UserId){

			accountTeamRecHist = updateHistoryRecords('User',oldMap.get(acctTeam.id).UserId,acctTeam.UserId,acctTeam.AccountId,acctTeam.UserId);
			accountTeamUpdtList.add(accountTeamRecHist);

            }
            
        }      
        //system.debug('List' +accountTeamUpdtList);
        UtilityController.insertSObjectRecords(accountTeamUpdtList, 'Updated Account Team Member', false );        
    }

	public static Account_Team_Member_History__c updateHistoryRecords(String FieldName, String OldValue, String NewValue, String AccountName, String TeamMember) {
	
	            Account_Team_Member_History__c accountTeamRec = new Account_Team_Member_History__c();
                        accountTeamRec.Field_Name__c = FieldName;
                        accountTeamRec.Old_Value__c = OldValue;
                        accountTeamRec.New_Value__c = NewValue;
                        accountTeamRec.Account__c = AccountName;
                        accountTeamRec.Team_Member__c = TeamMember;
                        accountTeamRec.User_Responsible__c = UserInfo.getUserId();
						
				return 	accountTeamRec;	                       


}

}