/*
    @author TDC-Carsten Stage, Srinath Vallab(Accenture)
    Date    30/1/2019
    Purpose This class serves as a framework to record email message when ever an email alert is executed from the process builder. 
            This code is tested to work for Contact and case objects. However, with slight modifications, can be used for other objects as well.
            Any merge fields( of the given object only) available in the email template will be replaced with actual value.
            From address can be sent while calling the apex method in the process builder.
            Queries fields that are available in the template and uses them in the merging process.
    Limitations:
            Only merge fields of the given object are merged. Meaning parent field if available in the template will be ignored.
            Only tested with case and contact object as we don't know which field will be used to send email! 

*/
public class EmailUtil {
    //Below class serves as paramters from the process builder
    public class EmailParameter {
        @InvocableVariable(required=true label='Record Id' description='Populate the record Id using field reference.')
        public Id recordId;
        @InvocableVariable(required=true label='Email Template Developer Name' description='Populate the developername of the email template to be used.')
        public String emailTemplateDeveloperName;
        @InvocableVariable(required=true label='From Email Address' description='Populate the email id of the from address to be used. However, From Name is defaulted to TDC Erhverv')
        public String fromEmailAddress;
        //Use api name of the field to use
        @InvocableVariable(required=false label='To Email Address' description='Populate this field when any email field should be used to send the email. Use api name of the field(only of current object. And not of parent object) ')
        public String toEmailAddress;
    }

    //public static map<String, Schema.DisplayType> fieldTypeMap;
    //set to store field api names which are available in a given object. This is to avoid unknown fields in the template.
    public static set<String> availableFieldSet;

    //Method called from process builder. Takes parameters used to send email. Code is bulkified to handle multiple records.
    @InvocableMethod(label='Log Email' description='Sends email based on the configuration details.')
    public static void logEmailEntry(EmailParameter[] emailParameters) {
        try {
            if (emailParameters == null || emailParameters.isEmpty()) {
                throw new EmailLoggingException('emailParameters null or empty');
            }
            system.debug('emailParameters in ccclass EmailUtil: ' + emailParameters);
            String emailTemplateDeveloperName = emailParameters[0].emailTemplateDeveloperName;
            String fromEmailAddress = emailParameters[0].fromEmailAddress;
            String toEmailAddress = emailParameters[0].toEmailAddress;
            String objectName = (emailParameters[0].recordId).getSObjectType().getDescribe().getName();
            system.debug('emailTemplateDeveloperName:::' + emailTemplateDeveloperName);
            system.debug('objectName:::' + objectName);

            //Preparing a set of record ids which are used to query later.
            set<Id> recordIdSet = new set<Id>();
            for (EmailParameter eParam : emailParameters) {
                if (eParam.recordId == null || eParam.emailTemplateDeveloperName == null) {
                    throw new EmailLoggingException('recordId or emailTemplateDeveloperName is null');
                }
                recordIdSet.add(eParam.recordId);
            }
            //Exceptions are thrown as record is important to execute the logic.
            if (recordIdSet == null || recordIdSet.isEmpty()) {
                throw new EmailLoggingException('recordIdSet null or empty');
            }
            //Querying the template whose developer name is sent in the process builder.
            List<EmailTemplate> lstEmailTemplates = [
                    SELECT Id, HtmlValue, Subject, body
                    FROM EmailTemplate
                    WHERE DeveloperName = :emailTemplateDeveloperName
                    LIMIT 1
            ];
            EmailTemplate emailTemplate;
            if (lstEmailTemplates != null && !lstEmailTemplates.isEmpty()) {
                emailTemplate = lstEmailTemplates[0];
            }
            else {
                throw new EmailLoggingException('Email Template not found');
            }

            if (emailTemplate.HtmlValue == null && emailTemplate.body == null) {
                throw new EmailLoggingException('HtmlValue and Text body is null');
            }
            //Getting all field references available in the template body and subject
            set<String> tokens = getTokens(emailTemplate, objectName);
            //Add toEmailAddress to tokens
            if (toEmailAddress != null && toEmailAddress != '') {
                tokens.add(toEmailAddress);
            }

            //Getting the records' data of the corresponding objectName and record ids related
            list<sObject> recList = getsObjectData(tokens, objectName, recordIdSet);

            //Merging the merge fields in the template and uses the updated template string to insert EmailMessage record (Also, emailMessageRelation)
            insertEmailMessages(emailTemplate, fromEmailAddress, toEmailAddress, tokens, objectName, recList);

        } catch (Exception e) {
            //On exception occurance, process transaction record is created so that developer can check the logs.
            ProcessTransaction__c pt = UtilityController.createProcessTransactionRecord('Other', e.getMessage() + '\nLine number:' + e.getlineNumber(), 'Error', null);
            insert pt;
        }
    }

    //Method to get the set of merge fields available in the given template.
    public static set<String> getTokens(EmailTemplate emailTemplate, String objectName) {
        //String having template body and subject
        String templateString_and_subject ;
        System.debug('EmailTemplate: '+emailTemplate);
        if (emailTemplate.HtmlValue != null) {
            templateString_and_subject = emailTemplate.htmlValue;
        }
        else if (emailTemplate.body != null) {
            templateString_and_subject = emailTemplate.body;
        }
        templateString_and_subject += emailTemplate.subject;
        system.debug('templateString_and_subject::::' + templateString_and_subject);
        //Regular expression is used here which extracts the text between '{!' and '}'
        Pattern regex = Pattern.compile('\\{!([^}]*)\\}');
        Matcher regexMatcher = regex.matcher(templateString_and_subject);

        Set<String> tokens = new Set<String>();
        //Fetch the fields available in the given object
        availableFieldSet = getAvailableFieldsOfObject(objectName);
        while (regexMatcher.find()) {
            String dirtyVariable = regexMatcher.group();
            /* Extract curly braces and exclamation marks*/
            String variable = dirtyVariable.substring(2, dirtyVariable.length() - 1);
            //To avoid issues with case sensitivity of replace method
            variable = variable.toLowerCase();
            system.debug('variable:::' + variable);
            system.debug('objectName:::' + objectName);

            if (variable.startsWithIgnoreCase(objectName + '.')) {
                system.debug('in...');
                String tempToken = variable.removeStartIgnoreCase(objectName + '.');
                //Adding the token only when the field is available in the given object. this avoids unknown field names.
                if (availableFieldSet.contains(tempToken.toLowerCase())) {
                    tokens.add(temptoken);
                }
            }
        }
        system.debug('tokens::::' + tokens);

        Pattern regexLex = Pattern.compile('\\{\\{\\{([^}]*)}}}');
        System.debug('RegexLex: '+regexLex);
        Matcher regexMatcherLex = regexLex.matcher(templateString_and_subject);

        // Set<String> tokens = new Set<String>();
        //Fetch the fields available in the given object
        //availableFieldSet = getAvailableFieldsOfObject(objectName);
        while (regexMatcherLex.find()) {
            String dirtyVariableLex = regexMatcherLex.group();
            system.debug('dirtyVariableLex1' + dirtyVariableLex);
            /* Extract curly braces and exclamation marks*/
            String variableLex = dirtyVariableLex.substring(3, dirtyVariableLex.length() - 3);
            system.debug('dirtyVariableLexAfterSubstring: ' + variableLex);
            //To avoid issues with case sensitivity of replace method
            variableLex = variableLex.toLowerCase();
            system.debug('variableLex:::' + variableLex);
            system.debug('objectName:::' + objectName);

            if (variableLex.startsWithIgnoreCase(objectName + '.')) {
                system.debug('in, step 2...');
                String tempToken = variableLex.removeStartIgnoreCase(objectName + '.');
                //Adding the token only when the field is available in the given object. this avoids unknown field names.
                if (availableFieldSet.contains(tempToken.toLowerCase())) {
                    tokens.add(temptoken);
                }
            }
        }
        system.debug('tokens step 2::::' + tokens);
        return tokens;
    }

    private static String getValue(SObject o, String fieldName) {
        return (o.get(fieldName) != null) ? String.valueOf(o.get(fieldName)) : '';
        //Below is a try to fix day light saving. But unfortunately, we would not be able to fix timezone but not daylight saving in the given timezone.
        /*system.debug('o.get(fieldName)::::'+o.get(fieldName));
        system.debug('fieldTypeMap.get(fieldName):::'+fieldTypeMap.get(fieldName));
        if(o.get(fieldName) != null){
            if(fieldTypeMap.get(fieldName) ==Schema.DisplayType.DateTime){
                system.debug('UserInfo.getTimezone()::::'+UserInfo.getTimezone());
                Integer offset = UserInfo.getTimezone().getOffset((DateTime)o.get(fieldName));
                Datetime dt = (Datetime)o.get(fieldName);
                return String.valueOf(dt.addSeconds(offset/1000));
                
            }else{
                return String.valueOf(o.get(fieldName)); 
            }
        }else{return '';} 
        */
    }

    //Method to get data from the given object(objectName) containing fields(tokens) of record ids(recordIdSet)
    public static list<SObject> getsObjectData(set<String> tokens, String objectName, set<Id> recordIdSet) {
        //There is no field named ownerfullname in the object, but will available in template to select. This is handled in special way below
        tokens.remove('ownerfullname');
        //As there is no need to handle thread id of the email message to store.
        tokens.remove('thread_id');
        //Building  dynamic query
        String qry = 'Select Owner.Name,';
        for (String s : tokens) {
            //Avoiding fields like id, recordTypeId,suppliedEmail,contactId as these are added based on condition
            if (!s.equalsIgnoreCase('id') && !s.equalsIgnoreCase('recordTypeId') && !s.equalsIgnoreCase('suppliedEmail') && !s.equalsIgnoreCase('contactId')) {
                qry += s + ',';
            }
        }
        if (objectName.equalsIgnoreCase('case')) {
            qry += 'suppliedEmail,';
        }
        if (objectName.equalsIgnoreCase('case')) {
            qry += 'contactId,';
        }
        qry += 'id,recordTypeId';
        //remove last ","
        //qry = qry.removeEnd(',');
        system.debug('qry::finallll:' + qry);

        //Do the query
        list<SObject> recList = Database.query(qry + ' FROM ' + objectName + ' WHERE ID = :recordIdSet');
        return recList;
    }

    //Method to merge the fields in the template and insert the EmailMessage records
    public static void insertEmailMessages(EmailTemplate emailTemplate,
            String fromEmailAddress,
            String toEmailAddress,
            Set<String> tokens,
            String objectName,
            list<sObject> recList) {
        String templateString ;
        if (emailTemplate.HtmlValue != null) {
            templateString = emailTemplate.htmlValue;
            templateString = templateString.remove(']]>');
            templateString = templateString.remove('<![CDATA[');
        }
        else if (emailTemplate.body != null) {
            templateString = emailTemplate.body;
        }
        system.debug('templateString::::' + templateString);
        //Replace Thread Id Classic Email Templates
        if (templateString.containsIgnoreCase('{!Case.Thread_Id}')) {
            templateString = templateString.replaceAll('(?i)\\{!Case[.]{1}Thread_Id\\}', '');
        }
        //Replace Thread Id LEX Email Templates 
        else if (templateString.containsIgnoreCase('{{{Case.Thread_Id}}}')) {
            templateString = templateString.replaceAll('(?i)\\{\\{\\{Case[.]{1}Thread_Id}}}', '');
        }
        List<EmailMessage> newEmailMessages = new List<EmailMessage>();
        List<EmailMessageRelation> newEmailMessageRelations = new List<EmailMessageRelation>();
        //To address or To Ids is handled specially for customer care. For other record types, toEmailAddress parameter will be used 
        Id CustomerCareRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        //fieldTypeMap = getFieldTypeMap(objectName);
        //system.debug('fieldTypeMap:::'+fieldTypeMap);
        String[] toIdsArray = new String[]{
        };

        for (sObject record : recList) {
            String emailTemplateBody = templateString;
            String subjectStr = emailTemplate.subject;
            EmailMessage emailMessage = new EmailMessage();
            emailMessage.status = '3'; // email was sent
            emailMessage.fromAddress = fromEmailAddress;
            emailMessage.fromName = Label.Erhverv_Default_Email_Sender_Name;        // TDC Erhverv
            emailMessage.createdDate = system.now();

            String[] toAddress = new String[]{
            };

            if (objectName.equalsIgnoreCase('case') && record.get('recordTypeId') == CustomerCareRecordTypeId) {
                if (record.get('suppliedEmail') != null) {
                    toAddress.add((String) record.get('suppliedEmail'));
                }
                else if (record.get('contactId') != null) {
                    toIdsArray.add((Id) record.get('contactId'));
                    system.debug('toIds:::' + toIdsArray);
                }
                emailMessage.ParentId = (Id) record.get('Id');
                //Merging owner name in the template body
                Case c = (case) record;
                system.debug('merging :::::' + c.owner.name);
                if (c.owner.name != null) {
                    //replace for Classic Email Templates
                    emailTemplateBody = emailTemplateBody.replaceAll('(?i)\\{!case[.]{1}OwnerFullName\\}', c.owner.name);
                    //replace for LEX Email Templates
                    emailTemplateBody = emailTemplateBody.replaceAll('(?i)\\{\\{\\{case[.]{1}OwnerFullName}}}', c.owner.name);
                }
                else {
                    //replace for Classic Email Templates
                    emailTemplateBody = emailTemplateBody.replaceAll('(?i)\\{!case[.]{1}OwnerFullName\\}', '');
                    //replace for LEX Email Templates
                    emailTemplateBody = emailTemplateBody.replaceAll('(?i)\\{\\{\\{case[.]{1}OwnerFullName}}}', '');
                }
            }
            else if (objectName.equalsIgnoreCase('contact')) {
                toIdsArray.add((String) record.get('Id'));
                system.debug('toIds:::' + toIdsArray);
            }
            else if (toEmailAddress != null && toEmailAddress != '') {
                system.debug('record::;' + record);
                system.debug('record::;' + record.get(toEmailAddress));
                //Adding toEmailAddress to to addresses list for other objects
                toAddress.add((String) record.get(toEmailAddress));
                //emailMessage.ParentId = (Id)record.get('Id');
            }
            //Throwing exception if both toAddress and toIds are empty
            if (toAddress.isEmpty() && toIdsArray.isEmpty()) {
                throw new EmailLoggingException('Both ToIds and To Address fields are not available.');
            }

            emailMessage.toAddress = String.join(toAddress, ';');

            //Replacing the merge fields in the template body and subject
            for (String s : tokens) {
                //replace for Classic Email Templates
                emailTemplateBody = emailTemplateBody.replaceAll('(?i)\\{!' + objectName + '[.]{1}' + s + '\\}', getValue(record, s));
                subjectStr = subjectStr.replaceAll('(?i)\\{!' + objectName + '[.]{1}' + s + '\\}', getValue(record, s));
                //replace for LEX Email Templates
                emailTemplateBody = emailTemplateBody.replaceAll('(?i)\\{\\{\\{' + objectName + '[.]{1}' + s + '}}}', getValue(record, s));
                subjectStr = subjectStr.replaceAll('(?i)\\{\\{\\{' + objectName + '[.]{1}' + s + '}}}', getValue(record, s));
            }
            emailMessage.htmlBody = emailTemplateBody;
            emailMessage.subject = subjectStr;
            newEmailMessages.add(emailMessage);
        }
        Database.SaveResult[] srList = Database.insert(newEmailMessages);
        //If toIds are available, we need to create the EmailMessageRelation record to link the email message record to corresponding contact

        for (EmailMessage emailMessage : newEmailMessages) {
            // Fix SFT-3517. As per salesforce the EmailMessage.toIds is redundant. So we are using string array instead which holds the contactid
            if (toIdsArray != null && !toIdsArray.isEmpty()) {
                for (String toId : toIdsArray) {
                    EmailMessageRelation emrReceiver = new EmailMessageRelation();
                    emrReceiver.emailMessageId = EmailMessage.Id;
                    emrReceiver.relationId = toId; // user id of the receiver
                    emrReceiver.relationType = 'ToAddress';
                    newEmailMessageRelations.add(emrReceiver);
                }
            }
        }
        insert newEmailMessageRelations;
        system.debug('newEmailMessageRelations:::' + newEmailMessageRelations);
    }
    /*public static map<String, Schema.DisplayType> getFieldTypeMap(String objectName){
         if(fieldTypeMap!=null){return fieldTypeMap;}
         fieldTypeMap = new map<String, Schema.DisplayType>();
         system.debug('objectName:::'+objectName);
         Map<String, Schema.SObjectType> schemaMap = Schema.getGlobalDescribe();
         system.debug('schemaMap:::'+schemaMap);
         Schema.SObjectType objectSchema = schemaMap.get(objectName);
         system.debug('objectSchema:::'+objectSchema);
         Map<String, Schema.SObjectField> fieldMap = objectSchema.getDescribe().fields.getMap();
         system.debug('fieldMap:::'+fieldMap);
         //Map<String, Schema.DisplayType> fieldTypeMap = new Map<String, Schema.DisplayType>();
         for (String fieldName: fieldMap.keySet()) {
             fieldTypeMap.put(fieldName,fieldMap.get(fieldName).getDescribe().getType());
         }
         system.debug('fieldTypeMap:::'+fieldTypeMap);
         return fieldTypeMap;
     }*/

    //Method to create set of all field developer names available in a given object
    public static set<String> getAvailableFieldsOfObject(String objectName) {
        if (availableFieldSet != null) {
            return availableFieldSet;
        }
        availableFieldSet = new set<String>();
        system.debug('objectName:::' + objectName);
        Map<String, Schema.SObjectType> schemaMap = Schema.getGlobalDescribe();
        system.debug('schemaMap:::' + schemaMap);
        Schema.SObjectType objectSchema = schemaMap.get(objectName);
        system.debug('objectSchema:::' + objectSchema);
        for (String tempFieldName : objectSchema.getDescribe().fields.getMap().keyset()) {
            availableFieldSet.add(tempFieldName.toLowerCase());
        }
        return availableFieldSet;
    }
    //Exception class. This class is used to throw the exception in the actual code.
    private class EmailLoggingException extends Exception {
    }
}