/*
*   Author  :Accenture-Srinath Vallab
*   Date    :14/Mar/2018
*   Purpose :This is a Batch is to Delete the Static Records(that are configured in GDPR Batch Config records)
*/
global class GDPR_Static_Batch implements Database.Batchable<sObject>{

    global final list<String> objectList;
    global final Integer objectIndex;

    global GDPR_Static_Batch(list<String> objectList, Integer objectIndex){
        this.objectList = objectList;
        this.objectIndex = objectIndex;
    }

    global Database.QueryLocator start(Database.BatchableContext BC){
        String sObjectType = objectList[objectIndex];
        GDPR_Stamping__mdt gdprStampingRec;
        list<GDPR_Stamping__mdt> gdprStampingList = [SELECT Id,Create_GDPR_Audit_Log__c,Stamping_Condition__c,Populate_Deletion_Date__c,Populate_Anonymization_Date__c,Base_Stamping_Date_Field_Deletion__c,Base_Stamping_Date_Field_Anonymize__c,Child_Objects_To_Consider_Anonymize__c,Child_Objects_To_Consider_Deletion__c,Child_Objects_Override_Deletion__c,Child_Objects_Override_Anonymize__c,Object_Name__c,Related_Child_records_to_stamp_Deletion__c,Related_Child_records_to_stamp_Anonymize__c,Retention_period_for_object__c,Retention_Before_Anonymization__c
        FROM GDPR_Stamping__mdt
        WHERE Object_Name__c like :sObjectType limit 1];

        if(gdprStampingList !=null && !gdprStampingList.isEmpty()){
            gdprStampingRec = gdprStampingList[0];
            //Creating date value before whose records should be deleted.
            Date thresholdDate = System.today().addDays(-(Integer)gdprStampingRec.Retention_period_for_object__c);
            system.debug('thresholdDate:::'+thresholdDate);
            string qstr='SELECT Id ';
            for(String fieldAPI :gdprStampingRec.Base_Stamping_Date_Field_Deletion__c.split(',')){
                qstr+=', '+fieldAPI;
            }
            qstr+= ' FROM '+sObjectType;
            if(gdprStampingRec.Base_Stamping_Date_Field_Deletion__c.contains(',')){
                qstr+=' WHERE (';
                for(String fieldAPI :gdprStampingRec.Base_Stamping_Date_Field_Deletion__c.split(',')){
                    qstr+=fieldAPI+ '<= :thresholdDate OR ';
                }
                qstr = qstr.removeEnd(' OR ');
                qstr+=')';
            }else{
                qstr+=' WHERE '+gdprStampingRec.Base_Stamping_Date_Field_Deletion__c+ '<= :thresholdDate';
            }
            // qstr+= ' ORDER BY LastModifiedDate ';
            qstr += ' ORDER BY CreatedDate ';
            qstr+= ' limit '+GDPR_BatchHelper.getBatchRecordLimit('static');
            system.debug('qstr:::'+qstr);
            return Database.getQueryLocator(qstr);
        }

        GDPR_Util.insertProcessTransactionRecord('GDPR_Stamping__mdt is not available for '+sObjectType+'. \nLocation:GDPR_Static_Batch. \nDatetime:'+system.now());
        //This is executed if there is no GDPR_Stamping_mdt(error scenario)
        Date tempdate = System.today().addDays(100);
        String qstr = 'SELECT Id from Account WHERE lastModifiedDate= :tempdate';
        system.debug('-------'+Database.query(qstr));
        return Database.getQueryLocator(qstr);
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope){
        system.debug('---');
        String sObjectType = objectList[objectIndex];
        GDPR_Stamping__mdt gdprStampingRec;
        list<GDPR_Stamping__mdt> gdprStampingList = [SELECT Id,Create_GDPR_Audit_Log__c,Stamping_Condition__c,Populate_Deletion_Date__c,Populate_Anonymization_Date__c,Base_Stamping_Date_Field_Deletion__c,Base_Stamping_Date_Field_Anonymize__c,Child_Objects_To_Consider_Anonymize__c,Child_Objects_To_Consider_Deletion__c,Child_Objects_Override_Deletion__c,Child_Objects_Override_Anonymize__c,Object_Name__c,Related_Child_records_to_stamp_Deletion__c,Related_Child_records_to_stamp_Anonymize__c,Retention_period_for_object__c,Retention_Before_Anonymization__c
        FROM GDPR_Stamping__mdt
        WHERE Object_Name__c like :objectList[objectIndex] limit 1];

        if(gdprStampingList !=null && !gdprStampingList.isEmpty()){
            gdprStampingRec = gdprStampingList[0];
        }
        //gdprStampingList is always available as null check is done in start method
        Date thresholdDate = System.today().addDays(-(Integer)gdprStampingRec.Retention_period_for_object__c);
        //Date thresholdDatetime = System.now().addDays(-(Integer)gdprStampingRec.Retention_period_for_object__c);
        Map<String,sObject> toBeDeleted = new map<string,sObject>();
        for(sObject s:scope){
            String baseDateAPI = GDPR_Util.getDateFieldAPI(gdprStampingRec,s,'del');
            if(s.get(baseDateAPI) instanceof DateTime){
                if((DateTime)s.get(baseDateAPI)<=thresholdDate){
                    toBeDeleted.put((String)s.Id,s);
                }
            }
            else{
                if((Date)s.get(baseDateAPI)<=thresholdDate){
                    toBeDeleted.put((String)s.Id,s);
                }
            }
        }

        //Process delete of records
        if(toBeDeleted!=null && !toBeDeleted.isEmpty()){
            system.debug('toBeDeleted:::'+toBeDeleted);
            //Database.DeleteResult[] drList = Database.delete(toBeDeleted.values(), false);
            UtilityController.deleteSObjectRecords(toBeDeleted.values(),'Salesforce GDPR', false);
        }
    }

    global void finish(Database.BatchableContext BC){
        system.debug('In finish ::objectIndex::'+objectIndex);
        if(objectIndex<(objectList.size()-1)){
            if(!Test.isRunningTest()){
                Database.executeBatch(new GDPR_Static_Batch(objectList,objectIndex+1));
            }
        }
    }
}