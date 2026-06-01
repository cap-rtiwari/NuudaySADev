/**
*   @author  :Accenture-Srinath Vallab
*   @date    :21/Feb/2018
*   @description :This is a Batch helper to Delete or Anonymize the records whose corresponding GDPR date is today.
*/
public class GDPR_BatchHelper {
    /**
     * @param isStaticOrDynamic String
     * @return limitValue Integer
     * @description Method to get the "Batch_Records_limit_for_Static_Objects__c" from "GDPR Batch Config" custom metadata
     */
    public static Integer getBatchRecordLimit(String isStaticOrDynamic) {
        Integer limitValue = 1000;
        if (isStaticOrDynamic.equalsIgnoreCase('static')) {
            GDPR_Batch_Config__mdt gdprBatchConfig = [
                    SELECT Batch_Records_limit_for_Static_Objects__c
                    FROM GDPR_Batch_Config__mdt
                    LIMIT 1
            ];
            limitValue = (Integer) gdprBatchConfig.Batch_Records_limit_for_Static_Objects__c;
        }
        else if (isStaticOrDynamic.equalsIgnoreCase('dynamic')) {
            GDPR_Batch_Config__mdt gdprBatchConfig = [
                    SELECT Batch_Records_limit_for_Dynamic_Objects__c
                    FROM GDPR_Batch_Config__mdt
                    LIMIT 1
            ];
            limitValue = (Integer) gdprBatchConfig.Batch_Records_limit_for_Dynamic_Objects__c;
        }
        return limitValue;
    }
    /**
     * @return Integer Minimum Retention Period after Modify field
     * @description Method to get the "Minimum_Retention_Period_after_Modify__c" from "GDPR Batch Config" custom metadata
     */
    public static Integer getMinimumRetainValue() {
        GDPR_Batch_Config__mdt gdprBatchConfig = [
                SELECT Minimum_Retention_Period_after_Modify__c
                FROM GDPR_Batch_Config__mdt
                LIMIT 1
        ];
        return (Integer) gdprBatchConfig.Minimum_Retention_Period_after_Modify__c;
    }

    /**
     * @param sObjectName String
     * @param toBeDeleted Map<String, sObject>
     * @description Method to Delete the related files record based the Delete Related files checkbox in the custom metadata type.
     */
    public static void deleteRelatedFileRecords(String sObjectName, Map<String, sObject> toBeDeleted) {
        // SFT-1494 : Delete associated files of the sObject records

        // Query all the ContentDocumentLinks associated with the sObject to delete the related content document records.
        List<ContentDocumentLink> cdlList = [
                Select Id, LinkedEntityId, ContentDocumentId
                From ContentDocumentLink
                Where LinkedEntityId IN :toBeDeleted.keySet()
        ];
        system.debug(LoggingLevel.INFO, 'cdlList: ' + cdlList);
        List<Id> cdlDeleteList = new List<Id>();
        Set<Id> cdList = new Set<Id>();
        Set<Id> conDocumentIdList = new Set<Id>();
        List<ContentDocumentLink> allCDLList = new List<ContentDocumentLink>();
        // Get all the conent documents from the CDL records.
        for (ContentDocumentLink cdl : cdlList) {
            cdList.add(cdl.ContentDocumentId);
        }
        system.debug(LoggingLevel.INFO, 'cdList: ' + cdList);
        // get all the CDL records associated with the Content documents from above to check if the Content document is associated with any other sobject record(eg: Contract)
        if (cdList != null && !cdList.isEmpty()) {
            allCDLList = [
                    Select Id, LinkedEntityId, ContentDocumentId, LinkedEntity.Type
                    From ContentDocumentLink
                    Where ContentDocumentId IN :cdList
            ];
        }
        system.debug(LoggingLevel.INFO, 'allCDLList: ' + allCDLList);

        Set<Id> otherSobjectIds = new Set<Id>();

        // Get the sObject record ids associated with the CDL which are not present in the original delete list coming from the scope of the batch.
        for (ContentDocumentLink cdl : allCDLList) {
            if (cdl.LinkedEntity.Type == sObjectName) {
                if (!toBeDeleted.keySet().contains(cdl.LinkedEntityId)) {
                    otherSobjectIds.add(cdl.LinkedEntityId);
                }
            }
        }
        // List the Content documents that are associated to other sbjects and shouldnt be deleted.         
        for (ContentDocumentLink cdl : allCDLList) {
            if (otherSobjectIds.contains(cdl.LinkedEntityId)) {
                conDocumentIdList.add(cdl.ContentDocumentId);
            }
        }
        system.debug(LoggingLevel.INFO, 'conDocumentIdList: ' + conDocumentIdList);
        // Now get all the Content documents that needs to be deleted excluding the content document from the above set.
        for (ContentDocumentLink cdl : cdlList) {
            if (!conDocumentIdList.contains(cdl.ContentDocumentId)) {
                cdlDeleteList.add(cdl.ContentDocumentId);
            }
        }
        system.debug(LoggingLevel.INFO, 'cdlDeleteList : ' + cdlDeleteList);

        //Process delete of content document records
        if (cdlDeleteList != null && !cdlDeleteList.isEmpty()) {
            Database.DeleteResult[] delFilesList = Database.delete(cdlDeleteList, false);
        }

    }

    /**
     * @param sObjectType String
     * @param deleteResults List<Database.DeleteResult>
     * @param delRecordsMap Map<String, SObject>
     * @param createGDPRAuditLogs Boolean
     * @description Method to insert GDPR Audit logs for successfully deletion and process transaction records for errors
     */
    public static void processDeleteResults(String sObjectType, list<Database.DeleteResult> deleteResults, map<String, sObject> delRecordsMap, Boolean createGDPRAuditLogs) {
        list<ProcessTransaction__c> errorlogsToInsert = new list<ProcessTransaction__c>();
        //Fetch GDPR config field list
        set<String> fieldList = getGDPRConfigFieldList();
        GDPR_Config__mdt gdprConfigList = getGDPRConfigRecord(fieldList, sObjectType);

        list<GDPR_Audit_Log__c> gdprAuditLogsToInsert = new list<GDPR_Audit_Log__c>();
        if (gdprConfigList != null) {
            set<String> fieldSet = getsObjectFieldSet(sObjectType);
            //Looping over all deleteResults
            for (Database.DeleteResult dr : deleteResults) {
                if (dr.isSuccess()) {

                    system.debug(LoggingLevel.INFO, 'delete success----');
                    GDPR_Audit_Log__c glog = new GDPR_Audit_Log__c();
                    glog.Record_Id__c = (String) dr.getId();
                    sObject tempObj = delRecordsMap.get(glog.Record_Id__c);
                    //Populating GDPR Audit log records with fields to be retained
                    for (String apiName : fieldList) {
                        system.debug(LoggingLevel.INFO, 'apiName:::' + apiName);
                        if (apiName != null && apiName != '' && apiName != 'Object_Name__c' && gdprConfigList.get(apiName) != null && gdprConfigList.get(apiName) != '') {
                            system.debug(LoggingLevel.INFO, 'gdprConfigList.get(apiName):::' + gdprConfigList.get(apiName));
                            if (fieldSet.contains((String) gdprConfigList.get(apiName))) {
                                glog.put(apiName, String.valueOf(tempObj.get((String) gdprConfigList.get(apiName))));
                            }
                        }
                    }
                    glog.Object_Name__c = sObjectType;
                    system.debug(LoggingLevel.INFO, 'glog:::' + glog);
                    gdprAuditLogsToInsert.add(glog);
                }
            }
        }
        else {
            //Verifying if GDPR Audit logs should be created or not based on the configuration available in the GDPR Stamping custom metadata
            if (createGDPRAuditLogs) {
                //Creating GDPR Audit logs with record id and object name populated
                for (Database.DeleteResult dr : deleteResults) {
                    if (dr.isSuccess()) {
                        GDPR_Audit_Log__c glog = new GDPR_Audit_Log__c();
                        glog.Record_Id__c = dr.getId();
                        glog.Object_Name__c = sObjectType;
                        gdprAuditLogsToInsert.add(glog);
                    }
                }
            }
        }
        //Inserting gdpr audit log records
        if (!gdprAuditLogsToInsert.isEmpty()) {
            insert gdprAuditLogsToInsert;
        }
        // Processing errors in deletion
        for (Database.DeleteResult dr : deleteResults) {
            if (!dr.isSuccess()) {
                // Operation failed, so get all errors                
                for (Database.Error err : dr.getErrors()) {
                    System.debug(LoggingLevel.ERROR, 'The following error has occurred.');
                    System.debug(LoggingLevel.ERROR, err.getStatusCode() + ': ' + err.getMessage());
                    System.debug(LoggingLevel.ERROR, 'Account fields that affected this error: ' + err.getFields());
                    // Add the error transaction as a ProcessTransaction record
                    ProcessTransaction__c pt = UtilityController.createProcessTransactionRecord('Salesforce GDPR', err.getMessage(), String.valueOf(err.getStatusCode()), dr.getId());

                    errorlogsToInsert.add(pt);
                }
            }
        }
        insert errorlogsToInsert;
    }
    /**
     * @return Set<String>
     * @description Method to create a fields to be retained in GDPR Audit logs
     */
    public static set<String> getGDPRConfigFieldList() {
        //Querying all fields of GDPR_Config__mdt
        Map<String, Schema.SObjectType> m = Schema.getGlobalDescribe() ;
        Schema.SObjectType s = m.get('GDPR_Config__mdt') ;
        Schema.DescribeSObjectResult r = s.getDescribe() ;
        Map<String, Schema.SObjectField> fields = r.fields.getMap() ;

        set<String> fieldList = new set<String>();
        for (Schema.SObjectField sfield : fields.Values()) {
            if (sfield.getDescribe().getname().contains('__c') && sfield.getDescribe().getname() != 'GDPR_Records__c') {
                fieldList.add(sfield.getDescribe().getname());
            }
        }
        return fieldList;
    }
    /**
     * @param fieldList Set<String>
     * @param sObjectType String
     *
     * @return GDPR_Config__mdt
     * @description Method to fetch the GDPR Config(custom metadata) record corresponding to sobjectType with fieldlist mentioned
     */
    public static GDPR_Config__mdt getGDPRConfigRecord(set<String> fieldList, String sObjectType) {
        //String formattedsObjectType = '\''+sObjectType+'\'';
        String queryString = 'SELECT ';
        if (fieldList.contains('Id')) {
            fieldList.remove('Id');
        }
        list<String> flist = new list<String>(fieldList);
        queryString += string.join(flist, ',');
        queryString = queryString.subString(0, queryString.length());
        queryString += ' FROM GDPR_Config__mdt WHERE Object_Name__c like \'' + sObjectType + '\'';
        system.debug(LoggingLevel.INFO, 'queryString:::' + queryString);
        List<GDPR_Config__mdt> gdprConfigList = Database.query(queryString);
        system.debug(LoggingLevel.INFO, 'gdprConfigList :::' + gdprConfigList);
        if (gdprConfigList != null && !gdprConfigList.isEmpty()) {
            return gdprConfigList[0];
        }
        else {
            return null;
        }
    }

    /**
     * @param sObjectType String
     *
     * @return Set<String>
     * @description Method to fetch all available fields as a set of the corresponding sObjectType
     */
    public static set<String> getsObjectFieldSet(String sObjectType) {
        //Querying all fields of sObjectType
        Map<String, Schema.SObjectType> m = Schema.getGlobalDescribe() ;
        Schema.SObjectType s = m.get(sObjectType) ;
        Schema.DescribeSObjectResult r = s.getDescribe() ;
        Map<String, Schema.SObjectField> fields = r.fields.getMap() ;

        set<String> fieldSet = new set<String>();
        for (Schema.SObjectField sfield : fields.Values()) {
            fieldSet.add(sfield.getDescribe().getname());
        }
        return fieldSet;
    }

    /**
     * @param scope List of Contacts
     * @author David Wiklund
     * @date 02-02-24
     * @description Check if there exists connected cases/contracts and adds subset of info from contact
     *              and then setting contact to primary contact on account
     */
    public static void contactBackupAndLookupReroutingOnRelatedContractsAndCases(List<SObject> scope) {
        // Create Map
        String title = 'Original kontakt slettet. Gemt information: ';
        Map<Id, Contact> contactMap = new Map<Id, Contact>();
        for (SObject so : scope) {
            contactMap.put(so.Id, (Contact) so);
        }
        // Check Cases
        List<SObject> upsertRecords = new List<SObject>();
        for (Case c : [SELECT Id, AccountId, Account.Primary_Contact_For_The_Account__c, ContactId, Contact.Name, Contact.Role__c, Contact.Email, Contact.Phone, Contact.MobilePhone FROM Case WHERE ContactId IN :contactMap.keySet() WITH SECURITY_ENFORCED ]) {
            FeedItem post = new FeedItem();
            post.ParentId = c.Id;
            post.Body = title+'\n';
            post.Body += createBodyString(c.Contact.Name, C.Contact.Role__c, C.Contact.Phone, C.Contact.MobilePhone, C.Contact.Email, false);
            upsertRecords.add(post);
            if (c?.Account?.Primary_Contact_For_The_Account__c == null || c.ContactId == c.Account.Primary_Contact_For_The_Account__c) {
                c.ContactId = null;
            }
            else {
                c.ContactId = c.Account.Primary_Contact_For_The_Account__c;
            }
            upsertRecords.add(c);
        }
        // Check Contracts
        Map<Id, ContentNote> insertContentNotes = new Map<Id, ContentNote>();
        for (Contract c : [SELECT Id, AccountId, Account.Primary_Contact_For_The_Account__c, CustomerSignedId, CustomerSigned.Name, CustomerSigned.Role__c, CustomerSigned.Phone, CustomerSigned.MobilePhone, CustomerSigned.Email FROM Contract WHERE CustomerSignedId IN :contactMap.keySet() WITH SECURITY_ENFORCED ]) {
            if (c?.Account?.Primary_Contact_For_The_Account__c == null || c.CustomerSignedId == c.Account.Primary_Contact_For_The_Account__c) continue;
            ContentNote cntNote = new ContentNote();
            cntNote.Title = title;
            cntNote.Content = Blob.valueOf(createBodyString(c.CustomerSigned.Name, c.CustomerSigned.Role__c, c.CustomerSigned.Phone, c.CustomerSigned.MobilePhone, c.CustomerSigned.Email, true));
            insertContentNotes.put(c.Id, cntNote);
            c.CustomerSignedId = c.Account.Primary_Contact_For_The_Account__c;
            upsertRecords.add(c);
        }

        insert insertContentNotes.values();

        for (Id parentId : insertContentNotes.keySet()) {
            ContentDocumentLink conDocLink = new ContentDocumentLink();
            conDocLink.ContentDocumentId = insertContentNotes.get(parentId).Id;
            conDocLink.LinkedEntityId = parentId;
            conDocLink.ShareType = 'I';
            upsertRecords.add(conDocLink);
        }

        UtilityController.upsertSObjectRecords(upsertRecords, 'Salesforce GDPR', false);
    }

    /**
     * @param con Contact
     * @param pbreak Boolean
     *
     * @return Body with values from Contact
     * @author David Wiklund, Capgemini
     * @date 01-02-24
     * @description Takes values from contact sent to method and returns body for chatter or note
     */
    public static String createBodyString(String Name, String Role, String Phone, String MobilePhone, String Email, Boolean pbreak) {
        String body = '';
        String lBreak = '\n';
        if (pbreak) {
            body += '<p>';
            lBreak = '</p><p>';
        }
        body += 'Navn: ' + Name + lBreak;
        body += 'Rolle: ' + Role + lBreak;
        if (Phone != null) {
            body += 'Telefonnummer: ' + Phone + lBreak;
        }
        if (MobilePhone != null) {
            body += 'Mobilnummer: ' + MobilePhone + lBreak;
        }
        body += 'E-mail: ' + Email;
        if (pbreak) body += '</p>';
        return body;
    }
}