@IsTest
public class CreateAdministrativeCaseControllerTest {
    
    @IsTest
    public static void testFetchOrderRequestRecordTypeId(){
        String orderRequestId;
        
        // Execute
        Test.startTest();
        orderRequestId = CreateAdministrativeCaseController.fetchOrderRequestRecordTypeId('Case', Dictionary.CASE_RECORDTYPE_DEVNAME_ORDER_REQUEST);
        Test.stopTest();
        
        // Assert
        System.assertNotEquals(null, orderRequestId);
    }
}