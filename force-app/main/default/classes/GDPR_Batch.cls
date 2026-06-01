/**
*	@Author	:Accenture-Srinath Vallab
*	@Date	:21/Feb/2018
*	@description 	:Batch to Delete or Anonymize the records whose corresponding GDPR date is today.
*			        :Batch will be executed recursively until it processed for all objects mentioned in the GDPR_Batch_Config__mdt(custom metadata)
*			        :This batch is called by GDPR_Schedule schedular which supplies the object list to process.
*  	Change	: SFT-6762: Added a criteria to reduce the number of records returned whene doing the stamping test (where User object is involved) because more than 200 records will give problems in the executeBatch test
*/
global class GDPR_Batch implements Database.Batchable<sObject> {

    global final list<String> objectList;
    global final Integer objectIndex;

    global GDPR_Batch(list<String> objectList, Integer objectIndex) {
        this.objectList = objectList;
        this.objectIndex = objectIndex;
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        system.debug(LoggingLevel.INFO, '::::objectList[objectIndex]:::' + objectList[objectIndex]);
        set<String> fieldList = GDPR_BatchHelper.getGDPRConfigFieldList();
        System.debug('fieldList: '+fieldList);
        //To Do null and empty check for fieldList
        GDPR_Config__mdt gdprConfigList = GDPR_BatchHelper.getGDPRConfigRecord(fieldList, objectList[objectIndex]);
        System.debug('gdprConfigList: '+gdprConfigList);
        list<String> sobjectFieldList = new list<String>();
        set<String> fieldSet = GDPR_BatchHelper.getsObjectFieldSet(objectList[objectIndex]);
        system.debug('GDPR Config List: '+gdprConfigList);
        if (gdprConfigList != null) {
            for (String apiName : fieldList) {
                system.debug('apiName:::' + apiName);
                if (apiName != null && apiName != '' && apiName != 'Object_Name__c' && gdprConfigList.get(apiName) != null && gdprConfigList.get(apiName) != '') {
                    if (fieldSet.contains((String) gdprConfigList.get(apiName))) {
                        sobjectFieldList.add((String) gdprConfigList.get(apiName));
                    }
                }
            }
        }

        system.debug('sobjectFieldList:::' + sobjectFieldList);
        String qstr = 'SELECT Id,LastModifiedDate ';
        if (fieldSet.contains('GDPR_Anonymized__c')) {
            qstr += ',GDPR_Anonymized__c ';
        }
        if (fieldSet.contains('GDPR_Anonymization_Date__c')) {
            qstr += ',GDPR_Anonymization_Date__c ';
        }
        if (fieldSet.contains('GDPR_Deletion_Date__c')) {
            qstr += ',GDPR_Deletion_Date__c ';
        }

        if (!sobjectFieldList.isEmpty()) {
            qstr += ',';
            qstr = qstr + string.join(sobjectFieldList, ',');
        }

        qstr = qstr + ' FROM ' + objectList[objectIndex] ;
        qstr = qstr + ' WHERE GDPR_Exemption__c = false ';
        if (fieldSet.contains('GDPR_Deletion_Date__c') || fieldSet.contains('GDPR_Anonymization_Date__c')) {
            qstr += ' AND (';
            if (fieldSet.contains('GDPR_Deletion_Date__c')) {
                qstr += 'GDPR_Deletion_Date__c <= today ';
            }
            if (fieldSet.contains('GDPR_Deletion_Date__c') && fieldSet.contains('GDPR_Anonymization_Date__c')) {
                qstr += ' OR ';
            }
            if (fieldSet.contains('GDPR_Anonymization_Date__c')) {
                qstr += 'GDPR_Anonymization_Date__c <= today ';
            }
            qstr += ' )';
            if (Test.isRunningTest() && objectList[objectIndex] == 'user') {
                //Added this criteria to reduce the number of records returned when doing the GDPR_Stamping_Tests (where User object is involved)
                //because more than 200 records will give problems in the executeBatch.
                qstr += ' AND GDPR_Anonymized__c = false ';
            }
        }
        qstr += ' ORDER BY LastModifiedDate ';
        if(!Test.isRunningTest()) {
            qstr += ' limit ' + GDPR_BatchHelper.getBatchRecordLimit('dynamic');
        } else {
            qstr += ' DESC limit 195';
        }
        system.debug('qstr:::::' + qstr);
        system.debug(LoggingLevel.INFO, 'data::::' + Database.query(qstr));
        system.debug(LoggingLevel.INFO, '----' + Database.getQueryLocator(qstr));
        return Database.getQueryLocator(qstr);
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope) {
        system.debug(LoggingLevel.INFO, 'Execute batch : ' + objectList[objectIndex]);
        // If Contact check if it is connected to case or contract
        System.debug('Scope: '+scope);
        if (objectList[objectIndex] == 'Contact') {
            GDPR_BatchHelper.contactBackupAndLookupReroutingOnRelatedContractsAndCases(scope);
        }
        Map<String, sObject> toBeDeleted = new map<string, sObject>();
        map<String, sObject> toBeAnonymized = new map<String, sObject>();
        set<String> fieldSet = GDPR_BatchHelper.getsObjectFieldSet(objectList[objectIndex]);

        Integer minRetentionPeriodAfterModify = GDPR_BatchHelper.getMinimumRetainValue();
        system.debug(LoggingLevel.INFO, 'minRetentionPeriodAfterModify::' + minRetentionPeriodAfterModify);
        for (sObject s : scope) {
            //system.debug(LoggingLevel.INFO, 's:::' + s);
            DateTime dT = (DateTime) s.get('LastModifiedDate');
            Date tempLastModDate = date.newinstance(dT.year(), dT.month(), dT.day());
            if (fieldSet.contains('GDPR_Deletion_Date__c') && s.get('GDPR_Deletion_Date__c') != null && (Date) s.get('GDPR_Deletion_Date__c') <= System.today()) {
                Integer daysBetween = tempLastModDate.daysBetween(System.today());
                system.debug(LoggingLevel.INFO, 'daysBetween::' + daysBetween);
                if (daysBetween > minRetentionPeriodAfterModify) {
                    toBeDeleted.put((String) s.Id, s);
                }
            }
            else if (fieldSet.contains('GDPR_Anonymization_Date__c') && s.get('GDPR_Anonymization_Date__c') != null && (Date) s.get('GDPR_Anonymization_Date__c') <= System.today()) {
                toBeAnonymized.put((String) s.Id, s);
            }
        }
        //Fetching the corresponding GDPR_Stamping record of the sObject to "createGDPRAuditLogs" boolean (to determine if the GDPR Audit Logs are to be created or not)
        list<GDPR_Stamping__mdt> gdprStampingList = [
                SELECT Id, Create_GDPR_Audit_Log__c, Stamping_Condition__c, Delete_Related_Files__c, Populate_Deletion_Date__c, Populate_Anonymization_Date__c, Base_Stamping_Date_Field_Deletion__c, Base_Stamping_Date_Field_Anonymize__c, Child_Objects_To_Consider_Anonymize__c, Child_Objects_To_Consider_Deletion__c, Child_Objects_Override_Deletion__c, Child_Objects_Override_Anonymize__c, Object_Name__c, Related_Child_records_to_stamp_Deletion__c, Related_Child_records_to_stamp_Anonymize__c, Retention_period_for_object__c, Retention_Before_Anonymization__c
                FROM GDPR_Stamping__mdt
                WHERE Object_Name__c like :objectList[objectIndex]
                limit 1
        ];
        system.debug(LoggingLevel.INFO, 'stamping record: ' + gdprStampingList);
        Boolean createGDPRAuditLogs = false;
        if (gdprStampingList != null && !gdprStampingList.isEmpty()) {
            GDPR_Stamping__mdt gdprStampingRec = gdprStampingList[0];
            createGDPRAuditLogs = gdprStampingRec.Create_GDPR_Audit_Log__c;
        }
        //gdprStampingList is always available as null check is done in start method
        system.debug(LoggingLevel.INFO, 'createGDPRAuditLogs:::' + createGDPRAuditLogs);
        //Process delete of records
        if (toBeDeleted != null && !toBeDeleted.isEmpty()) {
            system.debug(LoggingLevel.INFO, 'toBeDeleted:::' + toBeDeleted);
            // Check if the Delete Related fieles checkbox in the custom metatdata is set to true.
            if (gdprStampingList[0].Delete_Related_Files__c) {
                GDPR_BatchHelper.deleteRelatedFileRecords(objectList[objectIndex], toBeDeleted);
            }
            Database.DeleteResult[] drList = Database.delete(toBeDeleted.values(), false);
            GDPR_BatchHelper.processDeleteResults(objectList[objectIndex], drList, toBeDeleted, createGDPRAuditLogs);
        }

        //Process Anonymization of records
        if (toBeAnonymized != null && !toBeAnonymized.isEmpty()) {

            for (sObject s : toBeAnonymized.values()) {
                s.put('GDPR_Anonymized__c', true);
            }
            system.debug(LoggingLevel.INFO, 'toBeAnonymized:::' + toBeAnonymized);
            //Database.SaveResult[] srList = Database.update(toBeAnonymized.values(), false);
            UtilityController.updateSObjectRecords(toBeAnonymized.values(), 'Salesforce GDPR', false);
            //To implement for process save results of anonymization
            //GDPR_BatchHelper.processDeleteResults(objectList[objectIndex],srList,toBeAnonymized);
        }

    }

    global void finish(Database.BatchableContext BC) {
        system.debug(LoggingLevel.INFO, 'In finish ::objectIndex::' + objectIndex);
        if (objectIndex < (objectList.size() - 1)) {
            if (!Test.isRunningTest()) {
                Database.executeBatch(new GDPR_Batch(objectList, objectIndex + 1));
            }

        }
    }
}