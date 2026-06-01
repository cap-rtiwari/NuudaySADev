/**
 * @File Name          : Full_ShowMessageOnOpp_NonStdCtrlTest.cls
 * @Description        : 
 * @Author             : Srinath Vallab
 * @Group              : 
 * @Last Modified By   : Srinath Vallab
 * @Last Modified On   : 11/22/2019, 10:38:19 AM
 * @Modification Log   : 
 * Ver       Date            Author      		    Modification
 * 1.0    11/18/2019   Srinath Vallab     Initial Version
**/
@isTest
private with sharing class Full_ShowMessageOnOpp_NonStdCtrlTest {
    @TestSetup
    private static void makeData(){
        List<Account> createAccount = TestDataUtil.createNewAccount(1);
        Insert createAccount;

        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(3);
        createoppys[0].AccountId = createAccount[0].Id;
        createoppys[0].Name = 'Opp with finance sign off';

        createoppys[1].AccountId = createAccount[0].Id;
        createoppys[1].WOW_Categorization__c = 'Non-standard';
        createoppys[1].Name = 'Opp with Case';

        createoppys[2].AccountId = createAccount[0].Id;
        createoppys[2].Name = 'Opp without case and finance sign off';
        Insert createoppys;

        Finance_Sign_off__c financeSignRec = TestDataUtil.createFinanceSignOff(false,createAccount[0].Id,createoppys[0].Id,'IoT');
        financeSignRec.recordTypeId =Schema.SObjectType.Finance_Sign_off__c.getRecordTypeInfosByDeveloperName().get('Payment_Terms_Approval').getRecordTypeId();
        financeSignRec.status__c = 'Approved';
        insert financeSignRec;

        Case cRec = TestDataUtil.createCase(false, 'Bid_Intelligence_Handling', createAccount[0].Id , createoppys[1].Id);
        cRec.Status = 'Closed';
        cRec.Sign_off_acquired__c = 'Yes';
        cRec.Working_Area__c = 'Pricing';
        cRec.General_Salesforce_Terms_Update__c = 'Yes';
        cRec.Implementation_Required__c = 'No';
        cRec.Cancellation_Contract_Products__c = 'IoT';
        cRec.Cancellation_Term_approval__c ='Yes';
        cRec.Cancellation_days__c = 12;
        cRec.Commitment_Contract_Products__c  = 'IoT';
        cRec.Commitment_days__c = '18';
        cRec.Commitment_term_approval__c = 'Yes';
        cRec.Expected_Contract_Duration_Years__c = 1;
        cRec.Customer_s_Deadline__c = System.today();
        insert cRec;
        
        system.debug('case insert::::::'+cRec);
                   
    }
    
    private static testmethod void  testgetMessageOnOpp(){
        //Testing Opportunity with approved finance sign off
        Boolean finOutput = Full_ShowMessageOnOpp_NonStdCtrl.getMessageOnOpp([SELECT Id FROM Opportunity WHERE Name  ='Opp with finance sign off' ].Id);
        system.assertEquals(true,finOutput);
        
        //Testing Opportunity with approved terms on case
        Boolean caseOutput = Full_ShowMessageOnOpp_NonStdCtrl.getMessageOnOpp([SELECT Id FROM Opportunity WHERE Name  ='Opp with Case' ].Id);
        system.assertEquals(true,caseOutput);

        //Testing Opportunity without approved terms
        Boolean negativeOutput = Full_ShowMessageOnOpp_NonStdCtrl.getMessageOnOpp([SELECT Id FROM Opportunity WHERE Name  ='Opp without case and finance sign off' ].Id);
        system.assertEquals(false,negativeOutput);
        
        //Testing Opportunity with Framework Agreement
        String frameworkAgreementId = Full_ShowMessageOnOpp_NonStdCtrl.getContractInfoOnOpp([SELECT Id FROM Opportunity WHERE Name  ='Opp without case and finance sign off' ].Id);
        
    }
}