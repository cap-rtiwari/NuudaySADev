/**********************************************************
Author: Accenture
Date: 24 Oct 2017
Description:This is a batch class which unticks the ContactPaymentTerms field on Account 
**********************************************************/
global class BatchBlacklisted implements Database.Batchable<sObject> {
    //String myDate = Datetime.now().format('yyyyMMdd');
    //Param: BatchableContext
    global Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT ID,Contact_Payment_Terms__c FROM Account where Contact_Payment_Terms__c = true';
        return Database.getQueryLocator(query);
    }
    // Param: BatchableContext execute method
    global void execute(Database.BatchableContext BC, List<Account> scope) {
        List<Account> unblacklistedList = new List<Account>();
        for (Account a : scope) {
            a.Contact_Payment_Terms__c = false;
            unblacklistedList.add(a);
        }
        update unblacklistedList;
    }
    global void finish(Database.BatchableContext BC) {
        AsyncApexJob a = [SELECT Id, Status, NumberOfErrors, ExtendedStatus, JobItemsProcessed, TotalJobItems, CompletedDate, CreatedBy.Email FROM AsyncApexJob WHERE Id = :BC.getJobId()];
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[]{
                System.Label.BatchBlacklistedNotificationEmail
        };
        mail.setToAddresses(toAddresses);
        //Subject of email
        mail.setSubject('Apex Batch: BlacklistedBatchProcess' + a.Status);
        //Body of email
        mail.setPlainTextBody('The batch Apex job processed ' + a.TotalJobItems + ' batches with ' + a.NumberOfErrors + ' failures.');
        //Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        if (!Test.isRunningTest()) {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[]{
                    mail
            });
        }
    }
}