/*
*   Author      :Accenture-Srinath Vallab
*   Date        :1/Feb/2018
*   Purpose     :This class has helper methods which are used in GDPR_Stamping and GDPR_UnStamping classes. 
*/
public class GDPR_Util {
    //Method to process the buffer table records 
    public static void processBufferTableRecords(String objectType,String operationType,Integer SOQLlimitValue ){
        //Fetching 200 records at a time from GDPR buffer table
        list<GDPR_Buffer_Table__c> bufferList  = [SELECT Id, Record_Id_18_digits__c,Object_Name__c,Status__c
                      FROM GDPR_Buffer_Table__c
                      WHERE (Status__c = 'Ready' OR Status__c = 'Retry') AND Object_Name__c =:objectType AND Operation_Type__c =:operationType
                      ORDER BY LastModifiedDate ASC
                      LIMIT :SOQLlimitValue];
        if(bufferList!=null && !bufferList.isEmpty()){
            set<Id> recordIdsToProcess = new set<Id>();
            for(GDPR_Buffer_Table__c buffRecord:bufferList){
                buffRecord.Status__c = 'Processing';
                recordIdsToProcess.add(buffRecord.Record_Id_18_digits__c);
            }
            system.debug('recordIdsToProcess:::'+recordIdsToProcess);
            Database.update(bufferList,false);
            if(objectType.equalsIgnoreCase('Event') || objectType.equalsIgnoreCase('Task')){
                //Handling logic for Task or event object types
                GDPR_Stamping_Activities.populateStampingDates_Activities(new list<Id>(recordIdsToProcess));
            }else{
                //Handling logic for normal object types
                if(operationType.equalsIgnoreCase('Stamping')){
                    //Handling stamping of normal object records
                    GDPR_Stamping.populateStampingDates(new list<Id>(recordIdsToProcess));
                }else{
                    //Handling unstamping of normal object records
                    GDPR_UnStamping.removeStampingDates(new list<Id>(recordIdsToProcess));
                }
            }
        }
    }

    //Method to verify if there is any processing record in the buffer table.
    public static boolean hasProcessingRecord(){
        list<GDPR_Buffer_Table__c> bufferList = [SELECT Id
                                                 FROM GDPR_Buffer_Table__c
                                                 WHERE Status__c = 'Processing' limit 1];
        if(bufferList==null || bufferList.isEmpty()){return false;}
        else{return true;}
    }
    //Below method updates the corresponding GDPR buffer table records
    public static void updateBufferTableData(list<Id> allsObjIdslist,Database.SaveResult[] srList,list<sObject> sObjectsUpdated,Boolean exceptionOccurred){
        //find which records are not updated and update its status to closed
        set<string> allsObjIdsSet = new set<String>();
        GDPR_Batch_Config__mdt gdprBatchConfig;
        for(Id sObjId:allsObjIdslist){
            allsObjIdsSet.add((String)sObjId);
        }
        system.debug('allsObjIdsSet:::'+allsObjIdsSet);
        set<String> successRecIds = new set<String>();
        set<String> errorRecIds = new set<String>();
        map<String,String> recordIdVsErrorCode = new map<String,String>();
        list<GDPR_Buffer_Table__c> bufferRecordsToUpdate = new list<GDPR_Buffer_Table__c>();

        if (exceptionOccurred) {
            errorRecIds.addAll(allsObjIdsSet);
        } else {
            if(srList!=null && !srList.isEmpty()){
                for(Integer i=0;i<srList.size();i++) {
                    Database.SaveResult dr = srList[i];
                    if (dr.isSuccess()){
                        successRecIds.add(dr.getId());
                    }else{
                        //system.debug('sObjectsUpdated[i].Id::::'+sObjectsUpdated[i].get('Id'));
                        errorRecIds.add((String)sObjectsUpdated[i].get('Id'));
                        list<Database.Error> errors = dr.getErrors();
                        if(errors!=null && !errors.isEmpty()){
                            recordIdVsErrorCode.put((String)sObjectsUpdated[i].get('Id'),String.valueOf(errors[0].getStatusCode()).trim());
                        }
                    }
                }
            }
            //allsObjIdsSet.removeAll(successRecIds);
            allsObjIdsSet.removeAll(errorRecIds);
            if (!allsObjIdsSet.isEmpty()) {
                system.debug('allsObjIdsSet:::' + allsObjIdsSet);
                list<GDPR_Buffer_Table__c> bufferList = [
                        SELECT Id, Record_Id_18_digits__c, Status__c
                        FROM GDPR_Buffer_Table__c
                        WHERE Status__c = 'Processing' AND Record_Id_18_digits__c IN :allsObjIdsSet
                ];
                for (GDPR_Buffer_Table__c buffRecord : bufferList) {
                    buffRecord.Status__c = 'Closed';
                    bufferRecordsToUpdate.add(buffRecord);
                }
                //Database.update(bufferList,false);
            }
        }

        if(!errorRecIds.isEmpty()){
            system.debug('errorRecIds:::'+errorRecIds);
            gdprBatchConfig = [SELECT Maximum_Calculation_Attempts__c,Status_Codes_for_Retry_Attempts__c
            FROM GDPR_Batch_Config__mdt
            LIMIT 1];
            system.debug('gdprBatchConfig:::'+gdprBatchConfig);

            list<GDPR_Buffer_Table__c> bufferList = [SELECT Id, Record_Id_18_digits__c,Status__c,Calculation_Attempts__c
                                                     FROM GDPR_Buffer_Table__c
                                                     WHERE Status__c = 'Processing' AND Record_Id_18_digits__c IN :errorRecIds];
            for(GDPR_Buffer_Table__c buffRecord :bufferList){

                buffRecord.Calculation_Attempts__c=buffRecord.Calculation_Attempts__c!=null?buffRecord.Calculation_Attempts__c:0;
                system.debug('buffRecord:::'+buffRecord);
                if(buffRecord.Calculation_Attempts__c <gdprBatchConfig.Maximum_Calculation_Attempts__c &&
                   recordIdVsErrorCode.containsKey(buffRecord.Record_Id_18_digits__c) &&
                   gdprBatchConfig.Status_Codes_for_Retry_Attempts__c.containsIgnoreCase(recordIdVsErrorCode.get(buffRecord.Record_Id_18_digits__c))){
                       buffRecord.Status__c = 'Retry';
                       buffRecord.Calculation_Attempts__c+=1;
                }else{
                    buffRecord.Status__c = 'Failed';
                }

                bufferRecordsToUpdate.add(buffRecord);
            }
            //Database.update(bufferList,false);
        }
        if(!bufferRecordsToUpdate.isEmpty()){
            Database.update(bufferRecordsToUpdate,false);
        }
    }

    // This method retries all records when retry exception is caught
    public static Boolean retryAllRecordsIfPossible(list<String> buffTableRecIdsToBeRetried, String exceptionMsg) {
        Boolean isRetried = false;
        GDPR_Batch_Config__mdt gdprBatchConfig = [SELECT Maximum_Calculation_Attempts__c,Status_Codes_for_Retry_Attempts__c
        FROM GDPR_Batch_Config__mdt
        LIMIT 1];

        if(gdprBatchConfig.Status_Codes_for_Retry_Attempts__c.containsIgnoreCase(exceptionMsg)) {
            system.debug('gdprBatchConfig:::' + gdprBatchConfig);
            list<GDPR_Buffer_Table__c> bufferList = [
                    SELECT Status__c, Calculation_Attempts__c
                    FROM GDPR_Buffer_Table__c
                    WHERE Status__c = 'Processing' AND Record_Id_18_digits__c IN :buffTableRecIdsToBeRetried
            ];
            for (GDPR_Buffer_Table__c bufferTable : bufferList) {
                if (bufferTable.Calculation_Attempts__c < gdprBatchConfig.Maximum_Calculation_Attempts__c) {
                    bufferTable.Status__c = 'Retry';
                    bufferTable.Calculation_Attempts__c += 1;
                    isRetried = true;
                }
            }
            Database.update(bufferList, true);
        }
        return isRetried;
    }

    //This method helps in handling the exceptions while updating the records.
    public static void processResults(Database.SaveResult[] srList,list<sObject> sObjectsUpdated){
        // Processing errors in deletion
        system.debug('In processResults...');
        list<ProcessTransaction__c> errorlogsToInsert = new list<ProcessTransaction__c>();
        for(Integer i = 0;i<srList.size();i++) {
            Database.SaveResult dr = srList[i];
            if (!dr.isSuccess()){
                 system.debug('sObjectsUpdated[i] id:::'+sObjectsUpdated[i].get('Id'));
                system.debug('dr:::'+dr);
                // Operation failed, so get all errors                
                for(Database.Error err : dr.getErrors()) {
                    system.debug('err:::'+err);
                    System.debug('The following error has occurred.');
                    System.debug(err.getStatusCode() + ': ' + err.getMessage());
                    System.debug('Account fields that affected this error: ' + err.getFields());

                    // Add the error transaction as a ProcessTransaction record
					ProcessTransaction__c  pt = UtilityController.createProcessTransactionRecord('Salesforce GDPR',err.getMessage(),String.valueOf(err.getStatusCode()),(String)sObjectsUpdated[i].get('Id'));

                    errorlogsToInsert.add(pt);
                }
            }
        }
        //Inserting error records in the process transaction object.
        if(!errorlogsToInsert.isEmpty()){
            insert errorlogsToInsert;
        }
        system.debug('errorlogsToInsert:::'+errorlogsToInsert);
    }

    /*
    *   Method      :populateActualDeletionDate
    *   Purpose     :This method will populate the actual Deletion dates on the sobject records 
    *                based on the child objects to consider(mentioned in the GDPR Stamping metadata) 
    */
    public static list<sObject> populateActualDeletionDate(GDPR_Stamping__mdt gdprStampingRec,list<sObject> newlist){
        //childObjToConsider list holds the child object api names. This list is useful in finding the actual deletion date of the given record.
        list<String> childObjToConsider = new list<String>();
        //childObj_Vs_ParentIdMap map holds the child object api name Vs lookup field API name on the given sObject.
        map<String,String> childObj_Vs_ParentIdMap = new map<String,String>();

        //Populating Deletion date based on Child object records
        system.debug('----');
        if(gdprStampingRec.Child_Objects_To_Consider_Deletion__c != ''){
            system.debug('----gdprStampingRec.Child_Objects_To_Consider_Deletion__c::'+gdprStampingRec.Child_Objects_To_Consider_Deletion__c);
            if(gdprStampingRec.Child_Objects_To_Consider_Deletion__c.contains(',')){
                childObjToConsider = gdprStampingRec.Child_Objects_To_Consider_Deletion__c.split(',');
            }else{
                childObjToConsider.add(gdprStampingRec.Child_Objects_To_Consider_Deletion__c);
            }
            for(String tempStr:childObjToConsider){
                list<String> tempList= tempStr.split(':');
                childObj_Vs_ParentIdMap.put(tempList[0].trim().toLowerCase(),tempList[1].trim().toLowerCase());
            }
            system.debug('childObj_Vs_ParentIdMap:::'+childObj_Vs_ParentIdMap);
            //parentIdset stores the Id of the all the given sObject records. 
            //This set is used to query all the child records having parentId in parentIdset. 
            set<String> parentIdset=new set<String>();
            for(sObject sObj:newlist){
                parentIdset.add((String)sObj.get('Id'));
            }
            //fetching child records to consider
            map<String, list<sObject>> childObjRecords_Map=new map<String, list<sObject>>();
            for(String childObj:childObj_Vs_ParentIdMap.keySet()){
                String qstr = 'SELECT Id, '+childObj_Vs_ParentIdMap.get(childObj)+ ',GDPR_Deletion_Date__c FROM '+childObj+' WHERE ';
                qstr+= childObj_Vs_ParentIdMap.get(childObj)+' IN :parentIdSet';
                system.debug('qstr:::'+qstr);
                list<sObject> childRecords = Database.query(qstr);
                childObjRecords_Map.put(childObj,childRecords);
            }
            system.debug('childObjRecords_Map:::'+childObjRecords_Map);
            //Populating the actual deletion date on the sObject list.
            for(sObject sObj:newlist){
                Date tempDate = (Date)sObj.get('GDPR_Deletion_Date__c');
                system.debug('tempDate::'+tempDate);
                for(String childObj:childObj_Vs_ParentIdMap.keySet()){
                    system.debug('childObj:::'+childObj);
                    for(sObject child:childObjRecords_Map.get(childObj)){
                        system.debug('child.get(childObj_Vs_ParentIdMap.get(childObj)):::'+child.get(childObj_Vs_ParentIdMap.get(childObj)));
                        if(child.get(childObj_Vs_ParentIdMap.get(childObj)) == sObj.get('Id') ){
                            if(child.get('GDPR_Deletion_Date__c') == null){
                                tempDate = null;
                                break;
                            }else if((Date)child.get('GDPR_Deletion_Date__c')>tempDate){
                                tempDate = (Date)child.get('GDPR_Deletion_Date__c');
                            }
                        }
                        system.debug('tempDate::of child obj :::'+tempDate);
                    }
                    system.debug('tempDate: of given record::'+tempDate);
                    if(tempDate == null){break;}

                }
                sObj.put('GDPR_Deletion_Date__c',tempDate);
            }
        }
        //Returning the updated sObject list. Note that this list is not updated in this method. It is updated in the GDPR_Stamping class only.
        return newlist;
    }
    /*
    *   Method      :populateActualAnonymizationDate
    *   Purpose     :This method will populate the actual Anonymization dates on the sobject records 
    *                based on the child objects to consider(mentioned in the GDPR Stamping metadata) 
    */
    /**********To be used in the future**********/
    /*public static list<sObject> populateActualAnonymizationDate(GDPR_Stamping__mdt gdprStampingRec,list<sObject> newlist){
        //childObjToConsider list holds the child object api names. This list is useful in finding the actual deletion date of the given record.
        list<String> childObjToConsider = new list<String>();
        //childObj_Vs_ParentIdMap map holds the child object api name Vs lookup field API name on the given sObject.
        map<String,String> childObj_Vs_ParentIdMap = new map<String,String>();
        
        //Populating Anonymization date based on Child object records
        system.debug('----');
        if(gdprStampingRec.Child_Objects_To_Consider_Anonymize__c != ''){
            system.debug('----gdprStampingRec.Child_Objects_To_Consider_Anonymize__c::'+gdprStampingRec.Child_Objects_To_Consider_Anonymize__c);
            if(gdprStampingRec.Child_Objects_To_Consider_Anonymize__c.contains(',')){
                childObjToConsider = gdprStampingRec.Child_Objects_To_Consider_Anonymize__c.split(',');
            }else{
                childObjToConsider.add(gdprStampingRec.Child_Objects_To_Consider_Anonymize__c);
            }
            for(String tempStr:childObjToConsider){
                list<String> tempList= tempStr.split(':');
                childObj_Vs_ParentIdMap.put(tempList[0].trim().toLowerCase(),tempList[1].trim().toLowerCase());
            }
            system.debug('childObj_Vs_ParentIdMap:::'+childObj_Vs_ParentIdMap);
            
            set<String> parentIdset=new set<String>();
            for(sObject sObj:newlist){
                parentIdset.add((String)sObj.get('Id'));
            }
            //fetching child records to consider
            map<String, list<sObject>> childObjRecords_Map=new map<String, list<sObject>>();
            for(String childObj:childObj_Vs_ParentIdMap.keySet()){
                String qstr = 'SELECT Id, '+childObj_Vs_ParentIdMap.get(childObj)+ ',GDPR_Anonymization_Date__c FROM '+childObj+' WHERE ';
                qstr+= childObj_Vs_ParentIdMap.get(childObj)+' IN :parentIdSet';
                system.debug('qstr:::'+qstr);
                list<sObject> childRecords = Database.query(qstr);
                childObjRecords_Map.put(childObj,childRecords);
            }
            system.debug('childObjRecords_Map:::'+childObjRecords_Map);
            //Populating the Anonymization Date on the given sObject list.
            for(sObject sObj:newlist){
                Date tempDate = (Date)sObj.get('GDPR_Anonymization_Date__c');
                system.debug('tempDate::'+tempDate);
                for(String childObj:childObj_Vs_ParentIdMap.keySet()){
                    system.debug('childObj:::'+childObj);
                    for(sObject child:childObjRecords_Map.get(childObj)){
                        system.debug('child.get(childObj_Vs_ParentIdMap.get(childObj)):::'+child.get(childObj_Vs_ParentIdMap.get(childObj)));
                        if(child.get(childObj_Vs_ParentIdMap.get(childObj)) == sObj.get('Id')){
                            if(child.get('GDPR_Anonymization_Date__c') == null){
                                tempDate = null;
                                break;
                            }else if((Date)child.get('GDPR_Anonymization_Date__c')>tempDate){
                                tempDate = (Date)child.get('GDPR_Anonymization_Date__c');
                            }
                        }
                        system.debug('tempDate::of child obj :::'+tempDate);
                    }
                    system.debug('tempDate: of given record::'+tempDate);
                    if(tempDate == null){break;}                    
                }
                sObj.put('GDPR_Anonymization_Date__c',tempDate);
            }
        }
        //Returning the updated sObject list. Note that this list is not updated in this method. It is updated in the GDPR_Stamping class only.
        return newlist;
    }*/

    /*
    *   Method      :stampDeletionDate_OnChildRecords
    *   Purpose     :This method will populate the Deletion date of the sobject records 
    *                on the following child objects (mentioned in the GDPR Stamping metadata) 
    */
    public static void stampDeletionDate_OnChildRecords(GDPR_Stamping__mdt gdprStampingRec,list<sObject> newlist){
        //childObjToStamp list holds the child object api names.
        list<String> childObjToStamp = new list<String>();
        if(gdprStampingRec.Related_Child_records_to_stamp_Deletion__c.contains(',')){
            childObjToStamp = gdprStampingRec.Related_Child_records_to_stamp_Deletion__c.split(',');
        }else{
            childObjToStamp.add(gdprStampingRec.Related_Child_records_to_stamp_Deletion__c);
        }
        system.debug('childObjToStamp::'+childObjToStamp);
        //childObj_Vs_ParentIdMap_ToStamp map holds the child object api name Vs lookup field API name on the given sObject.
        map<String,String> childObj_Vs_ParentIdMap_ToStamp = new map<String,String>();
        for(String tempStr:childObjToStamp){
            list<String> tempList= tempStr.split(':');
            childObj_Vs_ParentIdMap_ToStamp.put(tempList[0].trim().toLowerCase(),tempList[1].trim().toLowerCase());
        }
        system.debug('childObj_Vs_ParentIdMap_ToStamp:::'+childObj_Vs_ParentIdMap_ToStamp);
        set<String> parentIdset=new set<String>();
        for(sObject sObj:newlist){
            parentIdset.add((String)sObj.get('Id'));
        }
        //childObjRecordsToStampDel_Map is a map of child object API name Vs list of child records.
        map<String, list<sObject>> childObjRecordsToStampDel_Map=new map<String, list<sObject>>();
        for(String childObj:childObj_Vs_ParentIdMap_ToStamp.keySet()){
            String qstr = 'SELECT Id, GDPR_Last_Touch_Date__c,'+childObj_Vs_ParentIdMap_ToStamp.get(childObj)+ ',GDPR_Deletion_Date__c ';
            if(childObj.equalsIgnoreCase('Event') || childObj.equalsIgnoreCase('Task')){
                if(!qstr.containsIgnoreCase('whatId')){qstr+=',whatId';}
                if(!qstr.containsIgnoreCase('whoId')){qstr+=',whoId';}
            }
            qstr+= ' FROM '+childObj;
            qstr+= ' WHERE '+childObj_Vs_ParentIdMap_ToStamp.get(childObj)+' IN :parentIdSet';
            if(childObj.equalsIgnoreCase('Event')){
               qstr+=' AND IsChild =false';
            }
            qstr+= ' ORDER BY '+childObj_Vs_ParentIdMap_ToStamp.get(childObj);
            system.debug('qstr:::'+qstr);
            list<sObject> childRecords = Database.query(qstr);
            //system.debug('childRecords:::;'+childRecords);
            childObjRecordsToStampDel_Map.put(childObj,childRecords);
        }
        system.debug('childObjRecordsToStampDel_Map::'+childObjRecordsToStampDel_Map);
        //childRecordsToUpdate holds the child records to be updated of the given sObject list.
        list<sObject> childRecordsToUpdate = new list<sObject>();
        //Populating the GDPR Deletion Date on child object records(configured in the GDPR Stamping custom metadata)
        for(sObject sObj:newlist){
            Date tempDate = (Date)sObj.get('GDPR_Deletion_Date__c');
            system.debug('tempDate::'+tempDate);
            for(String childObj:childObj_Vs_ParentIdMap_ToStamp.keySet()){
                system.debug('childObj:::'+childObj);
                if(childObj.equalsIgnoreCase('Event') || childObj.equalsIgnoreCase('Task')){
                    for(sObject child:childObjRecordsToStampDel_Map.get(childObj)){
                        if(child.get(childObj_Vs_ParentIdMap_ToStamp.get(childObj)) == sObj.get('Id')){
                            if(childObj_Vs_ParentIdMap_ToStamp.get(childObj).equalsIgnoreCase('whoId')){
                                if(child.get('whatId')==null){
                                    system.debug('++++');
                                    child.put('GDPR_Deletion_Date__c',tempDate);
                                }
                            }else if(childObj_Vs_ParentIdMap_ToStamp.get(childObj).equalsIgnoreCase('whatId')){
                                system.debug('++++');
                                child.put('GDPR_Deletion_Date__c',tempDate);
                            }
                            childRecordsToUpdate.add(child);
                        }
                    }
                }else{
                    for(sObject child:childObjRecordsToStampDel_Map.get(childObj)){
                        if(child.get(childObj_Vs_ParentIdMap_ToStamp.get(childObj)) == sObj.get('Id')){
                            system.debug('&&&&');
                            child.put('GDPR_Deletion_Date__c',tempDate);
                            childRecordsToUpdate.add(child);
                        }
                    }
                }
            }
        }
        //Populating the last touch date field on each record of childRecordsToUpdate with today and updating the records.
        //Note: We are actually udpating the child records.

        if(!childRecordsToUpdate.isEmpty()){
            system.debug('childRecordsToUpdate:::'+childRecordsToUpdate);
            //Ordering the records to be udpated to avoid chunking issue.
            childRecordsToUpdate=orderSObjectList(childRecordsToUpdate);
            system.debug('childRecordsToUpdate:::after'+childRecordsToUpdate);

            childRecordsToUpdate = GDPR_Util.populateLastTouchedDate(childRecordsToUpdate);
            //update childRecordsToUpdate;
            Database.SaveResult[] srList = Database.update(childRecordsToUpdate, false);
            GDPR_Util.processResults(srList,childRecordsToUpdate);
        }
    }
    /*
    *   Method      :stampAnonyDate_OnChildRecords
    *   Purpose     :This method will populate the Anonymization date of the sobject records 
    *                on the following child objects (mentioned in the GDPR Stamping metadata) 
    */
    /*********To be used in Future*********/
    /*public static void stampAnonyDate_OnChildRecords(GDPR_Stamping__mdt gdprStampingRec,list<sObject> newlist){
        //childObjToStamp list holds the child object api names for which the Anontymization 
        list<String> childObjToStamp = new list<String>();
        if(gdprStampingRec.Related_Child_records_to_stamp_Anonymize__c.contains(',')){
            childObjToStamp = gdprStampingRec.Related_Child_records_to_stamp_Anonymize__c.split(',');
        }else{
            childObjToStamp.add(gdprStampingRec.Related_Child_records_to_stamp_Anonymize__c);
        }
        system.debug('childObjToStamp::'+childObjToStamp);
        //childObj_Vs_ParentIdMap_ToStamp map holds the child object api name Vs lookup field API name on the given sObject.
        map<String,String> childObj_Vs_ParentIdMap_ToStamp = new map<String,String>();
        for(String tempStr:childObjToStamp){
            list<String> tempList= tempStr.split(':');
            childObj_Vs_ParentIdMap_ToStamp.put(tempList[0].trim().toLowerCase(),tempList[1].trim().toLowerCase());
        }
        system.debug('childObj_Vs_ParentIdMap_ToStamp:::'+childObj_Vs_ParentIdMap_ToStamp);
        set<String> parentIdset=new set<String>();
        for(sObject sObj:newlist){
            parentIdset.add((String)sObj.get('Id'));
        }
        //childObjRecordsToStamp_Map is a map of child object API name Vs list of child records.
        map<String, list<sObject>> childObjRecordsToStamp_Map=new map<String, list<sObject>>();
        for(String childObj:childObj_Vs_ParentIdMap_ToStamp.keySet()){
            String qstr = 'SELECT Id,GDPR_Last_Touch_Date__c, '+childObj_Vs_ParentIdMap_ToStamp.get(childObj)+ ',GDPR_Anonymization_Date__c FROM '+childObj;
            qstr+= ' WHERE '+childObj_Vs_ParentIdMap_ToStamp.get(childObj)+' IN :parentIdSet';
            system.debug('qstr:::'+qstr);
            list<sObject> childRecords = Database.query(qstr);
            childObjRecordsToStamp_Map.put(childObj,childRecords);
        }
        system.debug('childObjRecordsToStamp_Map::'+childObjRecordsToStamp_Map);
        //childRecordsToUpdate holds the child records to be updated of the given sObject list.
        list<sObject> childRecordsToUpdate = new list<sObject>();
        //Populating the GDPR Anonymization Date on child object records(configured in the GDPR Stamping custom metadata)
        for(sObject sObj:newlist){
            Date tempDate = (Date)sObj.get('GDPR_Anonymization_Date__c');
            system.debug('tempDate::'+tempDate);
            for(String childObj:childObj_Vs_ParentIdMap_ToStamp.keySet()){
                system.debug('childObj:::'+childObj);
                if(childObj.equalsIgnoreCase('Event') || childObj.equalsIgnoreCase('Task')){
                    for(sObject child:childObjRecordsToStamp_Map.get(childObj)){
                        if(child.get(childObj_Vs_ParentIdMap_ToStamp.get(childObj)) == sObj.get('Id')){
                            if(childObj_Vs_ParentIdMap_ToStamp.get(childObj).equalsIgnoreCase('whoId')){
                                if(child.get('whatId')==null){
                                    system.debug('++++');
                                    child.put('GDPR_Anonymization_Date__c',tempDate);
                                } 
                            }else if(childObj_Vs_ParentIdMap_ToStamp.get(childObj).equalsIgnoreCase('whatId')){
                                system.debug('++++');
                                child.put('GDPR_Anonymization_Date__c',tempDate);
                            }
                            childRecordsToUpdate.add(child);
                        }
                    }
                }else{
                    for(sObject child:childObjRecordsToStamp_Map.get(childObj)){
                        if(child.get(childObj_Vs_ParentIdMap_ToStamp.get(childObj)) == sObj.get('Id')){
                            child.put('GDPR_Anonymization_Date__c',tempDate);
                            childRecordsToUpdate.add(child);
                        }
                    }
                }
            }
        }
        //Populating the last touch date field on each record of childRecordsToUpdate with today and updating the records.
        //Note: We are actually udpating the child records.
        if(!childRecordsToUpdate.isEmpty()){
            childRecordsToUpdate = GDPR_Util.populateLastTouchedDate(childRecordsToUpdate);
            //update childRecordsToUpdate;
            //Ordering the records to be udpated to avoid chunking issue.
            childRecordsToUpdate=orderSObjectList(childRecordsToUpdate);
            Database.SaveResult[] srList = Database.update(childRecordsToUpdate, false);
            GDPR_Util.processResults(srList);
        }
    }*/

    /*
    *   Method      :findsObjectType
    *   Purpose     :This method will return the sObject type of the given sObject Id.
    */
    public static String findsObjectType(String sObjId){
        system.debug('sObjId::::'+sObjId);
        Map<String,String> keys = new Map<String,String>();
        Map<String,Schema.SobjectType> describe = Schema.getGlobalDescribe();
        for(String s:describe.keyset()){
            keys.put(describe.get(s).getDescribe().getKeyPrefix(),s);
        }
        String sObjectType= keys.get(String.valueOf(sObjId).substring(0,3));
        system.debug('---------'+sObjectType);
        return sObjectType;
    }

    /*
    *   Method      :populateDefaultDates
    *   Purpose     :This method will populate the default Deletion date on the given sObject list.
    *               :Dates are populated based on the configuration available in the corresponding GDPR Stamping record(custom metadata)
    */
    public static list<sObject> populateDefaultDates(GDPR_Stamping__mdt gdprStampingRec,list<sObject> newlist){
        //Below is default Deletion stamping date according to given object type.
        //This is fetched based on the Base_Stamping_Date_Field_Deletion__c field of the GDPR Stamping record(custom metadata)
        if(gdprStampingRec.Populate_Deletion_Date__c){
            if(gdprStampingRec.Base_Stamping_Date_Field_Deletion__c!=null && gdprStampingRec.Base_Stamping_Date_Field_Deletion__c !=''){
                for(sObject sObj:newlist){
                    //Fetching the Date field API name using the mentioned method call
                    String baseDate = getDateFieldAPI(gdprStampingRec,sObj,'del');
                    system.debug('sObj.get(baseDate):::'+sObj.get(baseDate));
                    Date tempDelStampingDate;
                    if(sObj.get(baseDate) instanceof DateTime){
                        DateTime dT = (DateTime)sObj.get(baseDate);
                        tempDelStampingDate= Date.newinstance(dT.year(), dT.month(), dT.day());
                    }
                    else{
                        tempDelStampingDate = (Date)sObj.get(baseDate);
                    }
                    tempDelStampingDate = tempDelStampingDate.addDays((Integer)gdprStampingRec.Retention_period_for_object__c);
                    sObj.put('GDPR_Deletion_Date__c',tempDelStampingDate);

                }
            }else{
                //Today is considered as base if Base_Stamping_Date_Field_Deletion__c field is not available for the given GDPR Stamping record(custom metadata)
                Date tempDelStampingDate = System.today().addDays((Integer)gdprStampingRec.Retention_period_for_object__c);
                for(sObject sObj:newlist){
                    sObj.put('GDPR_Deletion_Date__c',tempDelStampingDate);
                }
            }
        }

        //Below is default Anonymization stamping date according to given object type
        if(gdprStampingRec.Populate_Anonymization_Date__c){
            if(gdprStampingRec.Base_Stamping_Date_Field_Anonymize__c!=null && gdprStampingRec.Base_Stamping_Date_Field_Anonymize__c !=''){
                for(sObject sObj:newlist){
                    //Fetching the Date field API name using the mentioned method call
                    String baseDate = getDateFieldAPI(gdprStampingRec,sObj,'anonymize');
                    system.debug('sObj.get(baseDate):::'+sObj.get(baseDate));
                    Date tempAnonStampingDate;
                    if(sObj.get(baseDate) instanceof DateTime){
                        DateTime dT = (DateTime)sObj.get(baseDate);
                        tempAnonStampingDate= Date.newinstance(dT.year(), dT.month(), dT.day());
                    }
                    else{
                        tempAnonStampingDate = (Date)sObj.get(baseDate);
                    }
                    tempAnonStampingDate = tempAnonStampingDate.addDays((Integer)gdprStampingRec.Retention_Before_Anonymization__c);
                    sObj.put('GDPR_Anonymization_Date__c',tempAnonStampingDate);
                }
            }else{
                //Today is considered as base if Base_Stamping_Date_Field_Anonymize__c field is not available for the given GDPR Stamping record(custom metadata)
                Date tempAnonStampingDate = System.today().addDays((Integer)gdprStampingRec.Retention_Before_Anonymization__c);
                for(sObject sObj:newlist){
                    sObj.put('GDPR_Anonymization_Date__c',tempAnonStampingDate);
                }
            }
        }
        return newlist;
    }

    /*
    *   Method      :getDateFieldAPI
    *   Purpose     :This method will return the API name of the Date field to be considered.
    *               :This date field API name is fetched based on the configuration available in the corresponding GDPR Stamping record(custom metadata)
    */
    public static String getDateFieldAPI(GDPR_Stamping__mdt gdprStampingRec,sObject sObj,String delOrAnonymize){
        if(delOrAnonymize.equalsIgnoreCase('del')){
            if(gdprStampingRec.Base_Stamping_Date_Field_Deletion__c.contains(',')){
                list<String> baseDates = gdprStampingRec.Base_Stamping_Date_Field_Deletion__c.split(',');
                for(String baseDate:baseDates){
                    if(sObj.get(baseDate)!=null){
                        system.debug('baseDate:::'+baseDate);
                        return baseDate;
                    }
                }
            }else if(sObj.get(gdprStampingRec.Base_Stamping_Date_Field_Deletion__c)!=null){
                return gdprStampingRec.Base_Stamping_Date_Field_Deletion__c;
            }
        }else if(delOrAnonymize.equalsIgnoreCase('anonymize')){
            if(gdprStampingRec.Base_Stamping_Date_Field_Anonymize__c.contains(',')){
                list<String> baseDates = gdprStampingRec.Base_Stamping_Date_Field_Anonymize__c.split(',');
                for(String baseDate:baseDates){
                    if(sObj.get(baseDate)!=null){
                        system.debug('baseDate:::'+baseDate);
                        return baseDate;
                    }
                }
            }else if(sObj.get(gdprStampingRec.Base_Stamping_Date_Field_Anonymize__c)!=null){
                return gdprStampingRec.Base_Stamping_Date_Field_Anonymize__c;
            }
        }

        system.debug('Didnt find base date. So, base date considered in lastModifieddate....');
        return 'lastModifiedDate';
    }

    /*
    *   Method      :removeDeletionDate
    *   Purpose     :This method will remove the Deletion date on all records available in the given sObject list.
    */
    public static list<sObject> removeDeletionDate(list<sObject> newlist){
        for(sObject sObj:newlist){
            sObj.put('GDPR_Deletion_Date__c',null);
        }
        return newlist;
    }
    /*
    *   Method      :removeAnonymizationDate
    *   Purpose     :This method will remove the Anonymization date on all records available in the given sObject list.
    */
    public static list<sObject> removeAnonymizationDate(list<sObject> newlist){
        for(sObject sObj:newlist){
            sObj.put('GDPR_Anonymization_Date__c',null);
        }
        return newlist;
    }

    /*
    *   Method      :removeDeletionDate_OnChildRecords
    *   Purpose     :This method will remove the Deletion date on all child records available in each sObject record of given sObject list.
    */
    public static void removeDeletionDate_OnChildRecords(GDPR_Stamping__mdt gdprStampingRec,list<sObject> newlist){
        //childObjToUnStamp list holds the child object api names.
        list<String> childObjToUnStamp = new list<String>();
        if(gdprStampingRec.Related_Child_records_to_stamp_Deletion__c.contains(',')){
            childObjToUnStamp = gdprStampingRec.Related_Child_records_to_stamp_Deletion__c.split(',');
        }else{
            childObjToUnStamp.add(gdprStampingRec.Related_Child_records_to_stamp_Deletion__c);
        }
        system.debug('childObjToUnStamp::'+childObjToUnStamp);
        //childObj_Vs_ParentIdMap_ToStamp map holds the child object api name Vs lookup field API name on the given sObject.
        map<String,String> childObj_Vs_ParentIdMap_ToStamp = new map<String,String>();
        for(String tempStr:childObjToUnStamp){
            list<String> tempList= tempStr.split(':');
            childObj_Vs_ParentIdMap_ToStamp.put(tempList[0].trim().toLowerCase(),tempList[1].trim().toLowerCase());
        }
        system.debug('childObj_Vs_ParentIdMap_ToStamp:::'+childObj_Vs_ParentIdMap_ToStamp);
        set<String> parentIdset=new set<String>();
        for(sObject sObj:newlist){
            parentIdset.add((String)sObj.get('Id'));
        }
        //childObjRecordsToStampDel_Map is a map of child object API name Vs list of child records.
        map<String, list<sObject>> childObjRecordsToStampDel_Map=new map<String, list<sObject>>();
        for(String childObj:childObj_Vs_ParentIdMap_ToStamp.keySet()){

            String qstr = 'SELECT Id, GDPR_Last_Touch_Date__c,'+childObj_Vs_ParentIdMap_ToStamp.get(childObj)+ ',GDPR_Deletion_Date__c ';
            if(childObj.equalsIgnoreCase('Event') || childObj.equalsIgnoreCase('Task')){
                if(!qstr.containsIgnoreCase('whatId')){qstr+=',whatId';}
                if(!qstr.containsIgnoreCase('whoId')){qstr+=',whoId';}
            }
            qstr+= ' FROM '+childObj;
            qstr+= ' WHERE '+childObj_Vs_ParentIdMap_ToStamp.get(childObj)+' IN :parentIdSet';
            system.debug('qstr:::'+qstr);
            list<sObject> childRecords = Database.query(qstr);
            childObjRecordsToStampDel_Map.put(childObj,childRecords);
        }
        system.debug('childObjRecordsToStampDel_Map::'+childObjRecordsToStampDel_Map);
        //childRecordsToUpdate holds the child records to be updated of the given sObject list.
        list<sObject> childRecordsToUpdate = new list<sObject>();
        //Removing GDPR Deletion Date from child object records(configured in the GDPR Stamping custom metadata)
        for(sObject sObj:newlist){
            for(String childObj:childObj_Vs_ParentIdMap_ToStamp.keySet()){
                system.debug('childObj:::'+childObj);
                if(childObj.equalsIgnoreCase('Event') || childObj.equalsIgnoreCase('Task')){
                    for(sObject child:childObjRecordsToStampDel_Map.get(childObj)){
                        if(child.get(childObj_Vs_ParentIdMap_ToStamp.get(childObj)) == sObj.get('Id')){
                            if(childObj_Vs_ParentIdMap_ToStamp.get(childObj).equalsIgnoreCase('whoId')){
                                if(child.get('whatId')==null){
                                    system.debug('++++');
                                    child.put('GDPR_Deletion_Date__c',null);
                                }
                            }else if(childObj_Vs_ParentIdMap_ToStamp.get(childObj).equalsIgnoreCase('whatId')){
                                system.debug('++++');
                                child.put('GDPR_Deletion_Date__c',null);
                            }
                            childRecordsToUpdate.add(child);
                        }
                    }
                }else{
                    for(sObject child:childObjRecordsToStampDel_Map.get(childObj)){
                        if(child.get(childObj_Vs_ParentIdMap_ToStamp.get(childObj)) == sObj.get('Id')){
                            child.put('GDPR_Deletion_Date__c',null);
                            childRecordsToUpdate.add(child);
                        }
                    }
                }
                system.debug('childRecordsToUpdate:::'+childRecordsToUpdate);
            }
        }
        //Populating the last touch date field on each record of childRecordsToUpdate with today and updating the records.
        //Note: We are actually udpating the child records.
        if(!childRecordsToUpdate.isEmpty()){
            childRecordsToUpdate = GDPR_Util.populateLastTouchedDate(childRecordsToUpdate);
            //Ordering the records to be udpated to avoid chunking issue.
            childRecordsToUpdate=orderSObjectList(childRecordsToUpdate);
            //update childRecordsToUpdate;
            Database.SaveResult[] srList = Database.update(childRecordsToUpdate, false);
            GDPR_Util.processResults(srList,childRecordsToUpdate);
        }

    }

    /*
    *   Method      :removeAnonyDate_OnChildRecords
    *   Purpose     :This method will remove the Anonymization date on all child records available in each sObject record of given sObject list.
    */
    /********To be used in future*******/
    /*public static void removeAnonyDate_OnChildRecords(GDPR_Stamping__mdt gdprStampingRec,list<sObject> newlist){
        //childObjToStamp list holds the child object api names.
        list<String> childObjToStamp = new list<String>();
        if(gdprStampingRec.Related_Child_records_to_stamp_Anonymize__c.contains(',')){
            childObjToStamp = gdprStampingRec.Related_Child_records_to_stamp_Anonymize__c.split(',');
        }else{
            childObjToStamp.add(gdprStampingRec.Related_Child_records_to_stamp_Anonymize__c);
        } 
        system.debug('childObjToStamp::'+childObjToStamp);
        //childObj_Vs_ParentIdMap_ToStamp map holds the child object api name Vs lookup field API name on the given sObject.
        map<String,String> childObj_Vs_ParentIdMap_ToStamp = new map<String,String>();
        for(String tempStr:childObjToStamp){
            list<String> tempList= tempStr.split(':');
            childObj_Vs_ParentIdMap_ToStamp.put(tempList[0].trim().toLowerCase(),tempList[1].trim().toLowerCase());
        }
        system.debug('childObj_Vs_ParentIdMap_ToStamp:::'+childObj_Vs_ParentIdMap_ToStamp);
        set<String> parentIdset=new set<String>();
        for(sObject sObj:newlist){
            parentIdset.add((String)sObj.get('Id'));
        }

        //childObjRecordsToStampDel_Map is a map of child object API name Vs list of child records.
        map<String, list<sObject>> childObjRecordsToStamp_Map=new map<String, list<sObject>>();
        for(String childObj:childObj_Vs_ParentIdMap_ToStamp.keySet()){
            String qstr = 'SELECT Id,GDPR_Last_Touch_Date__c '+childObj_Vs_ParentIdMap_ToStamp.get(childObj)+ ',GDPR_Anonymization_Date__c FROM '+childObj;
            qstr+= ' WHERE '+childObj_Vs_ParentIdMap_ToStamp.get(childObj)+' IN :parentIdSet';
            system.debug('qstr:::'+qstr);
            list<sObject> childRecords = Database.query(qstr);
            childObjRecordsToStamp_Map.put(childObj,childRecords);
        }
        system.debug('childObjRecordsToStamp_Map::'+childObjRecordsToStamp_Map);
        //childRecordsToUpdate holds the child records to be updated of the given sObject list.
        list<sObject> childRecordsToUpdate = new list<sObject>();
        //Removing the GDPR Anonymization Date on child object records(configured in the GDPR Stamping custom metadata)
        for(sObject sObj:newlist){
            for(String childObj:childObj_Vs_ParentIdMap_ToStamp.keySet()){
                system.debug('childObj:::'+childObj);
                if(childObj.equalsIgnoreCase('Event') || childObj.equalsIgnoreCase('Task')){
                    for(sObject child:childObjRecordsToStamp_Map.get(childObj)){
                        if(child.get(childObj_Vs_ParentIdMap_ToStamp.get(childObj)) == sObj.get('Id')){
                            if(childObj_Vs_ParentIdMap_ToStamp.get(childObj).equalsIgnoreCase('whoId')){
                                if(child.get('whatId')==null){
                                    system.debug('++++');
                                    child.put('GDPR_Anonymization_Date__c',null);
                                } 
                            }else if(childObj_Vs_ParentIdMap_ToStamp.get(childObj).equalsIgnoreCase('whatId')){
                                system.debug('++++');
                                child.put('GDPR_Anonymization_Date__c',null);
                            }
                            childRecordsToUpdate.add(child);
                        }
                    }
                }else{
                    for(sObject child:childObjRecordsToStamp_Map.get(childObj)){
                        if(child.get(childObj_Vs_ParentIdMap_ToStamp.get(childObj)) == sObj.get('Id')){
                            child.put('GDPR_Anonymization_Date__c',null);
                            childRecordsToUpdate.add(child);
                        }
                    }
                }
                system.debug('childRecordsToUpdate:::'+childRecordsToUpdate);
            }
        }
        //Populating the last touch date field on each record of childRecordsToUpdate with today and updating the records.
        //Note: We are actually udpating the child records.
        if(!childRecordsToUpdate.isEmpty()){
            childRecordsToUpdate = GDPR_Util.populateLastTouchedDate(childRecordsToUpdate);
			//Ordering the records to be udpated to avoid chunking issue.
			childRecordsToUpdate=orderSObjectList(childRecordsToUpdate);
            //update childRecordsToUpdate;
            Database.SaveResult[] srList = Database.update(childRecordsToUpdate, false);
            GDPR_Util.processResults(srList);
        }
    }*/

    /*
    *   Method      :handleParentUpdate_stamping
    *   Purpose     :This method will handle the stamping logic for parent records of the corresponding the sObject records available in the given sObject list.
    */
    public static void handleParentUpdate_stamping(GDPR_Stamping__mdt gdprStampingRec,list<sObject> sObjlist,String sObjectType){
        //Querying all records as we can't put condition on long text area fields.
        list<GDPR_Stamping__mdt> parentgdprStampingList = [SELECT Id,Stamping_Condition__c,Populate_Deletion_Date__c,Populate_Anonymization_Date__c,Base_Stamping_Date_Field_Deletion__c,Base_Stamping_Date_Field_Anonymize__c,Child_Objects_To_Consider_Anonymize__c,Child_Objects_To_Consider_Deletion__c,Child_Objects_Override_Deletion__c,Child_Objects_Override_Anonymize__c,Object_Name__c,Related_Child_records_to_stamp_Deletion__c,Related_Child_records_to_stamp_Anonymize__c,Retention_period_for_object__c,Retention_Before_Anonymization__c
                                                           FROM GDPR_Stamping__mdt];
        GDPR_Stamping__mdt parentgRec;

        String childRecStr='';
        system.debug('parentgdprStampingList::::'+parentgdprStampingList);
        for(GDPR_Stamping__mdt gRec:parentgdprStampingList){
            system.debug('gRec:::'+gRec);

            //Either of below condition is enough to get parent id from Child_Objects_To_Consider_Deletion__c or Child_Objects_To_Consider_Anonymize__c
            if(gRec.Populate_Deletion_Date__c &&
               gRec.Child_Objects_To_Consider_Deletion__c != null &&
               gRec.Child_Objects_To_Consider_Deletion__c.containsIgnoreCase(sObjectType+':')){
                   system.debug('....');
                   parentgRec=gRec;
                   childRecStr = gRec.Child_Objects_To_Consider_Deletion__c;
                   if(childRecStr!=''){
                       parentStampingHelper(childRecStr,sObjectType,sObjlist,parentgRec,'Stamp');
                   }
               }else if(gRec.Populate_Anonymization_Date__c &&
                        gRec.Child_Objects_To_Consider_Anonymize__c != null &&
                        gRec.Child_Objects_To_Consider_Anonymize__c.containsIgnoreCase(sObjectType+':')){
                            system.debug('....');
                            parentgRec=gRec;
                            childRecStr = gRec.Child_Objects_To_Consider_Anonymize__c;
                            if(childRecStr!=''){
                                parentStampingHelper(childRecStr,sObjectType,sObjlist,parentgRec,'Stamp');
                            }
                        }
        }

    }
    /*
    *   Method      :parentStampingHelper
    *   Purpose     :This method is a helper method to handle the stamping or stamping logic for parent records of the corresponding the sObject records available in the given sObject list.
    */
    public static void parentStampingHelper(String childRecStr,String sObjectType,list<sObject> sObjlist,GDPR_Stamping__mdt parentgRec,String stamp_Or_Unstamp){
        system.debug('childRecStr:::'+childRecStr);
        list<Id> sIdList = new List<Id>();
        for(sObject s:sObjlist){
            sIdList.add((Id)s.get('Id'));
        }
        system.debug('sIdList:::'+sIdList);
        map<String,String> childObj_Vs_ParentIdMap = populatechildObj_Vs_ParentIdMap(childRecStr);
        system.debug('childObj_Vs_ParentIdMap:::'+childObj_Vs_ParentIdMap);
        if(childObj_Vs_ParentIdMap.containsKey(sObjectType)){

            //Querying current record again to get parent's Id 
            String qstring = 'SELECT Id,'+childObj_Vs_ParentIdMap.get(sObjectType);
            qstring+=' FROM '+sObjectType+' WHERE Id IN :sIdList';
            sObjlist = Database.query(qstring);
            system.debug('sObjlist:::'+sObjlist);

            list<sObject> sObjectsToProcess = new list<sObject>();

            for(sObject s:sObjlist){
                if(s.get(childObj_Vs_ParentIdMap.get(sObjectType))== null || s.get(childObj_Vs_ParentIdMap.get(sObjectType))==''){
                    system.debug('parent not available...');
                }else{sObjectsToProcess.add(s);}
            }
            //Returning if there is sObjectsToProcess(ie parent list) is empty
            if(sObjectsToProcess.isEmpty()){system.debug('No parent is available to Update');return;}

            system.debug('sObjectsToProcess:::'+sObjectsToProcess);
            list<Id> parentIds = new list<Id>();
            String parentIdAPIName = childObj_Vs_ParentIdMap.get(sObjectType);
            for(sObject sObj:sObjectsToProcess){
                Id pId = (Id)sObj.get(parentIdAPIName);
                system.debug('pId:::'+pId);
                parentIds.add(pId);
            }
            //Preparing the query string to fetch the parent record of each sObject
            qstring = 'SELECT Id';
            if(parentgRec.Populate_Deletion_Date__c){
                qstring+=',GDPR_Deletion_Date__c';
            }
            if(parentgRec.Populate_Anonymization_Date__c){
                qstring+=',GDPR_Anonymization_Date__c';
            }

            qstring+=' FROM '+parentgRec.Object_Name__c+' WHERE Id IN :parentIds';
            if(parentgRec.Stamping_Condition__c!=null && parentgRec.Stamping_Condition__c!=''){
                qstring+=' AND '+parentgRec.Stamping_Condition__c;
            }
            system.debug('qstring:::'+qstring);
            List<sObject> parentObjList = Database.query(qstring);
            system.debug('parentObjList:::'+parentObjList);
            if(parentObjList!=null && !parentObjList.isEmpty()){
                parentIds.clear();
                for(sObject p:parentObjList){
                    system.debug('pId:::'+(Id)p.get('Id'));
                    parentIds.add((Id)p.get('Id'));
                }
                system.debug('calling enqueue----');
                //Enqueue logic is moved to GDPR_StampingHelperBatch as we can't enqueue more than 2 enqueu jobs.
                Database.executeBatch(new GDPR_StampingHelperBatch(parentIds,'Stamp'));
                system.debug('called enqueue----');
            }
        }
    }

    /*
    *   Method      :parentStampingHelper
    *   Purpose     :This method handles the stamping logic for parent records of the corresponding the sObject records available in the given sObject list.
    */
    public static void handleParentUpdate_Unstamping(GDPR_Stamping__mdt gdprStampingRec,list<sObject> sObjList,String sObjectType){
        //Querying all records as we can't put condition on long text area fields.
        list<GDPR_Stamping__mdt> parentgdprStampingList = [SELECT Id,Stamping_Condition__c,Populate_Deletion_Date__c,Populate_Anonymization_Date__c,Base_Stamping_Date_Field_Deletion__c,Base_Stamping_Date_Field_Anonymize__c,Child_Objects_To_Consider_Anonymize__c,Child_Objects_To_Consider_Deletion__c,Child_Objects_Override_Deletion__c,Child_Objects_Override_Anonymize__c,Object_Name__c,Related_Child_records_to_stamp_Deletion__c,Related_Child_records_to_stamp_Anonymize__c,Retention_period_for_object__c,Retention_Before_Anonymization__c
                                                           FROM GDPR_Stamping__mdt];
        GDPR_Stamping__mdt parentgRec;

        String childRecStr='';
        system.debug('parentgdprStampingList::::'+parentgdprStampingList);
        for(GDPR_Stamping__mdt gRec:parentgdprStampingList){
            system.debug('gRec:::'+gRec);
            if(gRec.Populate_Deletion_Date__c &&
               gRec.Child_Objects_To_Consider_Deletion__c != null &&
               gRec.Child_Objects_To_Consider_Deletion__c.containsIgnoreCase(sObjectType+':')){
                   system.debug('....');
                   parentgRec=gRec;
                   childRecStr = gRec.Child_Objects_To_Consider_Deletion__c;
                   if(childRecStr!=''){
                       parentStampingHelper(childRecStr,sObjectType,sObjList,parentgRec,'UnStamp');
                   }
               }else if(gRec.Populate_Anonymization_Date__c &&
                        gRec.Child_Objects_To_Consider_Anonymize__c != null &&
                        gRec.Child_Objects_To_Consider_Anonymize__c.containsIgnoreCase(sObjectType+':')){
                            system.debug('....');
                            parentgRec=gRec;
                            childRecStr = gRec.Child_Objects_To_Consider_Anonymize__c;
                            if(childRecStr!=''){
                                parentStampingHelper(childRecStr,sObjectType,sObjList,parentgRec,'UnStamp');
                            }
                        }
        }
    }
    /*
    *   Method      :parentStampingHelper
    *   Purpose     :This method populates "childObj_Vs_ParentIdMap" map which is a map of "object name" Vs "lookup field API name" in the child object.
    */
    public static map<String,String> populatechildObj_Vs_ParentIdMap(String childRecStr){
        list<String> childObjList = new list<String>();
        if(childRecStr.contains(',')){
            childObjList =childRecStr.split(',');
        }else{
            childObjList.add(childRecStr);
        }
        system.debug('childObjList::'+childObjList);

        map<String,String> childObj_Vs_ParentIdMap = new map<String,String>();
        for(String tempStr:childObjList){
            list<String> tempList= tempStr.split(':');
            childObj_Vs_ParentIdMap.put(tempList[0].trim(),tempList[1].trim());
        }
        return childObj_Vs_ParentIdMap;
    }

    /*
    *   Method      :prepareQueryString
    *   Purpose     :Method to create a query string based on the sObject type. Purpose attribute is to know if "for Update" or not
    */
    public static String prepareQueryString(GDPR_Stamping__mdt gdprStampingRec,list<Id> sObjIds,String sObjectType, String purpose,Boolean includeStampingCondition){
        if(sObjectType.equalsIgnoreCase('User')){
            purpose='';
        }
        //Adding GDPR_Deletion_Date__c and GDPR_Anonymization_Date__c to the query string only if they are applicable for the given object.
        String qstring = 'SELECT Id,GDPR_Last_Touch_Date__c';
        if(gdprStampingRec.Populate_Deletion_Date__c){
            qstring+=',GDPR_Deletion_Date__c';
        }
        if(gdprStampingRec.Populate_Anonymization_Date__c){
            qstring+=',GDPR_Anonymization_Date__c';
        }
        if(gdprStampingRec.Base_Stamping_Date_Field_Deletion__c!=null && gdprStampingRec.Base_Stamping_Date_Field_Deletion__c!=''){
            if(gdprStampingRec.Base_Stamping_Date_Field_Deletion__c.contains(',')){
                for(String baseDate:gdprStampingRec.Base_Stamping_Date_Field_Deletion__c.split(',')){
                    qstring+=','+baseDate;
                }
            }else{
                qstring+=','+gdprStampingRec.Base_Stamping_Date_Field_Deletion__c;
            }
        }
        //"Base Stamping Date Field for anonymization" accepts/works only single field. If there is requirement to anonymize based on multiple dates, 
        //code can be reused from above(deletion logic)
        if(gdprStampingRec.Base_Stamping_Date_Field_Anonymize__c!=null &&
           gdprStampingRec.Base_Stamping_Date_Field_Anonymize__c!='' &&
           !qstring.containsIgnoreCase(gdprStampingRec.Base_Stamping_Date_Field_Anonymize__c)){
               qstring+=','+gdprStampingRec.Base_Stamping_Date_Field_Anonymize__c;
           }
        if(sObjectType.equalsIgnoreCase('Task') || sObjectType.equalsIgnoreCase('Event')){
            qstring+=',whatId, whoId ';
        }
        if(!qstring.containsIgnoreCase('LastModifiedDate')){
            qstring+=',LastModifiedDate ';
        }
        qstring+=' FROM '+sObjectType+' WHERE Id IN :sObjIds ';
        if(sObjectType.equalsIgnoreCase('Event')){
            qstring+=' AND IsChild =false ';
        }
        if(includeStampingCondition && gdprStampingRec.Stamping_Condition__c!=null && gdprStampingRec.Stamping_Condition__c.trim()!=''){
            qstring=qstring+' AND '+gdprStampingRec.Stamping_Condition__c+' ';
        }

        qstring+=purpose;

        system.debug('qstring:::'+qstring);
        return qstring;
    }

    /*
    *   Method      :populateLastTouchedDate
    *   Purpose     :Method to populate the Last Touched Date as Today in given sObject list
    */
    public static list<sObject> populateLastTouchedDate(list<sObject> sObjects){
        Date today_date= System.today();
        for(sObject sObj:sObjects){
            sObj.put('GDPR_Last_Touch_Date__c',today_date);
        }
        return sObjects;
    }

    /*public static void updateParentGDPRTriggerDate(list<sObject> sObjList,String parentLookupAPI, String sObjectType,String parentsObjectType){
        set<Id> parentIdSet = new set<Id>();
        system.debug('--'+parentLookupAPI+'--');
        for(sObject sObj:sObjList){
            parentIdSet.add((Id)sObj.get(parentLookupAPI));
        }
        String queryString = 'SELECT Id, GDPR_Deletion_Date__c FROM '+parentsObjectType+ ' WHERE Id IN :parentIdSet';
        list<sObject> parentRecords= Database.query(queryString);
        system.debug('parentRecords:::'+parentRecords);
        map<Id,sObject> parentsToUpdate = new map<Id,sObject>();
        map<Id,sObject> parentIdVsDeletionDateMap = new map<Id,sObject>();
        for(sObject s:parentRecords){
            parentIdVsDeletionDateMap.put((Id)s.get('Id'),s);
        }
        parentIdSet.clear();
        system.debug('parentIdVsDeletionDateMap:::'+parentIdVsDeletionDateMap);
        for(sObject sObj:sObjList){
            system.debug('parentid:::'+sObj.get(parentLookupAPI));
            //Date tempparentDate = (Date)parentIdVsDeletionDateMap.get((Id)sObj.get('parentLookupAPI'));
            sObject parent = parentIdVsDeletionDateMap.get((Id)sObj.get(parentLookupAPI));
            system.debug('parent:::'+parent);
            if(parent==null){continue;}
            //system.debug('----'+sObj.get('GDPR_Deletion_Date__c'));
            //system.debug('----'+parent.get('GDPR_Deletion_Date__c'));
            if((Date)sObj.get('GDPR_Deletion_Date__c') == (Date)parent.get('GDPR_Deletion_Date__c')){
               // parentIdSet.add((Id)sObj.get(parentLookupAPI));
               parentsToUpdate.put((Id)parent.get('Id'),parent);
            }
        }
        system.debug('parentsToUpdate::'+parentsToUpdate);
        if(!parentsToUpdate.isEmpty()){
            for(sObject s:parentsToUpdate.values()){
                s.put('GDPR_Trigger_DateTime__c',System.now());   
            }
            system.debug('parentsToUpdate::'+parentsToUpdate);
            Database.update(parentsToUpdate.values(),false);            
        }
    }*/

    /*
    *   Method      :updateGDPRTriggerDateTime
    *   Purpose     :Method to populate the "GDPR Trigger Date Time" to trigger GDPR implementation for the given record
    */
    /*public static void updateGDPRTriggerDateTime(list<sObject> sObjects,String sObjectType){
        set<Id> idSet = new set<Id>();
        for(sObject s:sObjects){
            idSet.add(s.id);
        }
        String qstr = 'select id , GDPR_Trigger_DateTime__c from '+sObjectType+ ' where id IN :idSet FOR UPDATE';
        list<sObject> newlist = Database.query(qstr);
        system.debug('newlist:::'+newlist);
        for(sObject sObj :newlist){
            sObj.put('GDPR_Trigger_DateTime__c', System.now());  
        }
        update newlist;
    }*/
    /*
    *   Method      :handleManualOppDelete
    *   Purpose     :Method to create the GDPR Audit log when the opportunity is deleted manually. This is for Tilbuds Module report
    */
    public static void handleManualOppDelete(list<Opportunity> oldList){
        system.debug('in handleManualOppDelete>>>>>');
        String sObjectType = 'Opportunity';
        set<String> fieldList = GDPR_BatchHelper.getGDPRConfigFieldList();
        GDPR_Config__mdt gdprConfigList = GDPR_BatchHelper.getGDPRConfigRecord(fieldList, sObjectType);
        list<GDPR_Audit_Log__c> gdprAuditLogsToInsert = new list<GDPR_Audit_Log__c>();
        if(gdprConfigList!= null){
            set<String> fieldSet = GDPR_BatchHelper.getsObjectFieldSet(sObjectType);
            //Looping over the deleted opportunity records
            for(Opportunity opp : oldList) {
                GDPR_Audit_Log__c glog = new GDPR_Audit_Log__c();
                glog.Record_Id__c = (String)opp.Id;
                //Populating GDPR Audit log records with fields to be retained
                for(String apiName:fieldList){
                    system.debug('apiName:::'+apiName);
                    if(apiName!=null && apiName!='' && apiName!='Object_Name__c'  && gdprConfigList.get(apiName)!=null && gdprConfigList.get(apiName)!=''){
                        system.debug('gdprConfigList.get(apiName):::'+gdprConfigList.get(apiName));
                        if(fieldSet.contains((String)gdprConfigList.get(apiName))){
                            glog.put(apiName,String.valueOf(opp.get((String)gdprConfigList.get(apiName))));
                        }
                    }
                }
                glog.Object_Name__c = sObjectType;
                system.debug('glog:::'+glog);
                gdprAuditLogsToInsert.add(glog);
            }
            Database.insert(gdprAuditLogsToInsert,false);
        }
    }
    /*
    *   Method      :insertProcessTransactionRecord
    *   Purpose     :Method to create the ProcessTransaction record when exception occurs
    */
    public static void insertProcessTransactionRecord(String errorMessage){
        ProcessTransaction__c  pt= new ProcessTransaction__c();
        pt.Process__c = 'Salesforce GDPR';
        pt.Error_Message__c = errorMessage;
        insert pt;
    }

    /*
    *   Method      :handleGDPRProcessFromTrigger
    *   Purpose     :Method to handle GDPR process from Trigger
    */
    public static void handleGDPRProcessFromTrigger(list<sObject> oldList, list<sObject> newList,Boolean isDelete,Boolean isUndelete,Boolean isAfter){
        //This method logic should execute only in after delete and after undelete
        if(isAfter && (isDelete || isUndelete)){
            String sObjectType;
            if (isDelete){
                sObjectType = findsObjectType((String)oldList[0].Id);
            } else if (isUndelete){
                sObjectType = findsObjectType((String)newList[0].Id);
            }

            list<GDPR_Buffer_Table__c> bufferList = new list<GDPR_Buffer_Table__c>();
            if (isDelete){
                list<GDPR_Stamping__mdt> gdprStampingList = [SELECT Id,Object_Name__c,Child_Objects_To_Consider_Anonymize__c,Child_Objects_To_Consider_Deletion__c
                                                             FROM GDPR_Stamping__mdt];
                for(GDPR_Stamping__mdt gRec:gdprStampingList){
                    if(gRec.Child_Objects_To_Consider_Deletion__c!=null && gRec.Child_Objects_To_Consider_Deletion__c.containsIgnoreCase(sObjectType+':')){
                        String parentIdAPI = findParentIdAPIFromGDPRStampingRecord(gRec.Child_Objects_To_Consider_Deletion__c,sObjectType);
                        bufferList.addAll(getBufferRecords(Trigger.old,parentIdAPI,gRec.Object_Name__c));
                        //updateParentGDPRTriggerDate(Trigger.old,parentIdAPI, sObjectType,gRec.Object_Name__c);
                    }
                    if(gRec.Child_Objects_To_Consider_Anonymize__c!=null && gRec.Child_Objects_To_Consider_Anonymize__c.containsIgnoreCase(sObjectType+':')){
                        String parentIdAPI = findParentIdAPIFromGDPRStampingRecord(gRec.Child_Objects_To_Consider_Anonymize__c,sObjectType);
                        bufferList.addAll(getBufferRecords(Trigger.old,parentIdAPI,gRec.Object_Name__c));
                        //updateParentGDPRTriggerDate(Trigger.old,parentIdAPI, sObjectType,gRec.Object_Name__c);
                    }
                }
            }else if(isUndelete){
                bufferList.addAll(getBufferRecords(Trigger.new,'Id',sObjectType));
                //updateGDPRTriggerDateTime(Trigger.new,sObjectType);
            }
            if(!bufferList.isEmpty()){
                upsert bufferList;
            }
        }
    }

    /*
    *   Method      :getBufferRecords
    *   Purpose     :Method to return GDPR Buffer Table Records(either updated or new) for parent
    */
    public static list<GDPR_Buffer_Table__c> getBufferRecords(list<sObject> sObjList,String IdAPI,String sObjectType){
        set<Id> IdSet = new set<Id>();
        for(sObject sObj:sObjList){
            if(sObj.get(IdAPI)!=null){
                IdSet.add((Id)sObj.get(IdAPI));
            }
        }
        system.debug('IdSet::::'+IdSet);
        list<GDPR_Buffer_Table__c> existingBufferRecords = [SELECT Id,Record_Id_18_digits__c,Operation_Type__c,status__c
                                                           FROM GDPR_Buffer_Table__c
                                                           WHERE Record_Id_18_digits__c IN :IdSet AND Status__c = 'Ready' AND Object_Name__c =:sObjectType];
        map<String,GDPR_Buffer_Table__c> recordIdVsBufferRecord_Map = new map<String,GDPR_Buffer_Table__c>();
        for(GDPR_Buffer_Table__c buffRec:existingBufferRecords){
            recordIdVsBufferRecord_Map.put(buffRec.Record_Id_18_digits__c,buffRec);
        }
        list<GDPR_Buffer_Table__c> bufferRecordsToUpsert = new list<GDPR_Buffer_Table__c>();
        for(Id idVal:IdSet){
            if(recordIdVsBufferRecord_Map.containsKey((String)idVal)){
                GDPR_Buffer_Table__c buffRec = recordIdVsBufferRecord_Map.get((String)idVal);
                buffRec.Operation_Type__c = 'Stamping';
                bufferRecordsToUpsert.add(buffRec);
            }else{
                GDPR_Buffer_Table__c buffRec = new GDPR_Buffer_Table__c();
                buffRec.Record_Id__c = (String)idVal;
                buffRec.Object_Name__c = sObjectType;
                buffRec.Operation_Type__c = 'Stamping';
                buffRec.Status__c = 'Ready';
                bufferRecordsToUpsert.add(buffRec);
            }
        }
        return bufferRecordsToUpsert;
    }

    /*
    *   Method      :findParentIdAPIFromGDPRStampingRecord
    *   Purpose     :Method to find the parent id API name out of field named "Child Objects To Consider"
    */
    public static String findParentIdAPIFromGDPRStampingRecord(String str,String sObjectType){
        str=str.toLowerCase();
        sObjectType=sObjectType.toLowerCase();
        system.debug('sObjectType--'+sObjectType+'--');
        system.debug('str--'+str+'--');
        String parentIdAPI ='';
        Integer startIndex = str.indexOf(sObjectType+':');

        startIndex +=sObjectType.length()+1;
        system.debug('----'+startIndex);
        Integer endIndex = str.indexOf(',',startIndex);
        system.debug('===='+endIndex);

        if(endIndex ==-1){
            system.debug('++++'+str.subString(startIndex));
            return str.subString(startIndex);
        }else{
            system.debug('++++'+str.subString(startIndex,endIndex));
            return str.subString(startIndex,endIndex);
        }
    }
    /*
    *   Method      :orderSObjectList
    *   Purpose     :Method to order the child sobjects. Implemented to fix the chunking issue.
    */
    public static list<sObject> orderSObjectList(list<sObject> sObjectList){
        list<sObject> orderedSObjectList = new list<sObject>();
        //Map to store records based on the object type(i.e. key prefix)
        map<String,list<sObject>> typeVsSObjectList_Map =new map<String,list<sObject>>();
        system.debug('typeVsSObjectList_Map:::'+typeVsSObjectList_Map);
        for(sObject sObj:sObjectList){
            list<sObject> tempList = new list<sObject>();
            if(typeVsSObjectList_Map.containsKey(((String)sObj.get('Id')).left(3))){
                tempList.addAll(typeVsSObjectList_Map.get(((String)sObj.get('Id')).left(3)));
            }
            tempList.add(sObj);
            typeVsSObjectList_Map.put(((String)sObj.get('Id')).left(3),tempList);
        }
        system.debug('typeVsSObjectList_Map:::'+typeVsSObjectList_Map);
        //looping over the map keyset and creating a list containing ordered sObjects.
        for(String keyPrefix:typeVsSObjectList_Map.keyset()){
            for(sObject rec:typeVsSObjectList_Map.get(keyPrefix)){
                orderedSObjectList.add(rec);
            }
        }
        system.debug('orderedSObjectList:::'+orderedSObjectList);
        return orderedSObjectList;
    }

    /*
    * Method used for calculation of individual number of Buffer records per object type.
    * Overriden value is taken into consideration if it is:
    *    1) not empty
    *    2) greater than zero
    *    3) less than global value
    */
    public static Integer calculateNumberOfRecordsToProcess(GDPR_Batch_Config__mdt gdprBatchConfig, GDPR_Stamping__mdt stampingConfig) {
        Integer globalSOQLlimitValue = (gdprBatchConfig == null || gdprBatchConfig.No_of_Buffer_Table_records_to_Process__c == null)
                ? 200 : (Integer)gdprBatchConfig.No_of_Buffer_Table_records_to_Process__c;
        System.debug('globalSOQLlimitValue:::::'+globalSOQLlimitValue);
        Integer overrideSOQLlimitValue = (stampingConfig != null)
                ? (Integer) stampingConfig.No_of_Buffer_Table_records_to_Process__c
                : null;
        system.debug('overrideSOQLlimitValue:::::'+overrideSOQLlimitValue);
        Integer soqlLimitValue = (overrideSOQLlimitValue != null && overrideSOQLlimitValue < globalSOQLlimitValue)
                ? overrideSOQLlimitValue : globalSOQLlimitValue;
        system.debug('soqlLimitValue:::::'+soqlLimitValue);
        return soqlLimitValue;
    }

    public static void handleGDPRProcessFromTriggerUnDelete( list<sObject> newList){
        //This method logic should execute only in after delete and after undelete
            String sObjectType;
                sObjectType = findsObjectType((String)newList[0].Id);
            list<GDPR_Buffer_Table__c> bufferList = new list<GDPR_Buffer_Table__c>();
            bufferList.addAll(getBufferRecords(newList,'Id',sObjectType));
            if(!bufferList.isEmpty()){
                upsert bufferList;
            }
    }

    public static void handleGDPRProcessFromTriggerDelete(list<sObject> oldList){
        //This method logic should execute only in after delete and after undelete
        String sObjectType;
        sObjectType = findsObjectType((String)oldList[0].Id);
        list<GDPR_Buffer_Table__c> bufferList = new list<GDPR_Buffer_Table__c>();
        list<GDPR_Stamping__mdt> gdprStampingList = [SELECT Id,Object_Name__c,Child_Objects_To_Consider_Anonymize__c,Child_Objects_To_Consider_Deletion__c
                                                        FROM GDPR_Stamping__mdt];
        for(GDPR_Stamping__mdt gRec:gdprStampingList){
            if(gRec.Child_Objects_To_Consider_Deletion__c!=null && gRec.Child_Objects_To_Consider_Deletion__c.containsIgnoreCase(sObjectType+':')){
                String parentIdAPI = findParentIdAPIFromGDPRStampingRecord(gRec.Child_Objects_To_Consider_Deletion__c,sObjectType);
                bufferList.addAll(getBufferRecords(oldList,parentIdAPI,gRec.Object_Name__c));
            }
            if(gRec.Child_Objects_To_Consider_Anonymize__c!=null && gRec.Child_Objects_To_Consider_Anonymize__c.containsIgnoreCase(sObjectType+':')){
                String parentIdAPI = findParentIdAPIFromGDPRStampingRecord(gRec.Child_Objects_To_Consider_Anonymize__c,sObjectType);
                bufferList.addAll(getBufferRecords(oldList,parentIdAPI,gRec.Object_Name__c));
                //updateParentGDPRTriggerDate(Trigger.old,parentIdAPI, sObjectType,gRec.Object_Name__c);
            }
        }
        if(!bufferList.isEmpty()){
            upsert bufferList;
        }
    }
}