/*
* @auther: Carsten Stage
* @purpose: SFT-4210 (CRON to delete ATMs not created by Jitterbit). Will query Account Team Member for users created manually by agents and delete these. 
* A mail is sent after the cleanup to report on the count and details for the users that were removed. 
* 
*/
public class AccountTeamMemberCleanup { 
    public void cleanup()	{
        Integer cleanUpCount = 0;
        String cleanUpNames = ''; 
        String header = 'ATMID;UserID;User;CreatedBy;CreatedByUserName;Account;AccountID;Segment_Level2;AccountAccessLevel;CaseAccessLevel;OpportunityAccessLevel;ContactAccessLevel\n';
        
        //Check if there is one and only one jitterbit user. We delete ATMs based on creation by other users than jitterbit so important to ensure the jitterbit user is as we expect it to be 
        List<User> jitterbitUsers = new List<User>([SELECT Id FROM User WHERE UserName LIKE 'jitterbit@erhverv.dk%']);
        
        If(jitterbitUsers.size() != 1){
            ProcessTransaction__c  pt = UtilityController.createProcessTransactionRecord('AccountTeamMemberCleanup','Not exactly 1 Jitterbit user in AccountTeamMemberCleanup','Error',null);
            insert pt;
        } else{
            //Create a list of ATMs to delete according to criterias
            List<AccountTeamMember> atmList =  new List<AccountTeamMember>([SELECT Id, UserId, User.name, CreatedBy.Name, CreatedBy.UserName, AccountId, Account.Name, Account.Segment_Level2__c, AccountAccessLevel, CaseAccessLevel, OpportunityAccessLevel, ContactAccessLevel FROM AccountTeamMember WHERE CreatedById != :jitterbitUsers[0].id AND IsDeleted = false]);
            if(!atmList.isEmpty()){
                for(AccountTeamMember atm : atmList){
                    cleanUpNames += atm.UserId + ';' + atm.UserId + ';' + atm.User.Name + ';' + atm.CreatedBy.Name  + ';' + atm.CreatedBy.UserName + ';' + atm.Account.Name +  ';' + atm.AccountId + ';'+ atm.Account.Segment_Level2__c + ';' + atm.AccountAccessLevel + ';' + atm.CaseAccessLevel+ ';' + atm.OpportunityAccessLevel + ';' + atm.ContactAccessLevel +  '\n';
                    cleanUpCount++;
                }
        		UtilityController.deleteSObjectRecords(atmList, 'AccountTeamMemberCleanup', false);
    		}
            
            String body = 'Number of Account Team Members deleted: ' + cleanUpCount + '\n\nRelevant details, if any, to be found in the attached file.';
            Messaging.SingleEmailMessage[] messages = logEmailWithAttachedCSV(Label.AccountTeamMemberCleanupEmails, 'Scheduled Account Team Member cleanup job executed on ', body, header, cleanUpNames);
            List<Messaging.SendEmailResult> results = new List<Messaging.SendEmailResult>();
            if(!Test.isRunningTest()) {
                results = Messaging.sendEmail(messages);
            } else {
                return;
            }

            if (!results[0].success) {
                ProcessTransaction__c  pt = UtilityController.createProcessTransactionRecord('AccountTeamMemberCleanup',results[0].errors[0].message,'Error',null);
                insert pt;
            }
        }
    }
     
    private Messaging.SingleEmailMessage[] logEmailWithAttachedCSV(String toEmails, String subject, String body, String csvHeader, String csvContent){
        //calc local time (used in header of the email sent)
        Datetime now = Datetime.now();
        Integer offset = UserInfo.getTimezone().getOffset(now);
        Datetime localTime = now.addSeconds(offset/1000);
          
        //report result in email
        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
        message.setToAddresses((toEmails).split(';'));
        message.optOutPolicy = 'FILTER';
        message.subject = subject + localTime;
        message.plainTextBody = body;
        
        if (csvContent != null && !csvContent.equals('')){
            Messaging.EmailFileAttachment csvAttc = new Messaging.EmailFileAttachment();
            csvAttc.setFileName('Attachment.csv');
            //the '\uFEFF' part is a "Byte Order Marker" at the beginning of the .csv that will allow Excel to open the file correctly with DK chars. 
            csvAttc.setBody(Blob.valueOf('\uFEFF'+csvHeader+csvContent));
            message.setFileAttachments(new Messaging.EmailFileAttachment[]{csvAttc});
    	}
        
        Messaging.SingleEmailMessage[] messages =   new List<Messaging.SingleEmailMessage> {message};
        return messages;
    }
}