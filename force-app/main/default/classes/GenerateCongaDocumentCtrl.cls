/*
*   Author  : Abhilash P G
*   Date    :15/Nov/2021
*   Purpose :SFT-5598 - Generate the conga document for the extension of the contract when the user clicks 
on Extend Contract.
*.  Author  : Neelesh Bhargava
*   Date    : 23/Feb/2022
*   Purpose : SFT-6153 - Conga Quote template refactoring - New logic added line 55 to 66 to fetch the template keys from the custom metadata 
and remove some of the pages based on the template type field on the quote.
Added the &AWD in the endpint URL to organise the template sequentially before generating the PDF doc.
*.  Author  : Mads Dupont Heidemann
*   Date    : 03/Jan/2023
*   Purpose : SFT-6814 - language option in Contract extension document
*.  Author  : Mads Dupont Heidemann
*   Date    : 14/May/2023
*   Purpose : SFT-7591 - generate additional documents with the quote.
*.  Author  : David Wiklund
*   Date    : 10/April/2024
*   Purpose : SFT-8113 - Add Error handling for response and update api to 59
*   Needed update to url capture when moving above api 58
*   Date    : 5/July/2025
*   Purpose : SFT-8584 - Added query parameter for genarating dynamic non standard template
*   ----
*   
*/

public class GenerateCongaDocumentCtrl {


    // Additional document: Method to generate the Conga document using the callout to Conga endpoint.
    public static void addGenerateDocumentFuture(String recordId, String docLanguage, String documentStandard) {

        // Building the conga endpoint to generate the document.
        String addTemplate = '';
        String addFileName = '';
        String addQueries = '';
        String CONGA_ENDPOINT = 'https://composer.congamerge.com/composer8/index.html?';
        // generate the session id using the VF page for the synchronous callout from the lighting component.
        String sessionId = fetchUserSessionId();
        String servUrl = 'https://' + System.Url.getOrgDomainUrl().getHost() + '/services/Soap/u/50.0/' + UserInfo.getOrganizationId();
        String endpoint = CONGA_ENDPOINT + 'sessionId=' + sessionId + '&serverUrl=' + EncodingUtil.urlEncode(servUrl, 'UTF-8');
        // reference labels for file names with special DK characters
        // addFileName = 'Tillægsaftale'; 
        //String varCongaFileName2 = Label.Conga_Addendum_Label;
        String encodedCongaFileName2 = EncodingUtil.urlEncode(Label.Conga_Addendum_Label, 'UTF-8');  
        System.debug('Encoded URL Text: ' + encodedCongaFileName2);

        List<APXTConga4__Conga_Merge_Query__c> addendumQuery = [Select Id From APXTConga4__Conga_Merge_Query__c Where APXTConga4__Name__c = 'Addendum products' LIMIT 1];

        if(documentStandard=='Addendum'){

            if(docLanguage == 'English'){
                addTemplate = System.label.CongaAddendumEN; //  value - 0T_387EAA655095
                addFileName = 'Addendum+agreement';

            }
            else {
                addTemplate = System.label.CongaAddendumDK; // value -  0T_386EAA839965
                addFileName = encodedCongaFileName2; 
            }
        }

        else {
            if (docLanguage == 'English') {
                addTemplate = System.label.CongaTeamsEN; // value - 0T_379EAA642842
                addFileName = 'Teams+Addon+Agreement';
            }
            else {
                addTemplate = System.label.CongaTeamsDK; // value - 0T_378EAA924507
                addFileName = 'Teams+Additional+agreement';
            }
        }

        endpoint += '&Id=' + recordId + '&QueryId=[Addendum]' + addendumQuery[0].Id + '&TemplateId=' + addTemplate + '&OFN=' + addFileName + '&defaultPDF=1' + '&APIMODE=6';

        // Callout to generate the conga document.
        httpCalloutForDocumentGeneration(endpoint, sessionId, recordId);

    }

    @AuraEnabled
    public static String generateCongaDocument(String recordId, String docLanguage, String documentStandard, Boolean additionalDocs, Boolean msDocument) {
        system.debug('Record Id: ' + recordId);
        system.debug('Additional doc: ' + additionalDocs);
        system.debug('Language doc: ' + docLanguage);

        if (additionalDocs) {
            addGenerateDocumentFuture(recordId, docLanguage, documentStandard);
            return 'Success';
        }
        else {
            generateDocumentFuture(new List<Id>{
                    recordId
            }, docLanguage, documentStandard,msDocument);
            return 'Success';
        }
    }
    // Method to generate the Conga document using the callout to Conga endpoint.
    public static void generateDocumentFuture(List<Id> recordId, String docLanguage, String documentStandard,Boolean msDocument ) {
        system.debug('id: ' + recordId);
        system.debug('Language: ' + docLanguage);
        system.debug('Doc standard: ' + documentStandard);
        List<APXTConga4__Conga_Template__c> extensionTemplate = new List<APXTConga4__Conga_Template__c>();
        List<Quote_document_template__mdt> templateList = new List<Quote_document_template__mdt>();

        // Building the conga endpoint to generate the document.
        String CONGA_ENDPOINT = 'https://composer.congamerge.com/composer8/index.html?';
        // generate the session id using the VF page for the synchronous callout from the lighting component.
        String sessionId = fetchUserSessionId();
        String servUrl = 'https://' + System.Url.getOrgDomainUrl().getHost() + '/services/Soap/u/50.0/' + UserInfo.getOrganizationId();
        String endpoint = CONGA_ENDPOINT + 'sessionId=' + sessionId + '&serverUrl=' + EncodingUtil.urlEncode(servUrl, 'UTF-8');
        String filename = '';
        String nonStandardtemplate = '';
        // reference labels for file names with special DK characters
        String varCongaFileName1 = Label.Conga_Contract_Extension_Document_Label;
        String encodedCongaFileName1 = EncodingUtil.urlEncode(varCongaFileName1, 'UTF-8'); 
        System.debug('Encoded URL Text: ' + encodedCongaFileName1);
        String encodedExtensionFileName = '';


        // Default setting when generating a document
        // SFT-7250
        if (documentStandard == 'Standard'&& !msDocument) {
            System.debug(' in standardDocument');
            // If the document generation request comes from Contract record page.
            if (recordId[0].getSObjectType().getDescribe().getName() == 'Contract') {
                // get the Contract record info and template information.
                List<Contract> contList = [
                        Select Id, AccountId, Name, Extension_Document_Name__c
                        From Contract
                        Where Id = :recordId
                ];
                
                encodedExtensionFileName = EncodingUtil.urlEncode(contList[0].Extension_Document_Name__c, 'UTF-8'); 

                // Select template depending on language seletion
                if (docLanguage == 'English') {

                    filename = 'Extension+Contract-' + encodedExtensionFileName;

                    extensionTemplate = [
                            Select Id, Name, APXTConga4__Name__c
                            From APXTConga4__Conga_Template__c
                            Where APXTConga4__Name__c = 'Contract Extension Template_EN'
                            LIMIT 1
                    ];
                }
                else {

                    filename = encodedCongaFileName1 + encodedExtensionFileName;

                    extensionTemplate = [
                            Select Id, Name, APXTConga4__Name__c
                            From APXTConga4__Conga_Template__c
                            Where APXTConga4__Name__c = 'Contract Extension Template_DK'
                            LIMIT 1
                    ];

                }

                List<APXTConga4__Conga_Merge_Query__c> congaQuery = [
                        Select Id
                        From APXTConga4__Conga_Merge_Query__c
                        Where APXTConga4__Name__c = 'TDCErhvervRabataftale'
                        LIMIT 1
                ];
                String templateId = extensionTemplate[0].Id;
                String contractId = contList[0].Id;
                String accId = contList[0].AccountId;
                endpoint += '&id=' + contractId + '&QueryId=[ContractAccountInfo]' + congaQuery[0].Id + '?pv0=' + accId + '&expid=12&TemplateId=' + templateId + '&OFN=' + filename + '&defaultPDF=1' + '&APIMODE=6';

            }
            else {

                // Get the product combination
                // String filename = '';
                List<SBQQ__Quote__c> productCategory = [
                        SELECT Id, Quote_Rule_Type__c, Parent_Products__c
                        FROM SBQQ__Quote__c
                        Where Id = :recordId
                ];

                String categoryParent = productCategory[0].Parent_Products__c;
                String categoryProduct = productCategory[0].Quote_Rule_Type__c;

                System.debug('categoryParent: ' + categoryParent);
                System.debug('categoryProduct: ' + categoryProduct);

                // If Quote document generation request, get the quote and quote template information.
                List<SBQQ__Quote__c> quoteList = [
                        Select Id, Quote_Rule_Type__c, Quote_Doc_Title__c, Template_Type__c, Parent_Products__c
                        From SBQQ__Quote__c
                        Where Id = :recordId
                ];

                if (docLanguage == 'English') {
                    templateList = [
                            select Id, Template_Name__c, Template_Key__c, Template_Order__c
                            from Quote_document_template__mdt
                            WHERE Document_language__c = 'English'
                            order by template_order__c
                    ];

                    List<QT_file_name__mdt> myfilename = [
                            SELECT Id, EN_filename__c, DK_filename__c, Product_Portfolio__c
                            FROM QT_file_name__mdt
                            WHERE Product_Portfolio__c = :categoryParent
                    ];

                    if (myfilename != null && !myfilename.isEmpty()) {
                        System.debug('EN myfilename: ' + myfilename[0].EN_filename__c);
                        filename = EncodingUtil.urlEncode(myfilename[0].EN_filename__c, 'UTF-8'); 
                        //filename = myfilename[0].EN_filename__c;
                        System.debug('EN Filename: ' + filename);
                    }
                    else {
                        if (categoryProduct == '100') {
                            filename = System.Label.quote_broadband_filename; // value - Mobile+Broadband+-+Quote+with+discount
                        }
                        else {
                            filename = System.Label.quote_onePlus_filename; // value - OnePlus+-+Quote+with+discount
                        }
                    }
                    // Language = Danish
                }
                else {
                    templateList = [
                            select Id, Template_Name__c, Template_Key__c, Template_Order__c
                            from Quote_document_template__mdt
                            WHERE Document_language__c = 'Danish'
                            order by template_order__c
                    ];

                    List<QT_file_name__mdt> myfilename = [
                            SELECT Id, EN_filename__c, DK_filename__c, Product_Portfolio__c
                            FROM QT_file_name__mdt
                            WHERE Product_Portfolio__c = :categoryParent
                    ];

                    if (myfilename != null && !myfilename.isEmpty()) {
                        //System.debug('DK myfilename: ' + myfilename[0].DK_filename__c);
                        filename = EncodingUtil.urlEncode( myfilename[0].DK_filename__c, 'UTF-8');  

                        //filename = myfilename[0].DK_filename__c;
                        System.debug('DK Filename: ' + filename);
                    }
                    else {
                        if (categoryProduct == '100') {                            
                            filename = EncodingUtil.urlEncode(System.Label.quote_bredbaand_filnavn, 'UTF-8'); 
                            //filename = System.Label.quote_bredbaand_filnavn;
                           system.debug('####filename after' +filename);
                        }
                        else {
                            filename = System.Label.quote_onePlus_filenavn; // value - OnePlus+-+Tilbud+med+rabataftale
                        }
                    }
                }

                //System.debug('Finale Filename: ' + filename);

                String templateTobeRemoved = quoteList[0].template_type__c != null ? quoteList[0].template_type__c : '';
                System.debug('templateTobeRemoved:' + templateTobeRemoved);
                String templateKeys = '';
                for (Quote_document_template__mdt m : templateList) { //templateList is list of metadata
                    if (!templateTobeRemoved.contains(String.valueOf(Integer.valueOf(m.Template_Order__c)))) {//2,5
                        templateKeys = templateKeys + ',' + m.Template_Key__c;
                    }
                }
                System.debug('templateKeys:' + templateKeys);
                System.debug('Queries:' + System.Label.QuoteDocumentCongaQueryParameter2 + System.Label.QuoteDocumentCongaQueryParameter + quoteList[0].Quote_Rule_Type__c);
                endpoint += '&Id=' + quoteList[0].Id + '&QueryId=' + System.Label.QuoteDocumentCongaQueryParameter2 + quoteList[0].Parent_Products__c + ',' + System.Label.QuoteDocumentCongaQueryParameter + quoteList[0].Quote_Rule_Type__c + '&TemplateId=' + templateKeys + '&OFN=' + filename + '&defaultPDF=1' + '&APIMODE=6' + '&AWD=1';
            }

        }
        else if(msDocument){
            // Fetch multiple templates
            System.debug('msDocument');
            String template1 = Label.Quote_page_FP;
            String template2 = Label.MsProductTemplates;

            List<APXTConga4__Conga_Template__c> msTemplates = [
                SELECT Id, Name, APXTConga4__Name__c
                FROM APXTConga4__Conga_Template__c
                WHERE APXTConga4__Name__c IN :new List<String>{template1, template2}
            ];

            String frontPageId = '';
            String msProdPageId = '';
            String msFilenameLabel = Label.MsQuoteTemplateName;
            String msFilename = EncodingUtil.urlEncode(msFilenameLabel, 'UTF-8'); 
            String templateIds = '';
            for (APXTConga4__Conga_Template__c t : msTemplates) {
                if(t.APXTConga4__Name__c ==template1){
                frontPageId = t.Id;
                }
                if(t.APXTConga4__Name__c ==template2){
                msProdPageId += t.Id;
                }
            }
            templateIds = frontPageId+ ',' +msProdPageId;

            endpoint += '&id=' + recordId[0] +
                        '&TemplateId=' + templateIds +
                        '&OFN=' + msFilename +
                        '&APIMODE=6' +
                        '&defaultPDF=1' +
                        '&AWD=1';
        }
        else {
            // Non standard path for non standard campaigns - ex green, yellow and red campaigns
            // SFT-7250
            // Check for Information document
            List<SBQQ__Quote__c> quoteList = [
                    Select Id, Quote_Rule_Type__c, Quote_Doc_Title__c, Template_Type__c, Parent_Products__c, Information_Lines__c
                    From SBQQ__Quote__c
                    Where Id = :recordId];

            if (docLanguage == 'English') {
                filename = System.Label.NonStandardFileName_EN;
                if(quoteList[0].Information_Lines__c==1){
                    nonStandardtemplate = System.Label.NonStandardTemplateInformation_EN; // value - 0T_391EAA984051
                } else{
                    nonStandardtemplate = System.Label.NonStandardTemplate_EN; // value - 0T_377EAA634920
                }
            }
            else {
                filename = System.Label.NonStandardFileName_DK; // value - One+Plus+-+Tilbud
                if(quoteList[0].Information_Lines__c==1){
                    nonStandardtemplate = System.Label.NonStandardTemplateInformation; // value - 0T_390EAA397325
                } else{
                    nonStandardtemplate = System.Label.NonStandardTemplate; // value - 0T_376EAA940191
                }
            }

            // URL for non standard
            endpoint += '&Id=' + quoteList[0].Id + '&QueryId=' + System.Label.NonStandardQueries + quoteList[0].Parent_Products__c + '&TemplateId=' + nonStandardtemplate + '&OFN=' + filename + '&defaultPDF=1' + '&APIMODE=6' + '&AWD=1';

        }
        // Callout to generate the conga document.
        httpCalloutForDocumentGeneration(endpoint, sessionId, recordId[0]);
    }
    // Method to perform the http callout to the Conga endpoint to generate the document.
    public static void httpCalloutForDocumentGeneration(String endpoint, String sessionId, String recordId) {
        // Do the callout        
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setMethod('GET');
        request.setTimeout(120000);    // conga recommends setting a long timeout for generation
        request.setEndpoint(endpoint);
        request.setHeader('Authorization', 'Bearer ' + sessionId);
        Long dtBeforeRequest = DateTime.now().getTime();
        HttpResponse response = http.send(request);
        Long dtAfterResponse = DateTime.now().getTime();
        // Get the difference of the time between start of request and the end of response to get the time taken for the resquest to complete.
        Long timeTakenInSec = (dtAfterResponse - dtBeforeRequest) / 1000;
        system.debug(timeTakenInSec);
        system.debug(response);
        system.debug(response.getBody());
        if (response.getStatusCode() != 200) {
            ProcessTransaction__c PT = UtilityController.createProcessTransactionRecord('QUOTEDOCUMENT - Conga http callout', response.getStatus(), String.valueOf(response.getStatusCode()), recordId);
            insert PT;
            throw new AuraHandledException('Error recieved from Conga. If problem persists please take screenshot and send to admins. Error: ' + response.getStatus());
        }
        // The response gives the Content Document Id created from the Conga response.
        // ContentDocumentLink associating the Contract record is inserted below.
        if(response.getBody() != null && response.getBody() != 'error: Unknown.'){
        List<ContentVersion> cvList = [select id, ContentDocumentId from ContentVersion where Id = :Id.valueOf(response.getBody()) LIMIT 1];
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = cvList[0].ContentDocumentId;
        cdl.LinkedEntityId = Id.valueOf(recordId);
        cdl.ShareType = 'V';
        insert cdl;
        // Document the time taken for Document generation in the ContentVersion record field. 
        // (this update needs to be removed once the Conga document generation is stable) 
        cvList[0].Generating_time__c = timeTakenInSec;
        update cvList[0];
        }
    }

    // Method to generate the session ID from the VF Page. 
    public static String fetchUserSessionId() {
        String sessionId = '';
        // Refer to the VF Page to get the session ID.
        PageReference reportPage = Page.FetchSessionIdPage;
        reportPage.setRedirect(false);
        // Get the content of the VF page
        String sessionIdFromPage;
        if (!Test.isRunningTest()) {
            sessionIdFromPage = reportPage.getContent().toString();
        }
        else {
            sessionIdFromPage = 'Start_Of_Session_IdTestSessionIdEnd_Of_Session_Id';
        }

        // Find the position of Start_Of_Session_Id and End_Of_Session_Id
        Integer startIndex = sessionIdFromPage.indexOf('Start_Of_Session_Id') + 'Start_Of_Session_Id'.length();
        Integer endIndex = sessionIdFromPage.indexOf('End_Of_Session_Id');
        // Get the Session Id
        sessionId = sessionIdFromPage.substring(startIndex, endIndex);
        // Return Session Id
        return sessionId;
    }

}