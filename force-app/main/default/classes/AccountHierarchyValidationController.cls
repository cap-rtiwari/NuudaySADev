/*************************************************************************************************************
* @author Mads, Applcaiton Manager , TDC
* @ -accommodates Account hierarchy  save functionlaity  for x-author to process those values
* @Created Aug-2018
*
* @Modification History Uday Kumar Karekallu 
*
***************************************************************************************************************/

public class AccountHierarchyValidationController {

   public static String KISNumber = '';
   
   //This method will loops throgh All children accounts and prepares data to save back to AccountHierarchyDealTool__c for X-author app for process. 
   public static boolean  insertChildrecods(String ParentId){
 
       Account a = [select KIS_Number__c,UltimateMotherKIS__c from Account where id = : ParentId];
         KISNumber = a.UltimateMotherKIS__c ;
    List<AccountHierarchyDealTool__c> AccountHierarchyList = new List<AccountHierarchyDealTool__c>();
        
        AccountHierarchyUtilController allChildernObj= new AccountHierarchyUtilController();
        List<Account> newChildrenAccounts = allChildernObj.IGetAllChildren(ParentId,KISNumber);
        
        for (Account newRecord: newChildrenAccounts ) {
            
            AccountHierarchyDealTool__c newRecordObj = new AccountHierarchyDealTool__c();
            newRecordObj.ParentId__c = String.valueOf(newRecord.Parent.id);
            newRecordObj.ChildrenId__c = newRecord.Id;
            newRecordObj.ChildrenName__c = newRecord.name;
            newRecordObj.SelectedParentId__c = ParentId;
        
            AccountHierarchyList.add(newRecordObj);
        
        }
        
         try {
            if(AccountHierarchyList.IsEmpty()){
        return false;
        }else{
        Insert  AccountHierarchyList;
        return true;
        }


        } catch(DmlException e) {
            
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
        
    return true;
    
}



//This method will checks whether Account hierarchy already exists or not and process will be continued.

public static boolean hasBeenSaved(String ParentId){
    
    List<AccountHierarchyDealTool__c> accountSaved = [Select Id from AccountHierarchyDealTool__c Where SelectedParentId__c=:ParentId];
    
    Boolean flag = false;
    
    if (accountSaved.IsEmpty()){

        
        // Insert new accounts into object.
     return insertChildrecods(ParentId);
        
        
        } else {
    
       
        // 1. Delete from AccountHierarchyDealTool__c
        delete accountSaved; 
        
           return insertChildrecods(ParentId);
         
    }
    
   
         
}

}