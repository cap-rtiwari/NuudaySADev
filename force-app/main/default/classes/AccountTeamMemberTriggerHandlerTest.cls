/*********************************************************************************************************************

* Modification Log  : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Jaydeep Gupta              10/Nov/2022        SFT-6269: Account team integration - (log creation / analyze)
**********************************************************************************************************************/

@IsTest
public class AccountTeamMemberTriggerHandlerTest {
    
     @isTest
     static void beforeInsertTest(){
        AccountTeamMember newRec = TestDataUtil.createAccountTeamMember(true);
         
        insert newRec;
         
		Account_Team_Member_History__c histRec = [SELECT Field_Name__c FROM Account_Team_Member_History__c];
        System.assertEquals('Created',histRec.Field_Name__c);
    }
    
     @isTest
     static void beforeUpdateTest(){
        AccountTeamMember newRec = TestDataUtil.createAccountTeamMember(true);
            newRec.TeamMemberRole = 'Cloud Retention';
         
        update newRec;
        
        Account_Team_Member_History__c histRec = [SELECT Field_Name__c FROM Account_Team_Member_History__c  WHERE Old_Value__c = 'Cloud Specialist'];
        System.assertEquals('Team Role',histRec.Field_Name__c);
        
    }
    
     @isTest
     static void beforeDeleteTest(){
        AccountTeamMember newRec = TestDataUtil.createAccountTeamMember(true);        

        delete newRec;
        
        System.assertEquals(1,[SELECT Field_Name__c FROM Account_Team_Member_History__c WHERE Field_Name__c = 'Deleted'].size());
    }
    

}