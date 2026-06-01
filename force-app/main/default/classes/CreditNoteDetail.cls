public class CreditNoteDetail{
    
    public Id recId{get;set;}
    public transient string fileName{get;set;}
    public transient Blob fileBody{get;set;}
    public transient static Boolean isUploadSectionShown{get;set;}
    
    public CreditNoteDetail(ApexPages.StandardController ctlr){
        recId = ctlr.getRecord().Id;
    }  
    
    public PageReference uploadFile(){
        ContentDocumentLink cdl = new ContentDocumentLink();
        if(fileBody != null && fileName != null){
            
            ContentVersion cv = new ContentVersion();
            cv.ContentLocation = Dictionary.CONTENT_VERSION_CONTENTLOCATION_SALESFORCE;
            cv.VersionData = fileBody;
            cv.Title = fileName;
            cv.PathOnClient = fileName;
            
            try {
                insert cv;
                ContentVersion cvnew = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id=:cv.Id];
                
                cdl.ContentDocumentId = cvnew.ContentDocumentId;
                cdl.LinkedEntityId = recId;
                cdl.ShareType = Dictionary.CONTENT_DOCUMENT_LINK_SHARETYPE_INFERRED;
                insert cdl;
                
            } catch(DMLException e){
                ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR,System.Label.Err_Attachment_Contract)); 
                return null;
            }
            
            PageReference pr = new PageReference('/' + cdl);

            pr.setRedirect(true);
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.INFO,System.Label.Success_Attached_with_Success));
            isUploadSectionShown = true;
        }
        
        return null;    
    }
}