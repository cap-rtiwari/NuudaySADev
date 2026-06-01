//MA_UBXBatchClass

/**
* Test class for MA_EmailIntegrationBatch
**/
/**********************************************************************************************************************
* @author Accenture
* @date 04-MAR-2018
* @description - This test class is written for MA_UBXBatchClass
**********************************************************************************************************************/

@isTest
public class MA_UBXBatchClassTest {
    static testmethod void MA_UBXBatchClassTestMethod() {
        //Create Account
        Account acct = new Account();
        acct.name = 'TDCtest';
		acct.Segment_Level2__c = 'KA';
        insert acct;
        system.assert(acct.Id != null);
                    
        Contact ct = new Contact();
        ct.Firstname = 'Test';
        ct.Lastname = 'Contact';
        ct.Email = 'tdc@email.com';
        ct.MobilePhone = '676767';
       // ct.Phone = '123456789';
        ct.AccountId = acct.Id;
        //ct.Relevant_For__c='Sales';
        insert ct;
        system.assert(ct.Id != null);
        
        ProcessTransaction__c rec = new ProcessTransaction__c();
        //rec.Status_Code__c = StatusCode;
        rec.Process__c = 'Salesforce Marketing Automation';
        rec.Request_Details__c = 'https://api6.ibmmarketingcloud.com/XMLAPI';
        Insert rec;
        
        Set<Id> eventids = new Set<Id>();
        List<IBM_UBX__UBX_Email_Activity__c> lstActivities = new List<IBM_UBX__UBX_Email_Activity__c>();
        List<IBM_UBX__UBX_Email_Activity__c> TotatActivities = new List<IBM_UBX__UBX_Email_Activity__c>();
        
        for(Integer i = 0; i < 1; i++) {
            IBM_UBX__UBX_Email_Activity__c emailAct = new IBM_UBX__UBX_Email_Activity__c(
                IBM_UBX__Email__c = 'yusufkarakaya@hotmail.com',
                IBM_UBX__Mailing_Template_ID__c = '2798925',
                Status__c = 'InProgress',
                IBM_UBX__Event_Code__c = 'emailSend',
                IBM_UBX__Message_Name__c = 'TDCE - test template',
                Account_Campaign_Member__c = null,
                IBM_UBX__Contact__c = ct.Id);
            lstActivities.add(emailAct);
        }
               
        for(IBM_UBX__UBX_Email_Activity__c ea : lstActivities) eventids.add(ea.Id);
        
        Test.startTest();            

        Test.setMock(HttpCalloutMock.class, new MA_EmailIntegrationResponseGenerator());
        insert lstActivities;//it will invoke the batch
        Database.executeBatch(new MA_UBXBatchClass(), 100);
        Test.stopTest();
        
    }
    
    static testmethod void testJitterbitEndpoint(){
        List<Attachment>lstAttachments = new List<Attachment>();
        Blob b = Blob.valueOf('"Filename";"ContentType";"CreationDateTime";"Dokument type";"Dokument variant";"Dokument navn";"Dokument kategori";"Dokument detaljer";"STAT DOCREFNO";"Kundenummer";"Kontonummer";"Mobil";"Email";"Ordrenummer";"Lid";"Afsendt dato";"Afsendt";"afsender system";"seq nummer"');
        MA_WCA_Integration__mdt wcaRec = [select id,JitterBit_Endpoint__c from MA_WCA_Integration__mdt ];
        //insert attachments
        for(integer i = 0; i<1; i++){            
            Attachment attachment = new Attachment();
            attachment.Body = blob.valueOf('test');
            attachment.Name = 'test';
            lstAttachments.add(attachment);
        }
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class , new MA_EmailIntegrationResponseGenerator());  
        
        MA_UBXBatchClass.sendZipFile('testZip', wcaRec,b);
        Test.stopTest();  
        
    }
    
}