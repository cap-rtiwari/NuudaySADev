/**
 * @File Name          : ContractTermsControllerTest.cls
 * @Description        : Tests ContractTermsController
 * @Author             : Srinath Vallab
 * @Group              : 
 * @Last Modified By   : Lars Østergaard
 * @Last Modified On   : 2021-04-15
 * @Modification Log   : 
 * Ver      Date           Author              Modification
 * 1.0      2019-12-06     Srinath Vallab         Initial Version
 * 2.0    2021-04-15    Lars Østergaard      SFT-4993: Removed debug log lines and reduced the number of ContentVersion records created from 11 to 5 
 *                          to improve performance as the test was throwin CPU timoung limit exceptions
**/
@IsTest
public class ContractTermsControllerTest {
    @IsTest
    static void contractTemscreationtest() {

        List<String> ProductList = new List<String>();
        ProductList.add('IoT');
        List<Account> createAccount = TestDataUtil.createNewAccount(2);
        insert createAccount;

        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(1);
        createoppys[0].AccountId = createAccount[0].Id;
        createoppys[0].WOW_Categorization__c = 'Non-standard';
        insert createoppys;

        List<Contract> createContracts = TestDataUtil.createActiveContract(createAccount[0].Id, String.valueOf(createoppys[0].Opportunity_Number__c), ProductList[0], 4);

        Map<Id, Contract> contractsMap = new Map<Id, Contract>(createContracts);
        Set<Id> frameworkIds = new Set<Id>();
        frameworkIds.addAll(contractsMap.keySet());

        createoppys[0].ContractId = createContracts[0].Id;
        createoppys[0].Associated_Account_Ids__c = createAccount[1].Id;
        update createoppys;

        Contact con = TestDataUtil.createContact(true, createAccount[0].Id);

        Finance_Sign_off__c finso = TestDataUtil.createFinanceSignOff(false, createAccount[0].Id, createoppys[0].Id, 'IoT');
        finso.Status__c = 'Approved';
        finso.Expiry_Date_of_Temporary_Credit_Limit__c = Date.newInstance(2019, 12, 12);
        finso.Temporary_Credit_Limit__c = 12.00;
        finso.Payment_Term__c = '12';
        insert finso;

        List<Case> caseListToInsert = new list<Case>();
        List<Case> caseListToUpdate = new list<Case>();
        //Bid intelligent case
        Case c = TestDataUtil.createCase(false, 'Bid_Intelligence_Request', createAccount[0].Id, createoppys[0].Id);
        c.ContactId = con.Id;
        c.Cancellation_Contract_Products__c = 'IoT;Mobile Telephony';
        c.Commitment_Contract_Products__c = 'IoT;Mobile Telephony';
        c.Commitment_days__c = '18';
        c.Cancellation_days__c = 12;
        c.Working_Area__c = 'Pricing';
        c.Product_Area__c = 'Andet';
        c.Customer_s_Deadline__c = System.today().addDays(10);
        c.Expected_Contract_Duration_Years__c = 1;
        caseListToInsert.add(c);
        //Sign off customer care
        Case c2 = TestDataUtil.createCase(false, 'SignOff_Customer_Care', createAccount[0].Id, createoppys[0].Id);
        c2.ContactId = con.Id;
        c2.Immediate_Credit__c = true;
        c2.RTILBA__c = true;
        c2.Exemption_from_using_SE__c = true;
        c2.Whitelisted_Customers__c = true;
        c2.Wait_Listed__c = true;
        c2.Exemption_for_specific_fees__c = true;
        c2.Customer_Care_Contract_Products__c = 'IoT;Mobile Telephony';
        caseListToInsert.add(c2);
        insert caseListToInsert;

        Test.startTest();
        //Close the case by updating the status and necessary information.
        c.Status = 'Closed';
        c.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Bid_Intelligence_Handling').getRecordTypeId();
        c.Commitment_term_approval__c = 'Yes';
        c.Cancellation_Term_approval__c = 'Yes';
        c.Sign_off_acquired__c = 'Yes';
        c.General_Salesforce_Terms_Update__c = 'Yes';
        c.Implementation_Required__c = 'No';
        c.Contract_Monitoring__c = 'No';
        c.Terminaltilskud_Approval__c = 'No';
        caseListToUpdate.add(c);

        c2.Status = 'Closed';
        c2.Sign_off_acquired__c = 'Yes';
        c2.General_Salesforce_Terms_Update__c = 'Yes';
        c2.Request_for_Termination_Binding_Terms__c = 'No';
        caseListToUpdate.add(c2);
        update caseListToUpdate;

        Map<Id, List<String>> ContractProductsList = new Map<Id, List<String>>();
        ContractProductsList.put(createContracts[0].Id, ProductList);

        ContractTermsController.createContractTermInfoRecords(ContractProductsList);
        ContractTermsController.createAccountContractTermInfoRecordsAll(createoppys);
        ContractTermsController.createAccountContractTermInfoRecordsSKI(createoppys);
        ContractTermsController.createSKIContractTermInfoRecords(contractsMap, frameworkIds);
        //SFT-1395: Testing contractterminfo record update
        List<ContractTermInfo__c> updatedContractTermInfoRecs = [
                SELECT Id, Product_Group__c, Commitment_Term__c, Cancellation_Term__c, Payment_Term__c,
                        Immediate_Credit__c, RTILBA__c, Exemption_from_using_SE__c, Whitelisted_Customers__c, Wait_Listed__c, Exemption_for_specific_fees__c
                FROM ContractTermInfo__c
                WHERE Contract__c = :createContracts[0].Id
        ];
        Test.stopTest();
        //Contract term info record will be updated with values.
        Assert.areEqual(1, updatedContractTermInfoRecs.size());
        Assert.isTrue(c.Cancellation_Contract_Products__c.contains(updatedContractTermInfoRecs[0].Product_Group__c));
        Assert.areEqual(c.Commitment_days__c, updatedContractTermInfoRecs[0].Commitment_Term__c);
        Assert.areEqual(c.Cancellation_days__c, updatedContractTermInfoRecs[0].Cancellation_Term__c);
        //Asserting fields of sign off customer care case
        Assert.areEqual(c2.Immediate_Credit__c, updatedContractTermInfoRecs[0].Immediate_Credit__c);
        Assert.areEqual(c2.RTILBA__c, updatedContractTermInfoRecs[0].RTILBA__c);
        Assert.areEqual(c2.Exemption_from_using_SE__c, updatedContractTermInfoRecs[0].Exemption_from_using_SE__c);
        Assert.areEqual(c2.Whitelisted_Customers__c, updatedContractTermInfoRecs[0].Whitelisted_Customers__c);
        Assert.areEqual(c2.Wait_Listed__c, updatedContractTermInfoRecs[0].Wait_Listed__c);
        Assert.areEqual(c2.Exemption_for_specific_fees__c, updatedContractTermInfoRecs[0].Exemption_for_specific_fees__c);
        //SFT-1395: Verifying if non standard terms are created correctly in associated accounts scenario.
        List<AccountContractTermInfo__c> insertedNonStandTerms = [
                SELECT Id
                FROM AccountContractTermInfo__c
                WHERE Contract_term_info_Master_Detail__c = :updatedContractTermInfoRecs[0].Id
        ];

        //Two records will be inserted in to non standard terms object for associated accounts.
        Assert.areEqual(2, insertedNonStandTerms.size());
    }
}