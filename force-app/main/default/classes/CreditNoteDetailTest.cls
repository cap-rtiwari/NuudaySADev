@IsTest
private class CreditNoteDetailTest{
    
    @IsTest
    static void CreditNoteDetail_TestUploadFile(){
		// Prepare test data.        
        Account acc = TestDataUtil.createAccount(true);
        Opportunity op = TestDataUtil.createOpportunity(false, acc.Id);
        op.StageName = Dictionary.OPPORTUNITY_STAGENAME_CREDIT_NOTE;
        op.Amount = -7500;
        op.Total_Contract_Value_TCV__c = 0;
		op.Bank_Account_Number__c='12345';
        op.Credit_note_LID_no__c='1234567899876';
        op.ForecastCategoryName='Pipeline';
        op.Credit_Description__c='testing';
        op.Duration__c=36;
        insert op;
        
        PageReference pageRef = Page.CreditReasonDetail;
        Test.setCurrentPageReference(pageRef);
        pageRef.getParameters().put('Id', String.valueOf(op.Id));
        ApexPages.StandardController sc = new ApexPages.StandardController(op);
        CreditNoteDetail vfController = new  CreditNoteDetail(sc);
        vfController.fileName = 'Unit Test Attachment';
        vfController.fileBody = Blob.valueOf('Unit Test Attachment Body');
        
        // Execute.
        Test.startTest();
        vfController.uploadFile();
        Test.stopTest();
        
        // Assert.
        ApexPages.Message[] pageMessages = ApexPages.getMessages();
        Boolean isMessageFound = false;
        
        System.assertNotEquals(0, pageMessages.size());
        
        for(ApexPages.Message message : pageMessages) {
            if(message.getSummary() == System.Label.Success_Attached_with_Success) {
                isMessageFound = true;        
            }
        }
        
        System.assert(isMessageFound);
    }
}