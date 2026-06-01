@IsTest
private class GDPR_ParentChange_StampingTest {

    @IsTest
    static void testHandleParentChange() {
        // Create test data
        List<String> concatenatedIdList = new List<String>();
        concatenatedIdList.add('001000000000001;001000000000002');

        // Call the handleParentChange method
        Test.startTest();
        GDPR_ParentChange_Stamping.handleParentChange(concatenatedIdList);
        Test.stopTest();

        //Check if apex job was enqueued
        List<AsyncApexJob> APJ = [SELECT Id, Status FROM AsyncApexJob];
        Assert.areEqual(1, APJ.size(), 'One job was enqueued and completed');
        Assert.areEqual('Completed', APJ[0].Status, 'Job was completed');
    }

    @IsTest
    static void testHandleParentChangeWithEmptyList() {
        // Create an empty list
        List<String> concatenatedIdList = new List<String>();

        // Call the handleParentChange method
        Test.startTest();
        GDPR_ParentChange_Stamping.handleParentChange(concatenatedIdList);
        Test.stopTest();

        //Check if apex job was enqueued
        List<AsyncApexJob> APJ = [SELECT Id, Status FROM AsyncApexJob];
        Assert.isTrue(APJ.isEmpty(), 'No jobs enqueued');
    }

    @IsTest
    static void testHandleParentChangeWithNullAndEmptyValues() {
        // Create test data with null and empty values
        List<String> concatenatedIdList = new List<String>();
        concatenatedIdList.add(';');
        concatenatedIdList.add(null);
        concatenatedIdList.add('   ');

        // Call the handleParentChange method
        Test.startTest();
        GDPR_ParentChange_Stamping.handleParentChange(concatenatedIdList);
        Test.stopTest();

        //Check if apex job was enqueued
        List<AsyncApexJob> APJ = [SELECT Id, Status FROM AsyncApexJob];
        Assert.isTrue(APJ.isEmpty(), 'No jobs enqueued');
    }

    @IsTest
    static void testHandleParentChangeWithNullAndEmptyOneRealValues() {
        // Create test data with null and empty values
        List<String> concatenatedIdList = new List<String>();
        concatenatedIdList.add(';');
        concatenatedIdList.add(null);
        concatenatedIdList.add('   ');
        concatenatedIdList.add('001000000000001');

        // Call the handleParentChange method
        Test.startTest();
        GDPR_ParentChange_Stamping.handleParentChange(concatenatedIdList);
        Test.stopTest();

        //Check if apex job was enqueued
        List<AsyncApexJob> APJ = [SELECT Id, Status FROM AsyncApexJob];
        Assert.isFalse(APJ.isEmpty(), 'Should be a job');
        Assert.areEqual(1, APJ.size(), 'One job was enqueued and completed');
        Assert.areEqual('Completed', APJ[0].Status, 'Job was completed');
    }
}