public class RecordTypeUtil {
   
    @AuraEnabled
    public static Map<String, Id> getMapOfRecordTypeIdByDeveloperName(String objectApiName){
        // First we describe the sObject, getting to the object's RecordTypeInfos
        List<Schema.DescribeSobjectResult> results = Schema.describeSObjects(new List<String>{objectApiName});
        Schema.DescribeSobjectResult objectDescription = results.get(0);
        List<Schema.RecordTypeInfo> recordTypeInfos = objectDescription.getRecordTypeInfos();
        
        // Then we go through all RecordTypeInfos and place them in a map, which we return
        Map<String, Id> mapOfRecordTypeIdsByDeveloperName = new Map<String, Id>();
        for (Schema.RecordTypeInfo recTypeInfo : recordTypeInfos){
            mapOfRecordTYpeIdsByDeveloperName.put(recTypeInfo.getDeveloperName(), recTypeInfo.getRecordTypeId());
        }
        
        return mapOfRecordTYpeIdsByDeveloperName;
    }
    
    // This method is simply the inverse of the above method
	// Author: Nicky Torstensson
	// Date: 22-08-2019
    // Description: Get object's record types' developer names from the object's record type Id
    @AuraEnabled
    public static Map<Id, String> getMapOfRecordTypeDeveloperNamesById(String objectApiName){
        
        Map<Id, String> mapOfRecordTypeDeveloperNamesById = new Map<Id, String>();
        Map<String, Id> mapOfRecordTypeIdsByDeveloperName = getMapOfRecordTypeIdByDeveloperName(objectApiName);
        
        // For each item in the map, we just switch the places of keys and values.
        for (String rtDevName : mapOfRecordTypeIdsByDeveloperName.keySet()){
            mapOfRecordTypeDeveloperNamesById.put(mapOfRecordTypeIdsByDeveloperName.get(rtDevName), rtDevName);
        }
        
        return mapOfRecordTypeDeveloperNamesById;
    }
    
    // Author: Manas Kumar Behera
    // Date: 23-09-2019
    // Description: This function will fetch the RecordTypes of provided object with current users access to RecordTypes and will return a map of recordTypeId and recordTypeNames it excludes 'master' record type */  
    @AuraEnabled   
    public static Map<Id, String> getMapOfAvailableRecordTypeIdsByLabel(String objectName){ 
        Map<Id, String> recordtypemap = new Map<Id, String>();
        List<Schema.RecordTypeInfo> recordtypes = Schema.getGlobalDescribe().get(objectName).getDescribe().getRecordTypeInfos(); 
        
		for(RecordTypeInfo rt : recordtypes){            
            if(rt.getName() != 'Master' && rt.getName().trim() != '' && rt.isAvailable()){
				recordtypemap.put(rt.getRecordTypeId(), rt.getName());
            }
        }
        
		return recordtypemap;        
	}
    
    // Author: Nicky Torstensson
    // Date: 02-10-2019
    // Description: This method returns the ID of the input record type developer name and object name
    @AuraEnabled
    public static Id getRecordTypeIdByObjectAndDeveloperName(String objectApiName, String developerName){
        Map<String, Id> mapOfRecordTypeIdsByDeveloperName = getMapOfRecordTypeIdByDeveloperName(objectApiName);
        return mapOfRecordTypeIdsByDeveloperName.get(developerName);
    }
}