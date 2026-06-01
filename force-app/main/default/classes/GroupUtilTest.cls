@IsTest
public class GroupUtilTest {
	
    @IsTest
    public static void testGetMapOfQueueIdsByDeveloperNames(){
        // We know that many queues exist (and may be added or deprecated in future)
        // But we check if the IoT_Queue group exists, and there are more queues overall (size > 1)
        Map<String, Id> mapOfQueueIdsByDeveloperNames = new Map<String, Id>();
        
        // Execute
        Test.startTest();
        mapOfQueueIdsByDeveloperNames = GroupUtil.getMapOfQueueIdsByDeveloperNames();
        Test.stopTest();
        
        // Assert
        System.assert(mapOfQueueIdsByDeveloperNames.keySet().contains(Dictionary.GROUP_QUEUE_DEVELOPERNAME_IoTQueue));
        System.assert(mapOfQueueIdsByDeveloperNames.keySet().size()>1);
    }
}