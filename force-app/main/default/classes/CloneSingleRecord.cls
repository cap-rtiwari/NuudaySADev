/*********************************************************************************************************************
* Author    :Frederik Nissen
* Date      :11 April, 2019
* Purpose   :Generic class used in lightning components - returns a string with all fields and values of record.
			 Useful when cloning records  
********************************************************************************************************************/

public class CloneSingleRecord {
    
    @AuraEnabled
    public static string CloneSingleRecord(String recordId) {
    
    //Determines the sObject based on recordId
    Id recordIdConvert = Id.valueOf(recordId);
    sObjectType sObjectType = recordIdConvert.getsobjecttype();
    String objectName = recordIdConvert.getSobjectType().getDescribe().getName();
        
     // map of all fields in the object
  	Map<String, Schema.SObjectField> objectFields = sObjectType.getDescribe().fields.getMap();    
   	  
    //Iterate through all field in map and build query - build only list of fields user has access to
    string soqlQuery = 'SELECT ';     
    for(Schema.SObjectField field : objectFields.values()){
        if(field.getDescribe().isAccessible()){
        soqlQuery += field.getDescribe().getName() + ',';
        }
    }	
   	soqlQuery =  soqlQuery.removeEnd(',');
    soqlQuery += ' FROM ' +objectName +' WHERE ID = \'' + recordId +'\'' ;     
    system.debug(soqlQuery);
    
    //Queries the record using recordId and the sobject - Stores result in resultsList    
    list<sObject> resultsList = Database.query(soqlQuery);
        
    //remove Attribute property from JSON
    map<string, object> resultMap = (Map<String,Object>)JSON.deserializeUntyped(JSON.serialize(resultsList[0]));
    removeAttributes(resultMap);

    //Converts map to JSON and returns it
    string JSON = JSON.serializePretty(resultMap);    
    return JSON;
    }
    
    //Method to remove attribute property from JSON - a bit hacky but only way I found to work - lots of conversion, thou
    private static void removeAttributes(Map<String,Object> jsonObj)  {
    for(String key : jsonObj.keySet()) {
        if(key == 'attributes') {
            jsonObj.remove(key);
        } else {
            if(jsonObj.get(key) instanceof Map<String,Object>) {
                removeAttributes((Map<String,Object>)jsonObj.get(key));
            }
            if(jsonObj.get(key) instanceof List<Object>) {
                for(Object listItem : (List<Object>)jsonObj.get(key)) {
                    if(listItem instanceof Map<String,Object>)  {
                        removeAttributes((Map<String,Object>)listItem);
                    }
                }
            }
        }
    }   
}
}