/*********************************************************************************************************************
* Author    :Frederik Nissen
* Date      :26 April, 2019
* Purpose   :Test class for CloneSingleRecord 
********************************************************************************************************************/
@isTest
public class CloneSingleRecord_test {
	
     @testSetup static void setup() {
        //Create test account
        Account testAccount = new Account(Name = 'tester',Segment_Level2__c = 'KA');
        insert testAccount;
        system.assert(testAccount.id != null);
        
        //create test contact  
        Contact testContact = new Contact(lastName = 'tester', accountId = testAccount.id, email = 'tester@tdc.example.dk', phone = '1' );
        insert testContact; 
        system.assert(testContact.id != null); 
         
        //create test case record 
        Case testCase = new Case(AccountId = testAccount.Id, status = 'new', order_handling_pool2__c = 'CH: WIFI Intelligence', subject = 'CloneSingleRecordTest', description = 'Test Description', Administartive_Task__c = true, ContactId = testContact.id, Tech_contact_same_as_contact__c = true);
        insert testCase;
        system.assert(testCase.id != null);
        system.debug('end of test setup' );   
    }
	//Provide recordId to CloneSingleRecord class. Expected outcome: String containing above defined fields and values     
    @isTest static void testCloneSingleRecord(){
        Case testCase = [Select id from case where subject = 'CloneSingleRecordTest' ];
        system.assert(testCase.id != null);
        string result = CloneSingleRecord.CloneSingleRecord(testCase.id);
     
        //verify returned string contains data all
        system.assert(result != null);
        system.assert(result.length() > 0);
        //Checks if string contains the data from test setup
        system.assert(result.contains(' "Original_Pool__c" : "CH: WIFI Intelligence",'));
        system.assert(result.contains(' "Status" : "New",'));
        system.assert(result.contains(' "Subject" : "CloneSingleRecordTest",'));
        system.assert(result.contains(' "Description" : "Test Description",'));
        system.assert(result.contains(' "Administartive_Task__c" : true,'));
        system.debug('end of testCloneSingleRecord' );  
    }
    
}