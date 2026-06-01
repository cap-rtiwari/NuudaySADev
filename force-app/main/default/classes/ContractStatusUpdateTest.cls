@IsTest
public class ContractStatusUpdateTest {

    public static Integer NUM_ACC_RECORDS = 1;
    public static Integer NUM_CONTRACT_RECORDS = 2;
    @TestSetup
    static void testSetup() {
        Map<String, Id> mapAccountRecordTypes = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Account');
        Id accRecordtypeId = mapAccountRecordTypes.get(Dictionary.ACCOUNT_RECORDTYPE_DEVNAME_LARGE);
        Account acc = TestDataFactory.createAccountRecords(NUM_ACC_RECORDS, accRecordtypeId, 'KA')[0];
        insert acc;

        // Create a test Opportunity associated with the test Account
        Opportunity testOpportunity = TestDataUtil.createOpportunity(true, acc.Id);

        // Create test Contracts associated with the test Account
        List<Contract> contractList = TestDataUtil.createContract(NUM_CONTRACT_RECORDS, acc.Id);

        contractList[0].Name = 'TDCContracttest1';
        contractList[0].SBQQ__Opportunity__c = testOpportunity.Id;

        contractList[1].Name = 'TDCContracttest2';
        contractList[1].SBQQ__Opportunity__c = testOpportunity.Id;
        insert contractList;
    }

    @IsTest
    static void testCountContactUnderAccount() {

        Opportunity testOpportunity = [SELECT Id FROM Opportunity LIMIT 1];
        // Call the method to test
        Test.startTest();
        Integer contractCount = ContractStatusUpdate.countContactUnderAccount(testOpportunity.Id);
        Test.stopTest();

        // Verify the result
        Assert.areEqual(2, contractCount, 'Contract count should be 2 for the given Opportunity');
    }

    @IsTest
    static void isReminderUpdatedEnterprise() {
        Opportunity testOpportunity = [SELECT Id FROM Opportunity LIMIT 1];
        List<Contract> contractToUpdate = [SELECT Id, ReviewContractsModalVisible__c FROM Contract];
        for(Integer i = 0; i < NUM_CONTRACT_RECORDS;i++) {
            Assert.areEqual(true, contractToUpdate[i].ReviewContractsModalVisible__c);
        }
        // delete one contract so we know which one will be changed since the method just takes a random contract under opportunity
        delete contractToUpdate[0];

        Test.startTest();
        Id updatedContract = ContractStatusUpdate.setIsReminderVisible(testOpportunity.Id);
        Test.stopTest();

        List<Contract> contractUpdated = [SELECT Id, ReviewContractsModalVisible__c FROM Contract WHERE Id = :updatedContract];
        Assert.areEqual(false, contractUpdated[0].ReviewContractsModalVisible__c);
        Assert.areEqual(updatedContract, contractToUpdate[1].Id);
    }

    @IsTest
    static void isReminderUpdatedSMB() {
        List<Account> accounts = [SELECT Id FROM Account];
        accounts[0].Segment_Level2__c = 'B';
        accounts[1].Segment_Level2__c = 'B';
        update accounts;
        Opportunity testOpportunity = [SELECT Id FROM Opportunity LIMIT 1];
        List<Contract> contractToUpdate = [SELECT Id, ReviewContractsModalVisible__c FROM Contract];
        for(Integer i = 0; i < NUM_CONTRACT_RECORDS;i++) {
            Assert.areEqual(true, contractToUpdate[i].ReviewContractsModalVisible__c);
        }
        // delete one contract so we know which one will be changed since the method just takes a random contract under opportunity
        delete contractToUpdate[0];

        Test.startTest();
        Id updatedContract = ContractStatusUpdate.setIsReminderVisible(testOpportunity.Id);
        Test.stopTest();

        List<Contract> contractUpdated = [SELECT Id, ReviewContractsModalVisible__c FROM Contract WHERE Id = :updatedContract];
        Assert.areEqual(false, contractUpdated[0].ReviewContractsModalVisible__c);
        Assert.areEqual(updatedContract, contractToUpdate[1].Id);
    }

    @IsTest
    static void isReminderUpdatedSEL() {
        List<Account> accounts = [SELECT Id FROM Account];
        accounts[0].Segment_Level2__c = 'SEL';
        accounts[1].Segment_Level2__c = 'SEL';
        update accounts;
        Opportunity testOpportunity = [SELECT Id FROM Opportunity LIMIT 1];
        List<Contract> contractToUpdate = [SELECT Id, ReviewContractsModalVisible__c FROM Contract];
        for(Integer i = 0; i < NUM_CONTRACT_RECORDS;i++) {
            Assert.areEqual(true, contractToUpdate[i].ReviewContractsModalVisible__c);
        }
        // delete one contract so we know which one will be changed since the method just takes a random contract under opportunity
        delete contractToUpdate[0];

        Test.startTest();
        Id updatedContract = ContractStatusUpdate.setIsReminderVisible(testOpportunity.Id);
        Test.stopTest();

        List<Contract> contractUpdated = [SELECT Id, ReviewContractsModalVisible__c FROM Contract WHERE Id = :updatedContract];
        Assert.areEqual(false, contractUpdated[0].ReviewContractsModalVisible__c);
        Assert.areEqual(updatedContract, contractToUpdate[1].Id);
    }
}