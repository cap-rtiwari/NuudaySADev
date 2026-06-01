/* Author: Nicky Torstensson
 * Date: 07-10-2019
 * Description: Controller for lightning component, that creates an order request case. 
 * The lightning component is implemented on a quick action Create Administrative Order Request Case on the Account Campaign Member object
 * SFT-2222
 */ 
public class CreateAdministrativeCaseController {
    @AuraEnabled 
    public static String fetchOrderRequestRecordTypeId(String objectApiName, String developerName){
        return String.valueOf(RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName(objectApiName, developerName));
    }
}