/*
*    @author Srinath Vallab - Accenture
*    @Date    3/9/2019
*    @Purpose Test class for Full_FilesRelatedListCtrl
*/
@isTest public with sharing class Full_FilesRelatedListCtrlTest {

    static testMethod void testfetchContentDocument(){
        
        List<Full_ContentDocumentWrapper> wraplist= Full_FilesRelatedListCtrl.fetchContentDocument((String)[SELECT id FROM ABSplan_Product__c LIMIT 1].Id);
        system.assertEquals(1,wraplist.size());
    }

    @TestSetup
    static void makeData(){
        List<Account> createAccount = TestDataUtil.createNewAccount(2);
        Insert createAccount;
        
        ABSplan_Product__c ABSP = new ABSplan_Product__c(Account__c = createAccount[0].Id);
        Insert ABSP;

        Blob beforeblob=Blob.valueOf('Unit Test Attachment Body');

        ContentVersion cv = new ContentVersion();
        cv.title = 'test content trigger';      
        cv.PathOnClient ='test';           
        cv.VersionData =beforeblob;          
        insert cv;         

        ContentVersion testContent = [SELECT id, ContentDocumentId FROM ContentVersion where Id = :cv.Id];

		ContentDocumentTriggerHandler.chatterGroupNameSPOC = 'SPOC Chatter Group Test';
        CollaborationGroup spocChatterGroup = new CollaborationGroup(Name = 'SPOC Chatter Group Test',CollaborationType  ='Public');
        insert spocChatterGroup;
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.ShareType= 'I';
        contentlink.LinkedEntityId = ABSP.Id; 
        contentlink.ContentDocumentId=testcontent.ContentDocumentId;
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;
    }
}