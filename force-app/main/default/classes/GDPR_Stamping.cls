/*
*	Author	:Accenture-Srinath Vallab
*	Date	:1/Feb/2018
*	Purpose	:This class is used to stamp GDPR deletion date and GDPR Anonymization date on all the objects 
*			 mentioned in the GDPR_Stamping__mdt. 
*			 Logic makes use of fields mentioned in the GDPR_Stamping__mdt to stamp the records.
*/
public class GDPR_Stamping implements Queueable {
    private List<Id> sObjIds;
    private static List<sObject> sObjectsToBeUpdated = new List<sObject>();
    private static Database.SaveResult[] srList;
    private static Boolean throwUnhandledException = false;

    public GDPR_Stamping(List<Id> sObjIds, Boolean throwException) {
        if(Test.isRunningTest()) {
            throwUnhandledException = throwException;
        }
        this.sObjIds = sObjIds;
    }
    public GDPR_Stamping(List<Id> sObjIds){
        this.sObjIds = sObjIds;
    }
    /*
    *	Method		:populateStampingDates
    *	Purpose		:Method is called from the process builders of multiple objects. Takes list of sObject Ids and processes the Stamping logic.
    */
    @InvocableMethod(label='Populate Stamping Dates' description='Stamps the GDPR Deletion Date and GDPR Anonymization Date based on the configuration available in GDPR Stamping custom metadata')
    public static void populateStampingDates(List<Id> sObjIds){
        system.debug('---in populateStampingDates');       
        System.enqueueJob(new GDPR_Stamping(sObjIds));
    }
    public void execute(QueueableContext context) {
        if((Test.isRunningTest() && throwUnhandledException) || !Test.isRunningTest()) {
            GDPR_Stamping_Finalizer gdprStampingFinalizer = new GDPR_Stamping_Finalizer(sObjIds);
            System.attachFinalizer(gdprStampingFinalizer);
        }
        system.debug('in execute');
       //find the sobject type of the given record based on the Id field
        Id sObjIdValue = sObjIds[0];
        String sObjectType = sObjIdValue.getSObjectType().getDescribe().getName();

        populateStampingDatesHelper(sObjIds,sObjectType);
    }
    /*
    *	Method		:populateStampingDatesHelper
    *	Purpose		:Helper method called in execute method to process the Stamping logic.
    */
    public static void populateStampingDatesHelper(list<Id> sObjIds,String sObjectType){
        if(Test.isRunningTest() && throwUnhandledException) {
            DmlException e = new DmlException();
            e.setMessage('UNABLE_TO_LOCK_ROW');
            throw e;
        }

        list<GDPR_Stamping__mdt> gdprStampingList = [SELECT Id,Stamping_Condition__c,Populate_Deletion_Date__c,Populate_Anonymization_Date__c,Base_Stamping_Date_Field_Deletion__c,Base_Stamping_Date_Field_Anonymize__c,Child_Objects_To_Consider_Anonymize__c,Child_Objects_To_Consider_Deletion__c,Child_Objects_Override_Deletion__c,Child_Objects_Override_Anonymize__c,Object_Name__c,Related_Child_records_to_stamp_Deletion__c,Related_Child_records_to_stamp_Anonymize__c,Retention_period_for_object__c,Retention_Before_Anonymization__c
                                                     FROM GDPR_Stamping__mdt
                                                     WHERE Object_Name__c like :sObjectType limit 1];
        if(gdprStampingList==null || gdprStampingList.isEmpty()){
            GDPR_Util.insertProcessTransactionRecord('GDPR_Stamping__mdt is not available for '+sObjectType+'. \nLocation:populateStampingDatesHelper method of GDPR_Stamping class. \nDatetime:'+system.now());
            return;
        }
        GDPR_Stamping__mdt gdprStampingRec;
        
        if(gdprStampingList != null && !gdprStampingList.isEmpty()){
            try{
                gdprStampingRec = gdprStampingList[0];
                system.debug('gdprStampingRec:::'+gdprStampingRec);
                
                String qstring =GDPR_Util.prepareQueryString(gdprStampingRec,sObjIds,sObjectType,'FOR UPDATE',true);
                system.debug('qstring:::'+qstring);
                
                List<sObject> newlist = Database.query(qstring);
                system.debug('newlist::'+newlist);
                //Returning if the records are not available to Stamping
                if(newlist==null || newlist.isEmpty()){
                    //Logic to update the status of the buffer table records to 'Closed'
                    GDPR_Util.updateBufferTableData(sObjIds,null,null,false);
                    return;
                }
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
                
                //Populating the default values for GDPR Deletion Date and GDPR Anonymization Date
                newlist = GDPR_Util.populateDefaultDates(gdprStampingRec, newlist);
                
                //Populating the actual GDPR Deletion Date on given object record
                if(gdprStampingRec.Populate_Deletion_Date__c && gdprStampingRec.Child_Objects_Override_Deletion__c){
                    newlist = GDPR_Util.populateActualDeletionDate(gdprStampingRec, newlist);
                }
                
                //Populating the actual GDPR Anonymization Date on given object record
                /*********To be used in the Future*******/
                /*if(gdprStampingRec.Populate_Anonymization_Date__c && gdprStampingRec.Child_Objects_Override_Anonymize__c){
                    newlist = GDPR_Util.populateActualAnonymizationDate(gdprStampingRec, newlist);
                }*/
                
                //Populating the Last Touched Date in the given record. 
                if(gdprStampingRec.Populate_Deletion_Date__c || gdprStampingRec.Populate_Anonymization_Date__c){
                    newlist = GDPR_Util.populateLastTouchedDate(newlist);
                }
                
                //system.debug('currentDeletionDate:::'+currentDeletionDate);
                //system.debug('new date:::'+newlist[0].get('GDPR_Deletion_Date__c'));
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
                if(!sObjectsToBeUpdated.isEmpty()){
                    Map<Id,sObject> sObjectsToBeUpdatedMap = new Map<Id,SObject>();
                    sObjectsToBeUpdatedMap.putAll(sObjectsToBeUpdated);

                    srList = Database.update(sObjectsToBeUpdatedMap.values(), false);
                    system.debug('srList:::'+srList);
                    GDPR_Util.processResults(srList,sObjectsToBeUpdated);
                    
                }else{
                    system.debug('No records to be updated.. Returning...');
                    //Commented return statement to allow calculation of parent records even when given record's deletion date is not changed
                    //return;
                }
                //Logic to update the status of the buffer table records to 'Closed'
                GDPR_Util.updateBufferTableData(sObjIds,srList,sObjectsToBeUpdated,false);
                if(!sObjectsToBeUpdated.isEmpty()){
                    //Stamping deletion date on child records that are configured in the GDPR Stamping custom metadata
                    if(gdprStampingRec.Populate_Deletion_Date__c && gdprStampingRec.Related_Child_records_to_stamp_Deletion__c!=null && gdprStampingRec.Related_Child_records_to_stamp_Deletion__c!=''){
                        GDPR_Util.stampDeletionDate_OnChildRecords(gdprStampingRec, sObjectsToBeUpdated);
                    }
                    //Stamping anonymization date on child records that are configured in the GDPR Stamping custom metadata
                    //*****To be used in future******/
                    /*if(gdprStampingRec.Populate_Anonymization_Date__c && gdprStampingRec.Related_Child_records_to_stamp_Anonymize__c !=null && gdprStampingRec.Related_Child_records_to_stamp_Anonymize__c!=''){
                        GDPR_Util.stampAnonyDate_OnChildRecords(gdprStampingRec, sObjectsToBeUpdated);
                    }*/
                }
                //Updating the parent's GDPR Dates
                if(gdprStampingRec.Populate_Deletion_Date__c || gdprStampingRec.Populate_Anonymization_Date__c){
                    system.debug('calling handleParentUpdate---');
                    //GDPR_Util.handleParentUpdate_stamping(gdprStampingRec,sObjectsToBeUpdated,sObjectType);
                    GDPR_Util.handleParentUpdate_stamping(gdprStampingRec,newlist,sObjectType);
                }
            }catch(Exception e){
                if(!GDPR_Util.retryAllRecordsIfPossible(sObjIds, e.getMessage())) {
                    GDPR_Util.updateBufferTableData(sObjIds, null, null, true);
                }
                GDPR_Util.insertProcessTransactionRecord(e.getMessage());
            }
        }
    }
}