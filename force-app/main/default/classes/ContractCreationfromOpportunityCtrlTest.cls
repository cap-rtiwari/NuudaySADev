/*
*	Author	:Accenture-Srinath Vallab
*	Date	:6/June/2019
*	---------------------------------------------------------------------------------------
*	Modified By			Purpose
*	---------------------------------------------------------------------------------------
* 	Srinath Vallab		SFT-1418: Added method to test method named verifyPermissionSetAndFetchRecordTypes of ContractCreationfromOpportunityCtrl class
*	---------------------------------------------------------------------------------------
*/

@isTest
public class ContractCreationfromOpportunityCtrlTest {
    @isTest
    public static void test(){
        
        list<PermissionSetAssignment> permissionsetAssign = [SELECT AssigneeId,Id,PermissionSetId 
                                                             FROM PermissionSetAssignment 
                                                             WHERE PermissionSet.Name = 'Contract_Permission_Set' and AssigneeId = :Userinfo.getuserId()];
        if(permissionsetAssign == null || permissionsetAssign.isEmpty()){
            //Asserting to get null output
            Map<Id, String> contractRecordtypeList = ContractCreationfromOpportunityCtrl.verifyPermissionSetAndFetchRecordTypes('Contract',true);
            System.assert(contractRecordtypeList==null); 
            
            list<PermissionSet> contractPermissionSet =[SELECT Id,Name FROM PermissionSet WHERE Name = 'Contract_Permission_Set'];
            if(contractPermissionSet!=null && !contractPermissionSet.isEmpty()){
                PermissionSetAssignment permAssignment = new PermissionSetAssignment(AssigneeId = Userinfo.getuserId(),PermissionSetId = contractPermissionSet[0].Id);
                insert permAssignment;
            }
            contractRecordtypeList = ContractCreationfromOpportunityCtrl.verifyPermissionSetAndFetchRecordTypes('Contract',true);
            System.assert(!contractRecordtypeList.isEmpty()); 
        }else{
            Map<Id, String> contractRecordtypeList = ContractCreationfromOpportunityCtrl.verifyPermissionSetAndFetchRecordTypes('Contract',true);
            System.assert(!contractRecordtypeList.isEmpty()); 
        }
    }    
    
    @TestSetup
    static void makeData(){
        Id pricebookId = Test.getStandardPricebookId();
        List<Account> createAccounts = TestDataUtil.createNewAccount(1);
        for(Account acc: createAccounts){
            acc.UltimateMotherKIS__c = '1234';
            acc.Inactive__c =false;
            acc.Order_Entitlement_Token__c = 'Hest';
        }
        Insert createAccounts;
        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(1);
        for(Opportunity opp :createoppys){
            opp.AccountId = createAccounts[0].Id;
            opp.Old_ACV_value__c = 1234;
            opp.Duration__c = 36;
            opp.WOW_Categorization__c = 'Non-standard';
            opp.Pricebook2Id = pricebookId;
        }
        Insert createoppys;
    }
    
    
    
    static testMethod void validateOppDetailsOnContractCreationtest() {
        ContractCreationfromOpportunityCtrl.OpportunityDetails oppDetails = new ContractCreationfromOpportunityCtrl.OpportunityDetails();
        
        List<Opportunity> Oppys = [Select Id,Duration__c,StageName,WOW_Categorization__c,Amount from Opportunity];
        
        oppDetails =  ContractCreationfromOpportunityCtrl.validateOppDetailsOnContractCreation(Oppys[0].Id); 
        System.assertEquals(oppDetails.durationRequired, true);
        System.assertEquals(oppDetails.isRenegotiation, false);
    }
}