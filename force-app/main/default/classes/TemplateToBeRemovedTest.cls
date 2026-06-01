@IsTest
private class TemplateToBeRemovedTest {

    @IsTest
    static void testTemplateToBeRemoved() {
        // Create test data
        List<TemplateToBeRemoved.Request> requestList = new List<TemplateToBeRemoved.Request>();
        TemplateToBeRemoved.Request request = new TemplateToBeRemoved.Request();
        request.list1 = new List<String>{'10','20','30','40','45','70','80','90'};
        requestList.add(request);

        // Call the templateToBeRemoved method
        Test.startTest();
        List<List<String>> result = TemplateToBeRemoved.templateToBeRemoved(requestList);
        Test.stopTest();

        // Verify the result
        Assert.areEqual(1, result.size());
        List<String> removedTemplates = result[0];
        Assert.areEqual(0, removedTemplates.size());
    }

    @IsTest
    static void testTemplateToBeRemovedWithEmptyList() {
        // Create an empty list in the request
        List<TemplateToBeRemoved.Request> requestList = new List<TemplateToBeRemoved.Request>();
        TemplateToBeRemoved.Request request = new TemplateToBeRemoved.Request();
        request.list1 = new List<String>();
        requestList.add(request);

        // Call the templateToBeRemoved method
        Test.startTest();
        List<List<String>> result = TemplateToBeRemoved.templateToBeRemoved(requestList);
        Test.stopTest();

        // Verify the result
        Assert.areEqual(1, result.size());
        List<String> removedTemplates = result[0];
        Assert.areEqual(8, removedTemplates.size());
    }
}