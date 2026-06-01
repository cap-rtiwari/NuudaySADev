/*
*	Author	:Accenture-Srinath Vallab
*	Date	:19/Feb/2018
*	Purpose	:This class is used to stamp GDPR deletion date and GDPR Anonymization date on Task and Event objects 
*			 Logic makes use of fields mentioned in the GDPR_Stamping__mdt to stamp the records.
*/
public class GDPR_Stamping_Activities {	
    /*
    *	Method		:removeStampingDates
    *	Purpose		:This method is called from Process builder of Task and Event. Takes list of sObject Ids and processes the Stamping logic.
    */
    @InvocableMethod(label='Populate Stamping Dates Activities' description='Stamps the GDPR Deletion Date and GDPR Anonymization Date based on the configuration available in GDPR Stamping custom metadata for special objects like task and event')
    public static void populateStampingDates_Activities(List<Id> sObjIds){
        system.debug('---in populateStampingDates_Special');  
        system.debug('sObjIds:::'+sObjIds);
        
        //Method call to find the sObject type of the given record based on the Id field
        String sObjectType = GDPR_Util.findsObjectType(sObjIds[0]);
        list<GDPR_Stamping__mdt> gdprStampingList = [SELECT Id,Stamping_Condition__c,Populate_Deletion_Date__c,Populate_Anonymization_Date__c,Base_Stamping_Date_Field_Deletion__c,Base_Stamping_Date_Field_Anonymize__c,Child_Objects_To_Consider_Anonymize__c,Child_Objects_To_Consider_Deletion__c,Child_Objects_Override_Deletion__c,Child_Objects_Override_Anonymize__c,Object_Name__c,Related_Child_records_to_stamp_Deletion__c,Related_Child_records_to_stamp_Anonymize__c,Retention_period_for_object__c,Retention_Before_Anonymization__c
                                                     FROM GDPR_Stamping__mdt
                                                     WHERE Object_Name__c like :sObjectType limit 1];
        
        if(gdprStampingList!=null && !gdprStampingList.isEmpty()){
            GDPR_Stamping__mdt gdprStampingRec;
            if(gdprStampingList != null && !gdprStampingList.isEmpty()){
                gdprStampingRec = gdprStampingList[0];
                system.debug('gdprStampingRec:::'+gdprStampingRec);
                //Actual logic of the stamping is available here
                handleStampingForSpecialObjects(gdprStampingRec, sObjIds,sObjectType);
            }
        }
    }
    /*
    *	Method		:handleStampingForSpecialObjects
    *	Purpose		:Helper method is called populateStampingDates_Activities. Handles actual processing logic.
	*				:Method holds the actual logic to populate the GDPR dates based on what Id and who Id availability
    */
    public static void handleStampingForSpecialObjects(GDPR_Stamping__mdt gdprStampingRec,list<Id> sObjIds,String sObjectType){
        system.debug('sObjIds:::'+sObjIds);
        try{
            //Prepare qstring to fetch records
            String qstring = GDPR_Util.prepareQueryString(gdprStampingRec, sObjIds, sObjectType,'FOR UPDATE',true);
            system.debug('qstring::'+qstring);
            List<sObject> newlist = Database.query(qstring);
            system.debug('newlist::'+newlist);
            //Returning if the records are not available to Stamping
            if(newlist==null || newlist.isEmpty()){
                //Logic to update the status of the buffer table records to 'Closed'
                GDPR_Util.updateBufferTableData(sObjIds,null,null,false);
                return;
            }		
            //keys map stores the object key prefix(first 3 characters of the record Id) Vs corresponding Object name
            Map<String,String> keys = new Map<String,String>();
            Map<String,Schema.SobjectType> describe = Schema.getGlobalDescribe();
            for(String s:describe.keyset()){
                keys.put(describe.get(s).getDescribe().getKeyPrefix(),s);
            }
            //whatTypes stores object names of corresponding what Id value
            set<String> whatTypes = new set<String>();
            //whoTypes stores object names of corresponding who Id value
            set<String> whoTypes = new set<String>();
            //whatIds stores the set of Ids of what Id values
            set<Id> whatIds = new set<Id>();
            //whoIds stores the set of Ids of who Id values
            set<Id> whoIds = new set<Id>();
            
            for(sObject s:newlist){
                Id whatId = (Id)s.get('whatId');
                Id whoId = (Id)s.get('whoId');
                
                if(whatId!=null){
                    whatTypes.add(keys.get(String.valueOf(whatId).substring(0,3)));
                    whatIds.add(whatId);
                }
                if(whoId!=null){
                    whoTypes.add(keys.get(String.valueOf(whoId).substring(0,3)));
                    whoIds.add(whoId);
                }
            }        
            system.debug('whatTypes:::::'+whatTypes);
            system.debug('whoTypes:::::'+whoTypes);
            //whatID_Vs_Record_Map stores what record Id Vs record.
            map<Id,sObject> whatID_Vs_Record_Map = new map<Id,sObject>();
            for(String whatType:whatTypes){
                set<String> parentfieldSet = GDPR_BatchHelper.getsObjectFieldSet(whatType);
                //Preparing qstring for parent(whatType)
                qstring = 'SELECT Id ';
                if(parentfieldSet.contains('GDPR_Deletion_Date__c')){
                    qstring+= ',GDPR_Deletion_Date__c ';
                }
                if(parentfieldSet.contains('GDPR_Anonymization_Date__c')){
                    qstring+= ',GDPR_Anonymization_Date__c ';
                }
                if(parentfieldSet.contains('GDPR_Last_Touch_Date__c')){
                    qstring+= ',GDPR_Last_Touch_Date__c ';
                }
                qstring+= ' FROM '+whatType +' WHERE Id IN :whatIds';
                List<sObject> whatList = Database.query(qstring);
                system.debug('whatList:::'+whatList);
                for(sObject s:whatList){
                    whatID_Vs_Record_Map.put((Id)s.get('Id'),s);
                }
            }
            system.debug('whatID_Vs_Record_Map:::'+whatID_Vs_Record_Map);
            //whoId_Vs_Record_Map stores who record Id Vs record.
            map<Id,sObject> whoId_Vs_Record_Map = new map<Id,sObject>();
            for(String whoType:whoTypes){
                set<String> parentfieldSet = GDPR_BatchHelper.getsObjectFieldSet(whoType);
                //Preparing qstring for parent(whoType)
                qstring = 'SELECT Id ';
                if(parentfieldSet.contains('GDPR_Deletion_Date__c')){
                    qstring+= ',GDPR_Deletion_Date__c ';
                }
                if(parentfieldSet.contains('GDPR_Anonymization_Date__c')){
                    qstring+= ',GDPR_Anonymization_Date__c ';
                }
                if(parentfieldSet.contains('GDPR_Last_Touch_Date__c')){
                    qstring+= ',GDPR_Last_Touch_Date__c ';
                }
                qstring+= ' FROM '+whoType +' WHERE Id IN :whoIds';
                List<sObject> whoList = Database.query(qstring);
                system.debug('whoList:::'+whoList);
                for(sObject s:whoList){
                    whoId_Vs_Record_Map.put((Id)s.get('Id'),s);
                }
            }
            system.debug('whoId_Vs_Record_Map:::'+whoId_Vs_Record_Map);
            //populateIndividualLogic_list stores the records which should be populated with the GDPR dates individual configuration instead of GDPR dates on what and who.
            list<Id> populateIndividualLogic_list = new list<Id>();
            
            //Storing the current values of GDPR dates which will be compared after calculation
            Map<Id,Date> currentDeletionDateMap =  new Map<Id,Date>();
            Map<Id,Date> currentAnonDateMap =  new Map<Id,Date>();
            for(sObject s:newlist){
                if(gdprStampingRec.Populate_Deletion_Date__c && s.get('GDPR_Deletion_Date__c')!=null){
                    currentDeletionDateMap.put((Id)s.get('Id'),(Date)s.get('GDPR_Deletion_Date__c'));
                }
                if(gdprStampingRec.Populate_Anonymization_Date__c && s.get('GDPR_Anonymization_Date__c')!=null){
                    currentAnonDateMap.put((Id)s.get('Id'),(Date)s.get('GDPR_Anonymization_Date__c'));
                }
            }
    
            for(sObject sObj:newlist){
                //Below booleans will tell if there is a need to check for who Id's date fields
                Boolean checkWhoId_For_Del = false;
                Boolean checkWhoId_For_Anon = false;
                //If what Id is available, GDPR  dates are populated on to the task or Event.
                if(sObj.get('whatId') != null){
                    String what_sObjectType = GDPR_Util.findsObjectType((Id)sObj.get('whatId'));
                    set<String> parentfieldSet = GDPR_BatchHelper.getsObjectFieldSet(what_sObjectType);
                    if(gdprStampingRec.Populate_Deletion_Date__c && !parentfieldSet.contains('GDPR_Deletion_Date__c')) {
                        checkWhoId_For_Del = true;
                    }
                    if(gdprStampingRec.Populate_Anonymization_Date__c && !parentfieldSet.contains('GDPR_Anonymization_Date__c')) {
                        checkWhoId_For_Anon = true;
                    }
                    
                    sObject whatRecord = whatID_Vs_Record_Map.get((Id)sObj.get('whatId'));
                    system.debug('whatRecord:::'+whatRecord);
                    //populating the GDPR_Deletion_Date__c date based on its availability on what object
                    if(gdprStampingRec.Populate_Deletion_Date__c && !checkWhoId_For_Del){
                        if(whatRecord.get('GDPR_Deletion_Date__c')!=null){
                            system.debug('not null');
                            sObj.put('GDPR_Deletion_Date__c',whatRecord.get('GDPR_Deletion_Date__c'));
                        }else{
                            system.debug(' null');
                            sObj.put('GDPR_Deletion_Date__c',null);
                        }
                    }
                    //populating the GDPR_Anonymization_Date__c date based on its availability on what object
                    if(gdprStampingRec.Populate_Anonymization_Date__c && !checkWhoId_For_Anon){
                        if(whatRecord.get('GDPR_Anonymization_Date__c')!=null){
                            sObj.put('GDPR_Anonymization_Date__c',whatRecord.get('GDPR_Anonymization_Date__c'));
                        }else{
                            sObj.put('GDPR_Anonymization_Date__c',null);
                        }
                    }
                    
                }
                system.debug('checkWhoId_For_Del:::'+checkWhoId_For_Del);
                system.debug('checkWhoId_For_Anon:::'+checkWhoId_For_Anon);
                //Below boolean will tell there is need for population of GDPR dates based on the individual logic.
                Boolean populateIndividualLogic =false;
                if((sObj.get('whatId') == null) || ((gdprStampingRec.Populate_Deletion_Date__c && checkWhoId_For_Del) || (gdprStampingRec.Populate_Anonymization_Date__c && checkWhoId_For_Anon)) ){
                    if(sObj.get('whoId')!=null){
                        String who_sObjectType = GDPR_Util.findsObjectType((Id)sObj.get('whoId'));
                        set<String> parentfieldSet = GDPR_BatchHelper.getsObjectFieldSet(who_sObjectType);
                        
                        sObject whoRecord = whoId_Vs_Record_Map.get((Id)sObj.get('whoId'));
                        system.debug('whoRecord:::'+whoRecord);
                        //populating the GDPR_Deletion_Date__c date based on its availability on who object
                        if(gdprStampingRec.Populate_Deletion_Date__c){
                            if(parentfieldSet.contains('GDPR_Deletion_Date__c')){
                                if(whoRecord.get('GDPR_Deletion_Date__c')!=null){
                                    sObj.put('GDPR_Deletion_Date__c',whoRecord.get('GDPR_Deletion_Date__c'));
                                }else{
                                    //Populate based on Task/Event's individual logic
                                    system.debug('----');
                                    populateIndividualLogic = true;
                                    populateIndividualLogic_list.add((Id)sObj.get('Id'));
                                }
                            }else{
                                system.debug('----');
                                populateIndividualLogic= true;
                                populateIndividualLogic_list.add((Id)sObj.get('Id'));
                            }
                        }
                        //populating the GDPR_Anonymization_Date__c date based on its availability on who object
                        if(gdprStampingRec.Populate_Anonymization_Date__c){
                            if(parentfieldSet.contains('GDPR_Anonymization_Date__c')){
                                if(whoRecord.get('GDPR_Anonymization_Date__c')!=null){
                                    sObj.put('GDPR_Anonymization_Date__c',whoRecord.get('GDPR_Anonymization_Date__c'));
                                }else{
                                    //Populate based on Task/Event's individual logic
                                    system.debug('----');
                                    populateIndividualLogic = true;
                                    populateIndividualLogic_list.add((Id)sObj.get('Id'));
                                }
                            }else{
                                system.debug('----');
                                populateIndividualLogic = true;
                                populateIndividualLogic_list.add((Id)sObj.get('Id'));
                            }
                        }
                    }else{
                        //Populate based on Task/Event's individual logic
                        system.debug('----');
                        populateIndividualLogic = true;
                        populateIndividualLogic_list.add((Id)sObj.get('Id'));
                    }
                }
            }
            //sObjectsToBeUpdated contains records to be updated.
            list<sObject> sObjectsToBeUpdated = new List<sObject>();
            for(sObject s:newlist){
                if((gdprStampingRec.Populate_Deletion_Date__c && currentDeletionDateMap.get((Id)s.get('Id')) != s.get('GDPR_Deletion_Date__c')) || 
                       (gdprStampingRec.Populate_Anonymization_Date__c && currentAnonDateMap.get((Id)s.get('Id')) != s.get('GDPR_Anonymization_Date__c'))){
                           system.debug('GDPR dates are changed....');
                           sObjectsToBeUpdated.add(s);
                           system.debug('sObject to be updated:::'+s);
                       }
            }
            Database.SaveResult[] srList;
            if(!sObjectsToBeUpdated.isEmpty()){
                sObjectsToBeUpdated = GDPR_Util.populateLastTouchedDate(sObjectsToBeUpdated);
                srList = Database.update(sObjectsToBeUpdated, false);
                system.debug('srList:::'+srList);
                GDPR_Util.processResults(srList,sObjectsToBeUpdated);
                
            }else{
                system.debug('No records to be updated.....');
            }
            GDPR_Util.updateBufferTableData(sObjIds,srList,sObjectsToBeUpdated,false);
            //Processing the records for which individual dates population logic should be handled.
            if(!populateIndividualLogic_list.isEmpty()){
                system.debug('----populateIndividualLogic_list::'+populateIndividualLogic_list);
                System.enqueueJob(new GDPR_Stamping(populateIndividualLogic_list));
            }
        }catch(Exception e){
            GDPR_Util.updateBufferTableData(sObjIds,null,null,true);
                    GDPR_Util.insertProcessTransactionRecord(e.getMessage());
        }
    }
}