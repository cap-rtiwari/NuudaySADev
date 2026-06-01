/*
*	Author	:Accenture-Srinath Vallab
*	Date	:1/Feb/2018
*	Purpose	:This class is used to unstamp GDPR deletion date and GDPR Anonymization date on all the objects 
*			 mentioned in the GDPR_Stamping__mdt. 
*			 Logic makes use of fields mentioned in the GDPR_Stamping__mdt to stamp the records.
*/
public class GDPR_UnStamping implements Queueable {
    private List<Id> sObjIds;
    private static Boolean throwUnhandledException = false;

    public GDPR_UnStamping(){
        //Empty constructor
    }
    public GDPR_UnStamping(List<Id> sObjIds){
        this.sObjIds = sObjIds;
    }

    public GDPR_UnStamping(List<Id> sObjIds, Boolean throwException) {
        if(Test.isRunningTest()) {
            throwUnhandledException = throwException;
        }
        this.sObjIds = sObjIds;
    }
    /*
    *	Method		:removeStampingDates
    *	Purpose		:Method is called from the process builders of multiple objects. Takes list of sObject Ids and processes the UnStamping logic.
    */
    @InvocableMethod(label='Remove Stamping Dates' description='Removes the GDPR Deletion Date and GDPR Anonymization Date based on the configuration available in GDPR Stamping custom metadata')
    public static void removeStampingDates(List<Id> sObjIds){
        system.debug('---in removeStampingDates');       
        System.enqueueJob(new GDPR_UnStamping(sObjIds));
    }

    public void execute(QueueableContext context) {
        system.debug('in execute');
        if ((Test.isRunningTest() && throwUnhandledException) || !Test.isRunningTest()) {
            GDPR_Stamping_Finalizer gdprStampingFinalizer = new GDPR_Stamping_Finalizer(sObjIds);
            System.attachFinalizer(gdprStampingFinalizer);
        }
        //find the sobject type of the given record based on the Id field
        Id sObjIdValue = sObjIds[0];
        String sObjectType = sObjIdValue.getSObjectType().getDescribe().getName();
        removeStampingDatesHelper(sObjIds, sObjectType);
    }
    /*
    *	Method		:removeStampingDatesHelper
    *	Purpose		:Helper method called in execute method to process the UnStamping logic.
    */
    public static void removeStampingDatesHelper(list<Id> sObjIds,String sObjectType){
        list<GDPR_Stamping__mdt> gdprStampingList = [SELECT Id,Stamping_Condition__c,Populate_Deletion_Date__c,Populate_Anonymization_Date__c,Base_Stamping_Date_Field_Deletion__c,Base_Stamping_Date_Field_Anonymize__c,Child_Objects_To_Consider_Anonymize__c,Child_Objects_To_Consider_Deletion__c,Child_Objects_Override_Deletion__c,Child_Objects_Override_Anonymize__c,Object_Name__c,Related_Child_records_to_stamp_Deletion__c,Related_Child_records_to_stamp_Anonymize__c,Retention_period_for_object__c,Retention_Before_Anonymization__c
                                                     FROM GDPR_Stamping__mdt
                                                     WHERE Object_Name__c like :sObjectType  limit 1];

        if(gdprStampingList==null || gdprStampingList.isEmpty()){
            GDPR_Util.insertProcessTransactionRecord('GDPR_Stamping__mdt is not available for '+sObjectType+'. \nLocation:removeStampingDatesHelper method of GDPR_UnStamping class. \nDatetime:'+system.now());
            return;
        }
        GDPR_Stamping__mdt gdprStampingRec;
        try{
            if(gdprStampingList != null && !gdprStampingList.isEmpty()){
                gdprStampingRec = gdprStampingList[0];
                system.debug('gdprStampingRec:::'+gdprStampingRec);
                
                String qstring = GDPR_Util.prepareQueryString(gdprStampingRec,sObjIds,sObjectType,' FOR UPDATE',false);
                system.debug('qstring:::'+qstring);
                
                List<sObject> newlist = Database.query(qstring);
                system.debug('newlist::'+newlist);
                //Returning if the records are not available to Stamping
                if(newlist==null || newlist.isEmpty()){
                    //Logic to update the status of the buffer table records to 'Closed'
                    GDPR_Util.updateBufferTableData(sObjIds,null,null,false);
                    return;
                }	
                //currentDeletionDateMap stores the record id Vs Deletion date of given record.
                Map<Id,Date> currentDeletionDateMap =  new Map<Id,Date>();
                //currentAnonDateMap stores the record id Vs Anonymization date of given record.
                Map<Id,Date> currentAnonDateMap =  new Map<Id,Date>();
                for(sObject s:newlist){
                    if(gdprStampingRec.Populate_Deletion_Date__c && s.get('GDPR_Deletion_Date__c')!=null){
                        currentDeletionDateMap.put((Id)s.get('Id'),(Date)s.get('GDPR_Deletion_Date__c'));
                    }
                    if(gdprStampingRec.Populate_Anonymization_Date__c && s.get('GDPR_Anonymization_Date__c')!=null){
                        currentAnonDateMap.put((Id)s.get('Id'),(Date)s.get('GDPR_Anonymization_Date__c'));
                    }
                }
                system.debug('currentDeletionDateMap::::'+currentDeletionDateMap);
                system.debug('currentAnonDateMap::::'+currentAnonDateMap);
                //Removing GDPR_Deletion_Date__c from sobject
                if(gdprStampingRec.Populate_Deletion_Date__c){
                    newlist=GDPR_Util.removeDeletionDate(newlist);    
                }
                
                //Removing GDPR_Anonymization_Date__c from sobject
                if(gdprStampingRec.Populate_Anonymization_Date__c){
                    newlist=GDPR_Util.removeAnonymizationDate(newlist);    
                } 
                
                //Populating the Last Touched Date in the given record. 
                if(gdprStampingRec.Populate_Deletion_Date__c || gdprStampingRec.Populate_Anonymization_Date__c){
                    newlist = GDPR_Util.populateLastTouchedDate(newlist);
                }
                
                list<sObject> sObjectsToBeUpdated = new List<sObject>();
                for(sObject s:newlist){
                    //Updating the record only when GDPR dates are changed
                    if((gdprStampingRec.Populate_Deletion_Date__c && currentDeletionDateMap.get((Id)s.get('Id')) != s.get('GDPR_Deletion_Date__c')) || 
                       (gdprStampingRec.Populate_Anonymization_Date__c && currentAnonDateMap.get((Id)s.get('Id')) != s.get('GDPR_Anonymization_Date__c'))){
                           system.debug('GDPR dates are changed....');
                           sObjectsToBeUpdated.add(s);
                           system.debug('sObject to be updated:::'+s);
                       }
                }
                
                //Updating the sObject records
                Database.SaveResult[] srList;
                if(!sObjectsToBeUpdated.isEmpty()){
                    srList = Database.update(sObjectsToBeUpdated, false);
                    system.debug('srList:::'+srList);
                    GDPR_Util.processResults(srList,sObjectsToBeUpdated);
                    //Logic to update the status of the buffer table records to 'Closed'
                	GDPR_Util.updateBufferTableData(sObjIds,srList,sObjectsToBeUpdated,false);
                }else{
                    system.debug('No records to be updated.. Returning...');
                    //Logic to update the status of the buffer table records to 'Closed'
                	GDPR_Util.updateBufferTableData(sObjIds,srList,sObjectsToBeUpdated,false);
                    return;
                }
                
                
                system.debug('-----time:::'+system.now());            
                //Removing deletion date on child records that are configured in the GDPR Stamping custom metadata
                if(gdprStampingRec.Populate_Deletion_Date__c && gdprStampingRec.Related_Child_records_to_stamp_Deletion__c!=null && gdprStampingRec.Related_Child_records_to_stamp_Deletion__c!=''){
                    GDPR_Util.removeDeletionDate_OnChildRecords(gdprStampingRec, newlist);
                }
                //Removing anonymization date on child records that are configured in the GDPR Stamping custom metadata
                /*********To be used in future********/
                /*if(gdprStampingRec.Populate_Anonymization_Date__c && gdprStampingRec.Related_Child_records_to_stamp_Anonymize__c!=null && gdprStampingRec.Related_Child_records_to_stamp_Anonymize__c!=''){
                    GDPR_Util.removeAnonyDate_OnChildRecords(gdprStampingRec, newlist);
                }*/
                //Updating the parent's GDPR Dates
                if(gdprStampingRec.Populate_Deletion_Date__c || gdprStampingRec.Populate_Anonymization_Date__c){
                    system.debug('calling handleParentUpdate---');
                    //Database.executeBatch(new GDPR_StampingHelperBatch(gdprStampingRec,newlist,sObjectType,'unstamp'));
                    GDPR_Util.handleParentUpdate_Unstamping(gdprStampingRec,newlist,sObjectType);
                }
            }
        }catch(Exception e){
            system.debug('Exception occured....');
            GDPR_Util.updateBufferTableData(sObjIds,null,null,true);
            GDPR_Util.insertProcessTransactionRecord(e.getMessage());
        }

        if(Test.isRunningTest() && throwUnhandledException) {
            throw new UnhandledException(TEST_EXCEPTION);
        }
    }

    public static String TEST_EXCEPTION = 'This is a test exception';
    public class UnhandledException extends Exception {}
}