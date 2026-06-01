/**
 * @File Name          : Full_TermOverviewTest.cls
 * @Description        : 
 * @Author             : ChangeMeIn@UserSettingsUnder.SFDoc
 * @Group              : 
 * @Last Modified By   : ChangeMeIn@UserSettingsUnder.SFDoc
 * @Last Modified On   : 13.3.2020 14.22.08
 * @Modification Log   : 
 * Ver       Date            Author                 Modification
 * 1.0    13.3.2020   ChangeMeIn@UserSettingsUnder.SFDoc    Initial Version
**/
@isTest public with sharing class Full_TermOverviewTest {

    static void makeData(){

        List<Account> createAccount = TestDataUtil.createNewAccount(2);
        Insert createAccount;

        List<Contract> createContract = TestDataUtil.createContract(2);
        Insert createContract;

        ContractTermInfo__c nonStdTerms = new ContractTermInfo__c(Contract__c = createContract[0].Id, Commitment_Term__c='10',Cancellation_term__c = 10,payment_term__c = 10,Immediate_Credit__c= true,Exemption_for_specific_fees__c= true,Exemption_from_using_SE__c= true,Wait_Listed__c= true,RTILBA__c= true,Other__c= true,Other_Non_Standard_Term__c='test',Product_Group__c='iOT');
        insert nonStdTerms;

        AccountContractTermInfo__c AccNonStdTerms = new AccountContractTermInfo__c(Contract_term_info_Master_Detail__c=nonStdTerms.id, Account_Master_Detail__c=createAccount[0].id);
        insert AccNonStdTerms;
        system.debug('AccNonStdTerms' + AccNonStdTerms); 
        // Contract_term_info_Master_Detail__c = nonStdTerms[0].id

    }

    static testMethod void testgetNonstdTermsData(){
       
        makeData();
        Full_TermOverview.Full_TermsOverviewWrapper testwrapper = Full_TermOverview.getTermOverviewData((String)[SELECT Name from AccountContractTermInfo__c LIMIT 1].Name);
        system.debug('testwrapper: ' + testwrapper);
        system.assertEquals(testwrapper.accountName, 'TDCtest');

    }
    
    

}