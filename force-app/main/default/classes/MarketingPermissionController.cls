/**********************************************************
Description: This is a custom controller executing in system context to allow users to update marketing permissions
**********************************************************/

public class MarketingPermissionController{
       
    @InvocableMethod(label='Updating Marketing Permission' description='Updates Marketing Permission')
    public static void updateAccount(List<String> concatenatedIdList){
        String accountId = null;
        for(String accountData : concatenatedIdList){
            String[] accountDataList = accountData.split(',');
            accountId = accountDataList[0];
            Account account = [SELECT Id,Company_Email_Opt_Out__c,Company_Do_Not_Call__c,Owner.Name,OwnerId FROM Account
                              WHERE Id =: accountId LIMIT 1];
            if(accountDataList[1] != null) {                                
                account.Company_Email_Opt_Out__c = accountDataList[1];
            } 
            if(accountDataList[2] != null) {                                    
                account.Company_Do_Not_Call__c = accountDataList[2] ;
            }    
            update account;
        }
    }
}