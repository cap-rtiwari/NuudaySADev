/**
* @File Name          : GenerateQuoteDocumentPageCtrl.cls
* @Description        : Controller class to generate quote document by doing a callout to Conga endpoint.
* @Author             : Abhilash P G
**/
public class GenerateQuoteDocumentPageCtrl {
    private String recordId;
    public String selectedLanguage{get;set;}
    public Boolean ShowpageBlockFlag{get;set;}
    public ContentDocumentLink cdl;
    
    public GenerateQuoteDocumentPageCtrl(ApexPages.StandardController controller) {
        recordId = controller.getRecord().Id;
        ShowpageBlockFlag = false;
    }   
    
    public List<SelectOption> getLanguageOptions() {
        
        List<SelectOption> languageOptions = new List<SelectOption>();
        languageOptions.add(new SelectOption('Danish','Danish'));
        languageOptions.add(new SelectOption('English','English'));
        return languageOptions;
        
    }
    
    public PageReference generateDocumentVFPage(){
        String docLanguage = selectedLanguage;
        system.debug('id: '+recordId);
        system.debug('Language: ' + docLanguage);
        List<APXTConga4__Conga_Template__c> extensionTemplate = new List<APXTConga4__Conga_Template__c>();
        List<Quote_document_template__mdt> templateList = new List<Quote_document_template__mdt>();
        
        // Building the conga endpoint to generate the document.
        String CONGA_ENDPOINT = 'https://composer.congamerge.com/composer8/index.html?';
        String sessionId = UserInfo.getSessionId();
        String servUrl = System.Url.getSalesforceBaseUrl().toExternalForm() + '/services/Soap/u/50.0/' + UserInfo.getOrganizationId();
        String endpoint = CONGA_ENDPOINT + 'sessionId=' + sessionId + '&serverUrl=' + EncodingUtil.urlEncode(servUrl, 'UTF-8');
        
        // If the document generation request comes from Contract record page.
        if(Id.valueOf(recordId).getSObjectType().getDescribe().getName() == 'Contract'){
            // get the Contract record info and template information.
        /*    List<Contract> contList = [Select Id,AccountId,Name,Extension_Document_Name__c 
                                       From Contract
                                       Where Id = :recordId];
            extensionTemplate = [Select Id,Name,APXTConga4__Name__c 
                                 From APXTConga4__Conga_Template__c 
                                 Where APXTConga4__Name__c = 'Contract Extension Template' LIMIT 1];
            List<APXTConga4__Conga_Merge_Query__c> congaQuery =[Select Id 
                                                                From APXTConga4__Conga_Merge_Query__c
                                                                Where APXTConga4__Name__c = 'TDCErhvervRabataftale' LIMIT 1];
            String templateId = extensionTemplate[0].Id;
            String contractId = contList[0].Id;    
            String accId = contList[0].AccountId; 
            endpoint += '&id=' + contractId + '&QueryId=[ContractAccountInfo]' + congaQuery[0].Id +'?pv0='+accId+'&expid=12&TemplateId=' + templateId + '&OFN=Extension+Contract-'+ contList[0].Extension_Document_Name__c + '&defaultPDF=1' + '&APIMODE=6';
           */ 
        }else{
            
            // Get the product category
            String filename = '';
            List<SBQQ__Quote__c> productCategory = [SELECT Id, Quote_Rule_Type__c 
                                                    FROM SBQQ__Quote__c 
                                                    Where Id = :recordId];
            
            String categoryProduct = productCategory[0].Quote_Rule_Type__c;
            
            // If Quote document generation request, get the quote and quote template information.
            List<SBQQ__Quote__c> quoteList = [Select Id,Quote_Rule_Type__c,Quote_Doc_Title__c,Template_Type__c
                                              From SBQQ__Quote__c
                                              Where Id = :recordId];
            
            if(docLanguage=='English'){    
                templateList = [select Id,Template_Name__c,Template_Key__c,Template_Order__c  
                                from Quote_document_template__mdt WHERE Document_language__c='English'
                                order by template_order__c];
                if(categoryProduct=='100'){
                    filename = System.Label.quote_broadband_filename;
                    
                } else {
                    filename = System.Label.quote_onePlus_filename;
                }
                
                System.debug('Filename: ' + filename);
                
            } else {
                templateList = [select Id,Template_Name__c,Template_Key__c,Template_Order__c  
                                from Quote_document_template__mdt WHERE Document_language__c='Danish'
                                order by template_order__c];
                
                if(categoryProduct=='100'){
                    filename = System.Label.quote_bredbaand_filnavn;
                } else {
                    filename = System.Label.quote_onePlus_filenavn;
                }
            }
            
            System.debug('Filename: ' + filename);
            
            String templateTobeRemoved = quoteList[0].template_type__c != null ? quoteList[0].template_type__c : '';
            System.debug('templateTobeRemoved:'+templateTobeRemoved);
            String templateKeys = '';
            for(Quote_document_template__mdt m :templateList){ //templateList is list of metadata
                if(!templateTobeRemoved.contains(String.valueOf(Integer.valueOf(m.Template_Order__c)))){//2,5
                    templateKeys = templateKeys +','+ m.Template_Key__c;
                }
            }
            System.debug('templateKeys:'+templateKeys);
            endpoint += '&Id=' + quoteList[0].Id + '&QueryId='+System.Label.QuoteDocumentCongaQueryParameter +quoteList[0].Quote_Rule_Type__c+ '&TemplateId=' + templateKeys + '&OFN='+filename + '&defaultPDF=1' + '&APIMODE=6' + '&AWD=1';
        }
        system.debug('endpoint: '+endpoint);
        // Callout to generate the conga document.
        httpCalloutForDocumentGeneration(endpoint,sessionId,recordId);
        return null;
    } 
    
    // Method to perform the http callout to the Conga endpoint to generate the document.
    public void httpCalloutForDocumentGeneration(String endpoint,String sessionId, String recordId){
        // Do the callout        
        Http http = new Http();
        HttpRequest request = new HttpRequest();       
        request.setMethod('GET');
        request.setTimeout(120000);    // conga recommends setting a long timeout for generation
        request.setEndpoint(endpoint);
        request.setHeader('Authorization',  'Bearer ' + sessionId);
        HttpResponse response = http.send(request);
        system.debug(response);
        system.debug(response.getBody());
        // The response gives the Content Document Id created from the Conga response.
        // ContentDocumentLink associating the Contract record is inserted below.
        List<ContentVersion> cvList = [select id,ContentDocumentId from ContentVersion where Id = :Id.valueOf(response.getBody())];
        cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = cvList[0].ContentDocumentId;
        cdl.LinkedEntityId = Id.valueOf(recordId);
        cdl.ShareType = 'V';
        insert cdl;   
        ShowpageBlockFlag = true;
    }
    
    public PageReference previewDocumentVFPage(){
        ContentDocumentLink cdlink = [select id,ContentDocumentId from ContentDocumentLink where id =:cdl.Id];
        PageReference pg = new PageReference('/'+cdlink.ContentDocumentId);
        pg.setRedirect(true);
        return pg; 
    }
}