/* Author: Manas Kumar Behera
 * Date: 23-09-2019
 * Description: 
 * Method: getObjectRecordFieldsAsJSON - This function gets an object's fields with value based on a record ID - except for any fields provided in the fieldsToRemove List
 * Change log:
 * Name:					Date:				Change:
 * Lars Østergaard			17/Sep/2020			SFT-4066: Updated to take a List of Strings of fields to not pass back to make this dynamic
 */

public class JsonUtil {
    
    @AuraEnabled
    public static string getObjectRecordFieldsAsJSON(String recordId, List<String> fieldsToRemove) {
        // First we cast the recordId string to an Id
        Id recordIdConvert = Id.valueOf(recordId);
        
        // Then we determine the sObject based on recordId
        sObjectType objectType = recordIdConvert.getsobjecttype();
        String objectName = recordIdConvert.getSobjectType().getDescribe().getName();           
        
        // Put object fields in map
        Map<String, Schema.SObjectField> objectFields = objectType.getDescribe().fields.getMap();    
        
        // Iterate through all field in map and build query - build only list of fields user has access to
        string soqlQuery = 'SELECT ';     
        for (Schema.SObjectField field : objectFields.values()){
            if (field.getDescribe().isAccessible()){
                soqlQuery += field.getDescribe().getName() + ',';
            }
        }
        
        // Finish off the query string
        soqlQuery =  soqlQuery.removeEnd(',');
        soqlQuery += ' FROM ' +objectName +' WHERE ID = \'' + recordId +'\'' ;
        
        // Perform the query
        List<sObject> resultsList = Database.query(soqlQuery);
        
        // As the query contains unwanted attributes 
        // See https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/apex_class_System_Json.htm
        // We remove these attribute from JSON
        Map<String, Object> resultMap = (Map<String,Object>)JSON.deserializeUntyped(JSON.serialize(resultsList[0]));
		//we always remove the attributes field on top of any fields provided in the method argument
        fieldsToRemove.add('attributes');
        removeAttributes(resultMap, fieldsToRemove);

        return JSON.serializePretty(resultMap);
    }
    
    private static void removeAttributes(Map<String, Object> jsonObj, List<String> fieldsToRemove)  {
        for (String key : jsonObj.keySet()) {
            for (String field : fieldsToRemove){
                if (key == field) {
                    jsonObj.remove(key);                  
                } else {
                    if (jsonObj.get(key) instanceof Map<String, Object>) {
                        removeAttributes((Map<String,Object>)jsonObj.get(key), fieldsToRemove);
                    }
                }
            }
        }   
    }
}