/*****************************************************************
*   Author  :David Wiklund
*   Date    :26/09/2023
*   Purpose :Method to call from flow that creates list of buffer table records to upsert
*            dynamically depending on Object-api-name sent into the method
*
********************************************************************/

public without sharing class GDPR_CreateBufferTableRecords {

    @InvocableMethod(Label='Get Buffer Table Update/Create List' Description='Takes String with Object Api-name and gets all records that has not been stamped. Then returns list with buffer table records to initiate stamping.')
    public static List<outputList> getBufferTableUpdateCreateList(List<String> objectApiNames) {
        // Set list into one variable
        String objectApiName = objectApiNames[0];

        // Get correct stamping data metadata record
        Map<String, GDPR_Stamping__mdt> stampingDataMap = GDPR_Stamping__mdt.getAll();
        if(stampingDataMap.isEmpty()) return null;
        GDPR_Stamping__mdt stampingData = new GDPR_Stamping__mdt();
        for(GDPR_Stamping__mdt GS : stampingDataMap.values()) {
            if(GS.Object_Name__c == objectApiName) {
                stampingData = GS;
                break;
            }
        }
        if(stampingData.Object_Name__c != objectApiName) return null;

        // Create query that will get all records for object that hasn't been stamped but should have been stamped
        String query = 'SELECT Id FROM '+objectApiName+' WHERE GDPR_Exemption__c = FALSE';
        if(stampingData.Populate_Anonymization_Date__c) query += ' AND GDPR_Anonymization_Date__c = NULL';
        if(stampingData.Populate_Deletion_Date__c) query += ' AND GDPR_Deletion_Date__c = NULL';
        if(stampingData.Stamping_Condition__c != null && stampingData.Stamping_Condition__c.trim() != '') query += ' AND '+stampingData.Stamping_Condition__c+' ';
        // Get the records
        Map<Id, SObject> mapFromQuery = new Map<Id, SObject>(Database.query(query));

        // If no records return null
        if(mapFromQuery.isEmpty()) return null;

        // Check if there are stamping records for any records in list and if there is then remove them from the list
        for(GDPR_Buffer_Table__c BT : [SELECT Id, Record_Id_18_digits__c, Status__c, Record_Id__c FROM GDPR_Buffer_Table__c WHERE Object_Name__c =: objectApiName AND Record_Id_18_digits__c IN: mapFromQuery.keySet() AND Status__c = 'Ready']) {
            if(mapFromQuery.containsKey(BT.Record_Id_18_digits__c)) mapFromQuery.remove(BT.Record_Id_18_digits__c);
            if(mapFromQuery.containsKey(BT.Record_Id__c)) mapFromQuery.remove(BT.Record_Id__c);
        }

        // If no records return null (after checking if there are already buffer tables for these records)
        if(mapFromQuery.isEmpty()) return null;

        // Create buffer table records to return to flow
        // Add to outputList
        List<GDPR_Buffer_Table__c> tableList = new List<GDPR_Buffer_Table__c>();
        for(SObject rec : mapFromQuery.values()) {
            GDPR_Buffer_Table__c bt = new GDPR_Buffer_Table__c();
            bt.Object_Name__c = objectApiName;
            bt.Operation_Type__c = 'Stamping';
            bt.Record_Id__c = rec.Id;
            bt.Status__c = 'Ready';
            tableList.add(bt);
        }

        if(tableList.isEmpty()) return null;
        // Output variable since invocablemethods are annoying
        List<outputList> outputList = new List<GDPR_CreateBufferTableRecords.outputList>();
        outputList outPut = new outputList();
        outPut.bufferTableRecords = tableList;
        outputList.add(outPut);
        //Return records
        return outputList;
    }

    public class outputList {
        @InvocableVariable
        public List<GDPR_Buffer_Table__c> bufferTableRecords;
    }

}