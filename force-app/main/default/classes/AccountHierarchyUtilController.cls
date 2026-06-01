/*************************************************************************************************************
* @author Mads, Applcaiton Manager , TDC
* @ -accommodates Account hierarchy list
* @Created Aug-2018
*
* @Modification History Uday Kumar Karekallu 
*
***************************************************************************************************************/

public class AccountHierarchyUtilController{
    
    public List<Account> AllMyChildren = new List<Account>();
    public Map<Id,Account> AllRelatedAccounts = new Map<Id,Account>();
    
    //This function will get all the records associated to UltimateMotherKIS__c for the Accounts for the process
    public  List<Account> IGetAllChildren(String AccId, String UKISnumber){
        
        // Account Id - start request for children accounts
        
        for(Account acc: [ select id, name, KIS_Number__c, Parent.name,ParentId from Account Where UltimateMotherKIS__c =: UKISnumber])
        {
            AllRelatedAccounts.put(acc.id,acc);
        }
        
        List<Account> FinalAllchildrens = fetchChildrenRecords(AccId);
        return FinalAllchildrens;              
    }
    
    //This function will ensures only Accounts related to the Selected Parent and its reltaed childrens
    public  List<Account> fetchChildrenRecords(Id recordId){
        
        //Loops through all the Accounts where UltimateMotherKIS__c is from the Parent Account
        for(Account Acc : AllRelatedAccounts.values()){
            
            // Restricts the List based on the Parent and the recursive will make sure will get the children to that account.
            if(Acc.ParentId == recordId){
                AllMyChildren.add(Acc);
                fetchChildrenRecords(Acc.Id);
            }
            
        }
        
        return AllMyChildren;
        
    }
    
    
    
    
}