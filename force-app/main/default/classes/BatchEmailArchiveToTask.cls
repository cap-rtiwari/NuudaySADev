/*********************************************************************************************
* Author     : Chaitali Mistry
* Date       : 24 June, 2025
* Purpose    : NPSW-17230 - SFT-8530, SFT-8707 Batch class to archive old EmailMessages into Task records and reassign attachments.
 *                 Emails are archived based on a retention period defined in a custom label.
* Test Class : BatchEmailArchiveToTaskTest

* Modification Logs : Sep 25 - Bug fix
Feb 20 - Update for User Owner of Archived Email Tasks
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       -----------------
*****************************************************************************************/
 
public class BatchEmailArchiveToTask implements Database.Batchable<SObject> {

     /*
     * Start method to define the scope of the batch.
     */
     
        private Map<String, Id> queueNameToId;

    public BatchEmailArchiveToTask() {
        loadQueues();
    }

    private void loadQueues() {
        queueNameToId = new Map<String, Id>();

        for (Group g : [
            SELECT Id, DeveloperName
            FROM Group
            WHERE Type = 'Queue'
        ]) {
            queueNameToId.put(g.DeveloperName, g.Id);
        }
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        Integer daysBack = Integer.valueOf(Label.EmailMessageRetentionDays);
        Date targetDate = Date.today().addDays(-daysBack);
        System.debug(LoggingLevel.INFO, 'Target Date for Email Archival: ' + targetDate);

        String query = 'SELECT Id, Subject, HTMLBody, TextBody, CreatedDate, FromAddress, ToAddress, CcAddress, BccAddress, ParentId,Parent.Secret_Case__c, HasAttachment ' +
                       'FROM EmailMessage ' +
                       'WHERE CreatedDate < :targetDate ' +
                       'AND ParentId IN (SELECT Id FROM Case)';

        return Database.getQueryLocator(query);
    }

    /**
     * Execute method processes each batch of EmailMessages.
     */
    public void execute(Database.BatchableContext bc, List<EmailMessage> oldEmails) {
        if (oldEmails.isEmpty()) {
            return;
        }
        
        

        List<Task> tasksToInsert = new List<Task>();
        Map<Id, Task> emailToTaskMap = new Map<Id, Task>();
        Map<Id, Id> emailToCaseMap = new Map<Id, Id>();
        List<EmailMessage> successfullyConvertedEmails = new List<EmailMessage>();

        for (EmailMessage email : oldEmails) {
            
            //Case relatedCase = caseMap.get(email.ParentId);
            Task task = createTaskFromEmail(email);

            //Task task = createTaskFromEmail(email);
            tasksToInsert.add(task);

            if (email.HasAttachment || Test.isRunningTest()) {
                emailToTaskMap.put(email.Id, task);
                emailToCaseMap.put(email.Id, email.ParentId);
            }
        }

        insertTasksAndUpdateMap(tasksToInsert, oldEmails, emailToTaskMap,successfullyConvertedEmails);

        handleContentDocumentLinks(emailToTaskMap, emailToCaseMap);
        
        if(!successfullyConvertedEmails.isEmpty()){
        deleteOldEmails(successfullyConvertedEmails);
        }
    }

    /**
     * Finish method logs completion.
     */
    public void finish(Database.BatchableContext bc) {
        System.debug(LoggingLevel.INFO, 'Email archiving process completed successfully.');
    }

    // ----------------- Helper Methods -----------------

    private Task createTaskFromEmail(EmailMessage email) {
        String subject = String.isNotBlank(email.Subject) ?
                         (email.Subject.length() > 255 ? email.Subject.substring(0, 255) : email.Subject) :
                         'Archived Email';

        String toAddress = email.ToAddress != null ? email.ToAddress : '';
        String fromAddress = email.FromAddress != null ? email.FromAddress : '';
        String emailBody = EmailMessagetoTaskHelper.convertHtmlToPlainText(email.HTMLBody);

        String description = 'Subject: ' + subject + '\n' +
                             'To Address: ' + toAddress + '\n' +
                             'From Address: ' + fromAddress + '\n' +
                             'Email Body:\n' + emailBody;
        
        // Truncate to 32,000 characters max
         if (description.length() > 32000) {
            description = description.substring(0, 32000);
         }
         
         Id ownerId;

        if (email.ParentId!= null) {
        
            if (email.Parent.Secret_Case__c) {
                ownerId = queueNameToId.get('Secret_Account_User_Queue');
            }
            else{
                ownerId = queueNameToId.get('All_Internal_TDC_Users');
            }
         }
        return new Task(
            Type = 'Archived Email',
            Subject = subject,
            Created_Date_Email_Message__c = email.CreatedDate,
            Status = 'Completed',
            Description = description,
            Related_Case__c = email.ParentId,
            OwnerId = ownerId,
            ActivityDate = Date.today()
        );
    }

    private void insertTasksAndUpdateMap(List<Task> tasks, List<EmailMessage> emails, Map<Id, Task> emailToTaskMap, List<EmailMessage> successfullyConvertedEmails) {
        if (tasks.isEmpty()) return;        
        Database.SaveResult[] results = Database.insert(tasks, false);
        for (Integer i = 0; i < results.size(); i++) {
            if (!results[i].isSuccess()) {
                System.debug(LoggingLevel.ERROR, 'Task insert failed: ' + results[i].getErrors()[0].getMessage());
            } else {
                successfullyConvertedEmails.add(emails[i]);
                if (emails[i].HasAttachment) {
                emailToTaskMap.put(emails[i].Id, tasks[i]);
                }
            }
        }
    }

    private void handleContentDocumentLinks(Map<Id, Task> emailToTaskMap, Map<Id, Id> emailToCaseMap) {
        if (emailToTaskMap.isEmpty()) return;

        List<ContentDocumentLink> emailLinks = [
            SELECT Id, ShareType, Visibility, ContentDocumentId, LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :emailToTaskMap.keySet()
        ];

        Set<Id> existingDocIds = new Set<Id>();
        List<ContentDocumentLink> caseLinks = [
            SELECT Id, ShareType, Visibility, ContentDocumentId, LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :emailToCaseMap.values()
        ];

        for (ContentDocumentLink link : caseLinks) {
            if (link.LinkedEntityId.getSObjectType() == Case.SObjectType) {
                existingDocIds.add(link.ContentDocumentId);
            }
        }

        List<ContentDocumentLink> newTaskLinks = new List<ContentDocumentLink>();
        List<ContentDocumentLink> newCaseLinks = new List<ContentDocumentLink>();
        List<ContentDocumentLink> oldLinksToDelete = new List<ContentDocumentLink>();
        Set<Id> linkedDocIds = new Set<Id>();

        for (ContentDocumentLink oldLink : emailLinks) {
            Id docId = oldLink.ContentDocumentId;
            Task task = emailToTaskMap.get(oldLink.LinkedEntityId);
            Id caseId = emailToCaseMap.get(oldLink.LinkedEntityId);

            if (task != null && task.Id!= null) {
                newTaskLinks.add(new ContentDocumentLink(
                    ContentDocumentId = docId,
                    LinkedEntityId = task.Id,
                    ShareType = oldLink.ShareType,
                    Visibility = oldLink.Visibility
                ));
            }

            if (!linkedDocIds.contains(docId) && !existingDocIds.contains(docId) && caseId!= null) {
                newCaseLinks.add(new ContentDocumentLink(
                    ContentDocumentId = docId,
                    LinkedEntityId = caseId,
                    ShareType = oldLink.ShareType,
                    Visibility = oldLink.Visibility
                ));
                linkedDocIds.add(docId);
            }

            oldLinksToDelete.add(oldLink);
        }

        if (!newTaskLinks.isEmpty()) {
            Database.SaveResult[] taskLinkResults = Database.insert(newTaskLinks, false);
            UtilityController.handleExceptionOnInsertRecords(taskLinkResults, 'BatchEmailArchiveToTask - Task Links');
        }

        if (!newCaseLinks.isEmpty()) {
            Database.SaveResult[] caseLinkResults = Database.insert(newCaseLinks, false);
            UtilityController.handleExceptionOnInsertRecords(caseLinkResults, 'BatchEmailArchiveToTask - Case Links');
        }
        
        //Will delete automatically when EmailMessage is deleted
        /*if (!oldLinksToDelete.isEmpty()) {
            Database.DeleteResult[] deleteResults = Database.delete(oldLinksToDelete, false);
            UtilityController.handleExceptionOnRecordDelete(deleteResults, oldLinksToDelete, 'BatchEmailArchiveToTask - Delete Old Links');
        }*/
    }

    private void deleteOldEmails(List<EmailMessage> emails) {
        if (emails.isEmpty()) return;

        Database.DeleteResult[] deleteResults = Database.delete(emails, false);
        UtilityController.handleExceptionOnRecordDelete(deleteResults, emails, 'BatchEmailArchiveToTask - Delete Emails');
    }   

}