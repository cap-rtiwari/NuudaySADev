/*********************************************************************************************************************
* Author    :Sindhuja Gangasani
* Date      :30 August, 2018
* Purpose   :1. The function: fetchRecordTypeValues will fetch the RecordTypes of provided object and will return a map of recordTypeId and recordTypeNames
*            it excludes 'master' record type.
*           :2. The function: fetchRecordID will return the RecordID for a specific record Type for a given object.
********************************************************************************************************************/
public class LEXBase {
    public static Map<Id, String> recordtypemap {get;set;}
    public static Id recordTypeId;
    public static String recordTypeName;
@AuraEnabled 
    public static Map<Id, String> fetchRecordTypeValues(String objectName){
       try {
        List<Schema.RecordTypeInfo> recordtypes = Schema.getGlobalDescribe().get(objectName).getDescribe().getRecordTypeInfos();
        recordtypemap = new Map<Id, String>();
        for(RecordTypeInfo rt : recordtypes){
           if((rt.isMaster() && !rt.isDefaultRecordTypeMapping()) ? false : rt.isAvailable()){
            recordtypemap.put(rt.getRecordTypeId(), rt.getName());
           }   
        
    }
        return recordtypemap;
       }
           catch (Exception e) {
        // "Convert" the exception into an AuraHandledException
        throw new AuraHandledException('LEXBaseException:fetchRecordTypeValues: '
            + e.getMessage());   
    }
 } 

    // Method to fetch record ID for a given record Type name.
    @AuraEnabled 
      public static Id fetchRecordID(String objectName, String RecordType){
        try {
             recordTypeId=Schema.getGlobalDescribe().get(objectName).getDescribe().getRecordTypeInfosByDeveloperName().get(RecordType).getRecordTypeId();
            return recordTypeId;   
        }
          catch (Exception e) {
        // "Convert" the exception into an AuraHandledException
        throw new AuraHandledException('LEXBaseException:fetchRecordID: '
            + e.getMessage());   
    }
    }
   
}