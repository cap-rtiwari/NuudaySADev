/*********************************************************************************
* @author Vinay Tej
* @date 06-12-2018
*
*@Jira Number# SFT-923
*
*@test class:CaseEntitlementandMilestoneClassTest
* @description this class contains a invocable method which helps in assigning Account's entitlments to Case.
*
* Modified By           Date        Comment
* Srinath Vallab 	    11/1/2019	SFT-1000
* Vinay Tej             26/3/2019   SFT-1305
* Lars Østergaard       24/7/2020   SFT-3655 and SFT-3757: Added completeMilestones and updated it to allow partial success on DML
****************************************************************************************/
public class CaseEntitlementHandler{
    /*
    * @description this is a invocable method called from process builder for customercare cases for assigning Account Entitlement's to case.
    * @param ComplaintCase List of cases created with Account or updated with an account.
    * @return void nothing returned as update is happening inside the method
    */
    @InvocableMethod(label='Assign Entitlement to Case' description='Assign Account entitlement to Case.')
    public static void assignEntitlementToCase(List<Case> ComplaintCase){

        //Complete any old CaseMilestone records
        Set<Id> caseIdsSet = (new Map<Id,SObject>(ComplaintCase)).keySet();
        completeMilestones(caseIdsSet, System.now());
        
        List<Id> accountIdList=new List<Id>();
        Map<Id,Id> CaseAccountIdMap= new Map<Id,Id>();//Map to hold case id and Account Id associated with case
        Map<Id,List<Entitlement>> AccountEntitlementListMap= new Map<Id,List<Entitlement>>(); // Map to hold the Accountid and entitlement id(Assuming that there is only one Entitlemt per account)
        for(Case c: ComplaintCase){
            if(c.Care_Optimization__c){
                accountIdList.add(c.AccountId);
                CaseAccountIdMap.put(c.id,c.AccountId);
            }
        }
        //Get entitlements associated with the account
        List<Entitlement> entList=new List<Entitlement>();
        for(Entitlement ent:[Select id,AccountId,Type__c,SubType__c,Product__c,Topic__c from Entitlement where AccountId In :accountIdList]){
            if(AccountEntitlementListMap.containsKey(ent.AccountId)){
                AccountEntitlementListMap.get(ent.AccountId).add(ent);
            }else{
                entList.add(ent);
                AccountEntitlementListMap.put(ent.AccountId,entList);
            }
            

        }
        
        List<Case> updateCaselist= new List<Case>(); //Case list holding the list of cases that needs to be updated.
        //create case instances and add it to list and update Account's entitlment on all the cases created and updated with account
        Map<String,Id> defaultEntitlementMap = getDefaultEntitlementsMap();
        for(Case c:ComplaintCase){
            Id caseEntitlementId;
            if(CaseAccountIdMap.get(c.id)== null){
                //Adding default entitlement to case if there is no account available on case.
                caseEntitlementId=null;
            }else if(CaseAccountIdMap.containsKey(c.id) && AccountEntitlementListMap.containsKey(CaseAccountIdMap.get(c.id))){
                
                for(Entitlement ent: AccountEntitlementListMap.get(CaseAccountIdMap.get(c.id))){
                    if(ent.Type__c == c.Type__c && ent.SubType__c == c.Sub_Type__c && ent.Topic__c == c.Topic__c && ent.Product__c == c.Product__c){
                        caseEntitlementId=ent.Id;
                        break;
                    }else{
                        caseEntitlementId=null;
                    }                  

                }
               
            }
            if(caseEntitlementId==null && defaultEntitlementMap.containsKey(c.Type__c+'-'+c.Sub_Type__c+'-'+c.Topic__c+'-'+c.Product__c)){
                        caseEntitlementId=defaultEntitlementMap.get(c.Type__c+'-'+c.Sub_Type__c+'-'+c.Topic__c+'-'+c.Product__c);
            }
            //Populate the entitlement id based on the Account.
            Case updateCase=new Case();
            updateCase.id=c.id;
            
            updateCase.EntitlementId=caseEntitlementId;// assigning the Account's entitlement to Case
            updateCaselist.add(updateCase);
        }
        //update all cases in the list with entitlement
        if(!updateCaselist.isEmpty()){
            try{
                update updateCaselist; //Update case with Account's Entitlement
            }catch(Exception err){
                ProcessTransaction__c  pt= new ProcessTransaction__c();
                pt.Process__c = 'Salesforce Care';
                pt.Error_Message__c = err.getMessage();
                String idString ='';
                for(Case cRec:updateCaselist){
                    idString=idString+cRec.Id+',';
                }
                idString=idString.removeEnd(',');
                pt.Response_Details__c = idString;
                insert pt;
            }
        }
    }

    /*
    * @description Method will fetch the default entitlement id based on the name of the record. This method is called only if the default Entitlement id is null. Therefore, this method is called only once in the for loop.
    * @param NA
    * @return Method returns the Id of the default entitlement named "Default Entitlement-Don't Delete" of the account named "Entitlement Dummy - Don't Delete"
    */
    private static Map<String,Id> getDefaultEntitlementsMap(){
        Map<String,Id> typeEntitlementIdMap =new Map<String,Id>();
        for(Entitlement ent:[SELECT Id,Name,Type__c,SubType__c,Topic__c,Product__c 
                            FROM Entitlement
                            WHERE Account.Name=:Label.Dummy_Account_Name and Status=:'Active']){
            typeEntitlementIdMap.put(ent.Type__c+'-'+ent.SubType__c+'-'+ent.Topic__c+'-'+ent.Product__c,ent.Id);
        }
        if(typeEntitlementIdMap!=null && !typeEntitlementIdMap.isEmpty()){
            return typeEntitlementIdMap;
        }else{
            return null;
        }
    }

    /*
    * @description completes CaseMilestone records. This is done to make sure a new CaseMilestone record is created when categories are changed
    * @param List of Cases on which to complete any related CaseMilestone records
    * @return returns void
    */
    public static void completeMilestones(Set<Id> caseIdsSet, DateTime dateToComplete) {
        List<CaseMilestone> cmsToUpdate = [SELECT Id, completionDate
                                            FROM CaseMilestone
                                            WHERE caseId in :caseIdsSet AND completionDate = null];
        if (!cmsToUpdate.isEmpty()){
            for (CaseMilestone cm : cmsToUpdate){
                cm.completionDate = dateToComplete;
                }
            Database.SaveResult[] srList = Database.update(cmsToUpdate, false);
            Care_Util.processResults(srList, cmsToUpdate);
        }
    }
}