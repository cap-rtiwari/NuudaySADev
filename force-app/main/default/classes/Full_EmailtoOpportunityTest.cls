@istest
public with sharing class Full_EmailtoOpportunityTest {
    public Full_EmailtoOpportunityTest() {

    }
    @IsTest
    static void methodName(){
        User u=[Select id from User where id=:UserInfo.getuserId()];
        Test.startTest();
        System.runAs(u){
            Messaging.InboundEmail email = new Messaging.InboundEmail() ;
            Messaging.InboundEnvelope env    = new Messaging.InboundEnvelope();
            // add ref_:00D3N0000002XXG.0063N00000EkfSO:_ref to the email. plain text by fetching the org Id and Opty Id.
            List<Opportunity> OptyList=TestDataUtil.createNewOpportunity(1);
            insert OptyList;
            String orgId=String.valueOf(UserInfo.getOrganizationId()).substring(0,15);
            String optyId=String.valueOf(OptyList[0].Id).substring(0,15);
            String body='ref_:'+orgId+'.'+optyId+':_ref';
            system.debug('body'+body);
            email.plainTextBody=body;
            
            List<Messaging.InboundEmail.BinaryAttachment> attList=new List<Messaging.InboundEmail.BinaryAttachment>();
            Messaging.InboundEmail.BinaryAttachment att=new Messaging.InboundEmail.BinaryAttachment();
            att.body=Blob.valueOf('testbody');
            att.filename='testfilename';
            attList.add(att);

            List<Messaging.InboundEmail.TextAttachment> attTextList=new List<Messaging.InboundEmail.TextAttachment>();
            Messaging.InboundEmail.TextAttachment attText=new Messaging.InboundEmail.TextAttachment();
            attText.body='testbody';
            attText.filename='testfilename';
            attTextList.add(attText);
            email.TextAttachments=attTextList;
            //email.binaryAttachments.fileName='testFile1';
            //addAttachmentToParent(OptyList[0].Id);
            Full_EmailToOpportunity obj= new Full_EmailToOpportunity();
            obj.handleInboundEmail(email, env );
        }
        Test.stopTest();
        
    }

        /**
         * Create a testing attachment for the opportunity
         */
        private static void addAttachmentToParent(Id parentId) {
            Blob b = Blob.valueOf('Test Data');
            
            Attachment attachment = new Attachment();
            attachment.ParentId = parentId;
            attachment.Name = 'Test Attachment for Parent';
            attachment.Body = b;
            
            insert attachment;
        }
}