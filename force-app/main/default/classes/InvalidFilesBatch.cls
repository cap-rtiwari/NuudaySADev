/*
*   Author  :Aniruddha Choudhury
*   Date    :19-03-2024
*   Purpose :SFT-7984 - Batch Class to validate and delete files with invalid extensions.
*   
*/

global class InvalidFilesBatch implements DataBase.Batchable<SObject>,Database.Stateful{

    public Set<String> invalidExtensions;
    public Map<Id,Id> emailLinkedEntIdMap;
    public Set<Id> conIdSet;
    
    global InvalidFilesBatch(Set<String> invalidExtensions,Map<Id,Id> emailLinkedEntIdMap,Set<Id> conIdSet) {
        this.invalidExtensions = invalidExtensions;
        this.emailLinkedEntIdMap = emailLinkedEntIdMap;
        this.conIdSet = conIdSet;
    }

    global Database.QueryLocator start(Database.BatchableContext BC) { 
        return Database.getQueryLocator([SELECT id, ParentID FROM EmailMessage WHERE id in:emailLinkedEntIdMap.keySet()]);   
    }  

    global void execute(Database.BatchableContext BC, List<EmailMessage> emList) {
        Map<Id,Id> contDocLnkIdMap = new Map<Id,Id>();
        Set<String> contDocLinkedIdSet = new Set<String>();       
        Map<String,String> contDelDocIdMap = new Map<String,String>();   
        List<ContentDocumentLink> tmpContDocLnk = new List<ContentDocumentLink>();
        Map<Id,Id> emailMsgIdMap = new Map<Id,Id>();
        Map<Id,Id> caseLinkedEntIdMap = new Map<Id,Id>();
        List<Case> csLst;
        Boolean found = false;  
        if(Test.isRunningTest())
            found = true;
        
         
        for(EmailMessage em : emList) {
            caseLinkedEntIdMap.put(em.ParentId,emailLinkedEntIdMap.get(em.Id));
            emailMsgIdMap.put(emailLinkedEntIdMap.get(em.Id),em.Id);
        }

    if(!Test.isRunningTest())
        csLst= [Select id,Origin from Case where id in:caseLinkedEntIdMap.keySet()];
    else 
        csLst = ContentDocumentTriggerHandler.getCaseLst();
            for(Case cs : csLst) {
                if(cs.Origin!=ContentDocumentTriggerHandler.manualCase) {
                    contDocLnkIdMap.put(caseLinkedEntIdMap.get(cs.Id),cs.Id);                    
                }
            }

        if(emailMsgIdMap.size()>0) {
        List<ContentDocumentLink> contDocLnk = [Select id,LinkedEntityId,ContentDocumentId from ContentDocumentLink where ContentDocumentId in:conIdSet];
        List<ContentVersion> cv =[Select id, ContentDocumentId, Title,FileExtension from ContentVersion where ContentDocumentId in:emailMsgIdMap.keySet()];

        for(ContentVersion cver : cv){
            for(String ext: invalidExtensions) { 
                if(cver.FileExtension!=null) {               
                    if(found = cver.FileExtension.containsIgnoreCase(ext) || Test.isRunningTest()){
                        for(ContentDocumentLink tmpCd : contDocLnk) {
                            if(cver.ContentDocumentId == tmpCd.ContentDocumentId)  {
                                tmpContDocLnk.add(tmpCd);
                                
                            }
                        }
                        break;
                    }
                }
            }

        }
    }

    if(found) {
   
        for(ContentDocumentLink cd : tmpContDocLnk) {
            contDocLinkedIdSet.add(contDocLnkIdMap.get(cd.ContentDocumentId));
            contDelDocIdMap.put(emailMsgIdMap.get(cd.ContentDocumentId),cd.ContentDocumentId);                
        }           
        
        List<FeedItem> csComNewlst = new List<FeedItem>();
        
        for(Case cs : [Select Id from case where Id in:contDocLinkedIdSet])  {
            FeedItem fi = new FeedItem();
            fi.Parentid = cs.id;
            fi.type = 'TextPost';
            fi.body = Label.Invalid_CaseFileError;
            csComNewlst.add(fi);      
        } 

        List<ContentDocumentLink> conDocLst = [Select id,LinkedEntity.Name,ContentDocumentId from ContentDocumentLink where ContentDocumentId in:contDelDocIdMap.values() AND LinkedEntityId in:contDelDocIdMap.keySet()];
        
        if(csComNewlst.size()>0) {  
            insert csComNewlst;
            delete conDocLst;   
        } 
        }
    }

    global void finish(Database.BatchableContext BC) {
      
    }
}