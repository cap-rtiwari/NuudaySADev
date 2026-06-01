@isTest
public class RemoveDuplicatesListTest {

    @isTest
    static void testRemoveDuplicatesWithDuplicates() {
        // Create a test request object with duplicate strings in list1
        RemoveDuplicatesList.Request testRequest = new RemoveDuplicatesList.Request();
        testRequest.list1 = new List<String>{'apple', 'orange', 'banana', 'apple', 'grape', 'orange'};

        // Invoke the removeDuplicates method
        List<List<String>> result = RemoveDuplicatesList.removeDuplicates(new List<RemoveDuplicatesList.Request>{testRequest});

        // Verify the result
        System.assertEquals(1, result.size());
        List<String> uniqueList = result.get(0);
        System.assertEquals(4, uniqueList.size()); // Duplicates should be removed
        System.assertEquals('apple', uniqueList[0]);
        System.assertEquals('banana', uniqueList[1]);
        System.assertEquals('grape', uniqueList[2]);
        System.assertEquals('orange', uniqueList[3]);
    }

    @isTest
    static void testRemoveDuplicatesWithoutDuplicates() {
        // Create a test request object without duplicates in list1
        RemoveDuplicatesList.Request testRequest = new RemoveDuplicatesList.Request();
        testRequest.list1 = new List<String>{'apple', 'orange', 'banana', 'grape'};

        // Invoke the removeDuplicates method
        List<List<String>> result = RemoveDuplicatesList.removeDuplicates(new List<RemoveDuplicatesList.Request>{testRequest});

        // Verify the result
        System.assertEquals(1, result.size());
        List<String> uniqueList = result.get(0);
        System.assertEquals(4, uniqueList.size()); // No duplicates, list size remains the same
        System.assertEquals('apple', uniqueList[0]);
        System.assertEquals('banana', uniqueList[1]);
        System.assertEquals('grape', uniqueList[2]);
        System.assertEquals('orange', uniqueList[3]);
    }
}