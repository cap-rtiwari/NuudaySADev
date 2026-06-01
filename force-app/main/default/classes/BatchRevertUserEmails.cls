/**********************************************************
Author: Accenture
Date: 01 Aug 2017
Description: This batch class updates the user records with '@example.com' with null and '=' symbol with '@' post the sandbox refresh.
**********************************************************/
public with sharing class BatchRevertUserEmails implements Database.Batchable<SObject> {
    /****************************************************
    Author: Accenture
    Date: 01 Aug 2017
    Param: BatchableContext
    Return: Query
    Description: This method fetches all users containing example.com in the email address
    ****************************************************/
    public Database.QueryLocator start( Database.BatchableContext context ) {
    String profileid = '00e24000000qUMU';
     String query = 'SELECT id, email FROM User WHERE ProfileId = :profileid and isActive = true';
     System.debug('QUERY' +query);
     if(Test.isRunningTest()) {
            query += ' ORDER BY CreatedDate DESC LIMIT 200';
        }
        return Database.getQueryLocator(query);
    }
    /*****************************************************
    Author: Accenture
    Date: 01 Aug 2017
    Param: BatchableContext, List<User>
    Return: N/A
    Description: This method updates the email addresses of users
    *****************************************************/
    public void execute( Database.BatchableContext context, List<User> users ) {
        for ( User u : users ) {
            u.email = u.email.replace('.invalid', '');
        }
        update users;
    }
    /***************************************************************************************
    Author: Accenture
    Date: 01 Aug 2017
    Param: BatchableContext
    Return: N/A
    Description: This method would send out an email once the execution of Batch is complete. Currently no notifications.
    ***************************************************************************************/
    public void finish( Database.BatchableContext context ) {
    }
}