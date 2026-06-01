/* Author: Manas Kumar Behera
 * Date: 23-09-2019
 * Description: 
 * Change log:
 * Name:					Date:				Change:
 * Lars Østergaard			17/Sep/2020			SFT-4066: Updated fetchObjectRecordFieldsAsJSON to pass a List of Strings of fields 
 * 												to not pass back - removing the same from ChildCaseActionHelper.js and including the Priority field
 */

public class ChildCaseActionController {
    
    @AuraEnabled 
    public static Map<Id, String> fetchRecordTypeValuesByUser(String objectName){
        return RecordTypeUtil.getMapOfAvailableRecordTypeIdsByLabel(objectName);
    }
    
    @AuraEnabled
    public static String fetchObjectRecordFieldsAsJSON(String recordId) {
       
        List<String> fieldsToRemove = new List<String>{
            'Id',
            'CaseNumber',
        	'OwnerId',
        	'Case_Owner_Formula__c',
        	'Status',
            'Priority'
            };
        
        return JsonUtil.getObjectRecordFieldsAsJSON(recordId, fieldsToRemove);
    }
}