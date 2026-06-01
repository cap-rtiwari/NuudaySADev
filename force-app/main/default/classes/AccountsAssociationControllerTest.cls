@IsTest
public class AccountsAssociationControllerTest {

    // Test data preparation which is used in test methods.
    @TestSetup
    static void makeData(){
        List<Account> createAccounts = TestDataUtil.createNewAccount(2);
        for(Account acc: createAccounts){
            acc.UltimateMotherKIS__c = '1234';
            acc.Inactive__c =false;
            acc.Order_Entitlement_Token__c = 'Hest';
        }
        insert createAccounts;
        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(2);
        for(Opportunity opp :createoppys){
            opp.AccountId = createAccounts[0].Id;
            opp.Old_ACV_value__c = 1234;
        }

        //Test.startTest();
        List<Contract> activeContracts = TestDataUtil.createActiveContract(createAccounts[0].Id,'','IoT');
        //Test.stopTest();

        insert createoppys;
        //Preparing 2 opps with different statuses.
        createoppys[0].stageName='Negotiation';
        createoppys[1].Total_Contract_Value_TCV__c=5454;
        createoppys[1].ContractId = activeContracts[0].Id;
        createoppys[1].stageName='Closed Won';
        update createoppys;
    }

    @IsTest
    public static void ABSPlanProductTriggerTest(){
        Map<Id,Profile> Profiles= new Map<Id,Profile>([SELECT Id,Name FROM Profile WHERE Name NOT IN('TDC IT Administrator','Project  - Administrator','System Administrator')]);
        Map<Id,GroupMember> UserOrGroupMaps = new Map<Id,GroupMember>();  
        for (GroupMember gm : [SELECT Group.Name, Group.DeveloperName, UserOrGroupId FROM GroupMember  WHERE Group.DeveloperName = 'SPOC_Users_Group' OR
                               Group.DeveloperName = 'Secret_Accounts_User_Group' ]) {
                                   UserOrGroupMaps.put(gm.UserOrGroupId,gm);
                               }
        List<User> users = [SELECT Id FROM User WHERE ProfileId IN: Profiles.keySet() AND Id NOT IN : UserOrGroupMaps.keySet() AND IsActive = TRUE ];
        Boolean Error = false;
        System.runAs(users[0]){
            Test.startTest();
            try{
                List<Account> createAccount = [SELECT Id FROM Account LIMIT 1];
                for(Account acc: createAccount){
                    acc.UltimateMotherKIS__c = '1234';
                    acc.Inactive__c =false;
                }
                update createAccount;
                ABSplan_Product__c ABSP = new ABSplan_Product__c(Account__c = createAccount[0].Id);
                insert ABSP;
            }
            catch(Exception e){
                //Assert.isTrue(e.getMessage().contains('Insert Failed.'), e.getMessage());
                Error = true;
            }
            Test.stopTest();
        }
        Assert.isTrue(Error);
        List<ABSplan_Product__c> ABSPlanProd = [SELECT Id FROM ABSplan_Product__c];
        Assert.areEqual(0, ABSPlanProd.size());
    }
    
    @IsTest
    public static void contractTemscreationtest() {
        List<Account> createAccount = TestDataUtil.createNewAccount(3);
        for(Account acc: createAccount){
            acc.UltimateMotherKIS__c = '1234';
            acc.Inactive__c =false;
        }
        insert createAccount;
        ABSplan_Product__c ABSP = new ABSplan_Product__c(Account__c = createAccount[0].Id);
        insert ABSP;
        AccountwithABSProduct__c AwithABSP = new AccountwithABSProduct__c(ABSplan_Product__c = ABSP.Id,Account__c = createAccount[1].Id);
        insert AwithABSP;

        AccountsAssociationController.accountListWrapper obj = new AccountsAssociationController.accountListWrapper(true,createAccount[0],false, null);
        List<AccountsAssociationController.accountListWrapper> wrapList = new List<AccountsAssociationController.accountListWrapper>();
        wrapList.add(obj);

        Test.startTest();
        AccountsAssociationController.fetchAccountWrapper(String.valueOf(ABSP.Id));
        //AccountsAssociationController.CreateRelatedAccounts(String.valueOf(obj),String.valueOf(ABSP.Id));
        //SFT-1395: Updated the usage of serialization
        Boolean result = AccountsAssociationController.CreateRelatedAccounts(JSON.serialize(wrapList),String.valueOf(ABSP.Id));
        Test.stopTest();

        List<AccountwithABSProduct__c> AwithABSPAfterTest = [SELECT Id, Account__c FROM AccountwithABSProduct__c WHERE ABSplan_Product__c =: ABSP.Id];
        Assert.isFalse(AwithABSPAfterTest.isEmpty(), 'Should not be empty');
        for(AccountwithABSProduct__c rec : AwithABSPAfterTest) {
            Assert.areEqual(rec.Account__c, createAccount[0].Id);
        }
        Assert.isTrue(result);
    }

    @IsTest
    public static void testAccountAssociationFromAccount() {
        
        List<Account> insertAccountList = [SELECT Id FROM Account WHERE Inactive__c=FALSE];

        Test.startTest();
        List<AccountsAssociationController.accountListWrapper> wrapList = AccountsAssociationController.fetchAccountWrapper(String.valueOf(insertAccountList[0].Id));
        //Selecting both the accounts
        for(AccountsAssociationController.accountListWrapper wrapper:wrapList){
            wrapper.isChecked = true;
            wrapper.token = 'Hest';
        }
        
        Boolean accountAssociationAccountResult = AccountsAssociationController.UpsertTokenOnAccounts(JSON.serialize(wrapList),'Hest');
        Test.stopTest();
        Assert.isTrue(accountAssociationAccountResult);
    }
    //SFT-1395: Test method to verify account association from Opportunity scenario. 
    //
    @IsTest
    public static void testAccountAssociationFromOpp() {
        
        List<Account> insertAccountList = [SELECT Id FROM Account WHERE Inactive__c=false];
        List<Opportunity> insertOppList = [SELECT Id FROM Opportunity];
        
        Test.startTest();
        List<AccountsAssociationController.accountListWrapper> wrapList = AccountsAssociationController.fetchAccountWrapper(String.valueOf(insertOppList[0].Id));
        //Selecting both the accounts
        for(AccountsAssociationController.accountListWrapper wrapper:wrapList){
            wrapper.isChecked = true;
        }
        //AccountsAssociationController.CreateRelatedAccounts(String.valueOf(obj),String.valueOf(ABSP.Id));
        //SFT-1395: Updated the usage of serialization
        Boolean accountAssociationResult = AccountsAssociationController.CreateRelatedAccounts(JSON.serialize(wrapList),String.valueOf(insertOppList[0].Id));
        Boolean showButtonOutput1 = AccountsAssociationController.getShowButtonVisibility(insertOppList[0].Id);
        Boolean showButtonOutput2 = AccountsAssociationController.getShowButtonVisibility(insertOppList[1].Id);
        Boolean IsValidUser = AccountsAssociationController.validateUserAccess();
        Test.stopTest();
        //Verifying successful execution of CreateRelatedAccounts method
        Assert.isTrue(accountAssociationResult);
        //getShowButtonVisibility will return true if opp is not closed
        Assert.isTrue(showButtonOutput1);
        //getShowButtonVisibility will return false if opp is closed
        Assert.isFalse(showButtonOutput2);
        //Is valid user
        Assert.isTrue(IsValidUser);
    }

    @IsTest
    public static void testFetchAccountWrapperContract() {

        Opportunity opp = [SELECT Id, Opportunity_Number__c, AccountId FROM Opportunity WHERE Old_ACV_value__c = 1234 LIMIT 1];
        Contract con = [SELECT Id FROM Contract LIMIT 1];
        con.SBQQ__Opportunity__c = opp.Id;
        con.SourceOpportunity__c = opp.Opportunity_Number__c;
        update con;
        Test.startTest();
        List<AccountsAssociationController.accountListWrapper> wrapList = AccountsAssociationController.fetchAccountWrapper(String.valueOf(con.Id));
        Test.stopTest();
        System.debug('WarpList: '+wrapList);
        Assert.areEqual(1, wrapList.size(), 'Only one should be returned');
        Assert.isFalse(wrapList[0].isAlreadyChecked);
        Assert.isFalse(wrapList[0].isChecked);
        Assert.isNull(wrapList[0].token);
    }
    
}