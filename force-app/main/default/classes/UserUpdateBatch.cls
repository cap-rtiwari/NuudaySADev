/**********************************************************
Author: Bhushan Puri
Date: 19 May 2016
Release: Production Hotfix
Description: This batch class updates the ManagerID of User
**********************************************************/
global class UserUpdateBatch implements Database.Batchable<sObject> {
    /****************************************************
    Author: Bhushan Puri
    Date: 19 May 2016
    Release: Production Hotfix
    Param: BatchableContext
    Return: Query
    Description: This method fetches all users with a MID
    ****************************************************/
    global Database.QueryLocator start(Database.BatchableContext bc) {
        String userExceptionsLabel = System.Label.UserUpdateBatchException;
        Set<String> userExceptions = new Set<String>();

        if (userExceptionsLabel != null) {
            for (String str : userExceptionsLabel.split(',')) {
                userExceptions.add(str);
            }
        }

        String query = 'SELECT ID, MID__c, Manager_MID__c, ManagerID FROM User WHERE MID__c NOT IN :userExceptions AND MID__c != null  ';

        if (Test.isRunningTest()) {
            query += ' ORDER BY CreatedDate DESC LIMIT 200';
        }
        return Database.getQueryLocator(query);
    }
    /*****************************************************
    Author: Bhushan Puri
    Date: 19 May 2016
    Release: Production Hotfix
    Param: BatchableContext, List<User>
    Return: N/A
    Description: This method updates the ManagerID of User
    *****************************************************/
    global void execute(Database.BatchableContext BC, List<User> scope) {
        UserUpdateBatchHandler.updateManagerID(scope);
    }
    /***************************************************************************************
    Author: Bhushan Puri
    Date: 19 May 2016
    Release: Production Hotfix
    Param: BatchableContext
    Return: N/A
    Description: This method would send out an email once the execution of Batch is complete
    ***************************************************************************************/
    global void finish(Database.BatchableContext BC) {
        AsyncApexJob a = [
                SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems,
                        CreatedBy.Email
                FROM AsyncApexJob
                WHERE Id = :BC.getJobId()
        ];
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        //Recipient of email as Stefan Højsholt-Poulsen (TDC)
        String[] toAddresses = new String[]{
                System.Label.UserUpdateBatchNotificationEmail
        };
        mail.setToAddresses(toAddresses);
        //Subject of email
        mail.setSubject('Apex Batch: UserUpdateBatch ' + a.Status);
        //Body of email
        mail.setPlainTextBody('The batch Apex job processed ' + a.TotalJobItems + ' batches with ' + a.NumberOfErrors + ' failures.');
        if (!Test.isRunningTest()) {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[]{
                    mail
            });
        }
    }
}