/*
*    @author Uday Karekallu - TDC
*    @Date    14/8/2019
*    @Purpose Test class for all terms related classes for ABSPlan implementation
*/ 
@isTest
public class Full_ABSPlanNonStandardTermsTest {
 
    //this method tests for Full_NonStdTermsOnABSPlanCtrl class.
    static testMethod void testgetNonStdTerms(){
        Full_NonStdTermsOnABSPlanCtrl obj = new Full_NonStdTermsOnABSPlanCtrl();
        
        List<Full_NonStdTermsOnABSPlanCtrl.NonstandardWrapperClass> wraplist = Full_NonStdTermsOnABSPlanCtrl.getNonStdTerms((String)[SELECT id FROM Account LIMIT 1].Id, (String)[SELECT Id FROM ABSplan_Product__c LIMIT 1].Id); 
         Test.startTest();
        System.assert(wraplist[0].ProductGroupName == 'Home Office Connections', 'Selected product is not available');
        List<Full_NonStdTermsOnABSPlanCtrl.NonstandardWrapperClass> listofACT = new  List<Full_NonStdTermsOnABSPlanCtrl.NonstandardWrapperClass>();
        listofACT = Full_NonStdTermsOnABSPlanCtrl.getAllNonStdTerms((String)[SELECT id FROM Account LIMIT 1].Id);
        
        List<Full_NonStdTermsOnABSPlanCtrl.NonstandardWrapperClass> listofACTwrapper = new  List<Full_NonStdTermsOnABSPlanCtrl.NonstandardWrapperClass>();
        Test.stopTest();
        listofACTwrapper = Full_NonStdTermsOnABSPlanCtrl.getAllNonStdTermsWrapper((String)[SELECT id FROM Account LIMIT 1].Id);
        
    }
    //this method tests for Full_ABSPlanListOnAccountCtrl class
    static testMethod void testgetAbsPlanListOnToggle(){
        List<ABSPlansWrapper> listofABSPlanwrapper = new List<ABSPlansWrapper>();
         Test.startTest();
        listofABSPlanwrapper = Full_ABSPlanListOnAccountCtrl.getAbsPlanListOnToggle((String)[SELECT id FROM Account LIMIT 1].Id);
         Test.stopTest();
        System.assert(listofABSPlanwrapper[0].absName == 'ABSPlan Test', 'Selected ABS plan is not available');
        
    }
    
    
    @TestSetup
    static void makeData(){

        
        List<Account> createAccount = TestDataUtil.createNewAccount(1);
        Insert createAccount;
        
        ABSplan_Product__c ABSP = new ABSplan_Product__c(Account__c = createAccount[0].Id,Name = 'ABSPlan Test',recordTypeId = Schema.SObjectType.ABSPlan_product__c.RecordTypeInfosByName.get('Access').RecordTypeId );
        Insert ABSP;
        
        AccountwithABSProduct__c absjuntion = new AccountwithABSProduct__c(Account__c = createAccount[0].Id,ABSplan_Product__c = ABSP.id);
        insert absjuntion;
        
        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(2);
        for(Opportunity opp :createoppys){
            opp.AccountId = createAccount[0].Id;
            opp.Old_ACV_value__c = 1234;
        }
        Insert createoppys;
        
        
        Test.startTest();
        //Creating Contract to create ContractTermInfo__c
       List<Contract> createActiveContracts = TestDataUtil.createActiveContract(createAccount[0].Id,createoppys[0].Opportunity_Number__c,'Home Office Connections');
       List<Contract> createActiveContracts2 = TestDataUtil.createActiveContract(createAccount[0].Id,createoppys[1].Opportunity_Number__c,'Home Office Connections'); 
        
        createoppys[0].ContractId = createActiveContracts[0].Id;
        createoppys[0].Associated_Account_Ids__c = createAccount[0].Id;
        
        createoppys[1].ContractId = createActiveContracts2[0].Id;
        createoppys[1].Associated_Account_Ids__c = createAccount[0].Id;

        update createoppys;
        
        //Creating ContractTermInfo__c to create AccountContractTermInfo__c
        ContractTermInfo__c CTIObj = new ContractTermInfo__c();
        CTIObj.Contract__c = createActiveContracts[0].Id;
        CTIObj.Cancellation_Term__c = 10;
        CTIObj.Product_Group__c = 'Home Office Connections';
        Insert CTIObj;

        ContractTermInfo__c CTIObj1 = new ContractTermInfo__c();
        CTIObj1.Contract__c = createActiveContracts2[0].Id;
        CTIObj1.Cancellation_Term__c = 10;
        CTIObj1.Product_Group__c = 'Home Office Connections';
        Insert CTIObj1;
         Test.stopTest();
        
        AccountContractTermInfo__c ACTIObj = new AccountContractTermInfo__c();
        ACTIObj.Account_Master_Detail__c = createAccount[0].Id;
        ACTIObj.Contract_term_info_Master_Detail__c = CTIObj.Id;
        Insert ACTIObj;
        
         AccountContractTermInfo__c ACTIObj1 = new AccountContractTermInfo__c();
        ACTIObj1.Account_Master_Detail__c = createAccount[0].Id;
        ACTIObj1.Contract_term_info_Master_Detail__c = CTIObj1.Id;
        Insert ACTIObj1;
        
        
        //Preparing 2 opps with different statuses.
        //createoppys[0].stageName='Negotiation';
        createoppys[0].Total_Contract_Value_TCV__c=5454;
        createoppys[0].stageName='Closed Won';
        
        createoppys[1].Total_Contract_Value_TCV__c=5454;
        createoppys[1].stageName='Closed Won';
        update createoppys;
        
        
    }
    
    
}