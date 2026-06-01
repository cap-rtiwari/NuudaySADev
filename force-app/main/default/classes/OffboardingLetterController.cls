/**************************************************************
Author: Abhilash P G
Date: 09 March 2020
Release: Super 9 - Sprint 4
Description: Controller class to check for the Contract auto expiry and send the Offboarding letter to Account manager as an email.
**************************************************************/
public class OffboardingLetterController {
    
    public String accountName {get;set;}
    public String accountAddress {get;set;}
    public String accountZipcode {get;set;}
    public String accountCity {get;set;}
    public String accountOwnerName {get;set;}
    public String accountOwnerPhoneNumber {get;set;}
    public String accountOwnerEmail {get;set;}
    public String todaysDate {get;set;}
    public String contractNumber {get;set;}
    public String contractName {get;set;}
    public String contractEndDate {get;set;}
    public String contractEndDateExtended {get;set;}
    public Boolean beforeContractEnddate {get;set;}

    // Constructor class to get the Contract Id from the page and get the contract and associated Account information.
    public OffboardingLetterController(){
        // Get the contract id from the url.
        Id contractId = apexpages.currentpage().getparameters().get('id'); 
        List<Contract> contractList = [Select Id,Name,ContractNumber,EndDate,Account.Name,
                                       Account.BillingStreet,Account.BillingCity,
                                       Account.BillingPostalCode,Account.Owner.Name,
                                       Account.Owner.MobilePhone,Account.Owner.Email,
                                       Offboarding_letter_Suppressed__c
                                       From Contract Where Id = :contractId];
        // Populate the information(merge fields) needed to be displayed in the letter.
        System.debug('contractList: '+contractList);
        if(contractList.size() > 0){
            Contract c = contractList[0];
            accountName = c.Account.Name;
            accountAddress = c.Account.BillingStreet;
            accountZipcode = c.Account.BillingPostalCode;
            accountCity = c.Account.BillingCity;
            accountOwnerName = c.Account.Owner.Name;
            accountOwnerPhoneNumber = c.Account.Owner.MobilePhone;
            accountOwnerEmail = c.Account.Owner.Email;
            Date d1 = Date.today();
            todaysDate = String.valueof(DateTime.newInstance(d1.year(),d1.month(),d1.day()).format('dd-MM-yyyy'));
            contractNumber = c.ContractNumber;
            contractName = c.Name;
            Date d2 = c.EndDate;
            Date twoAddedWeeksDate; 
            // If the offboarding letter is initiated by the custom button on Contract page after the expiry
            // of Contract, then add 15 days to the current date to popupate it in the letter.
            if(c.Offboarding_letter_Suppressed__c && Date.today() > c.EndDate){
                twoAddedWeeksDate = Date.today().addDays(15);
                beforeContractEnddate = false;
                contractEndDateExtended = String.valueof(DateTime.newInstance(twoAddedWeeksDate.year(),twoAddedWeeksDate.month(),twoAddedWeeksDate.day()).format('dd-MM-yyyy'));
            }else{
                beforeContractEnddate = true;
                contractEndDateExtended = String.valueof(DateTime.newInstance(d2.year(),d2.month(),d2.day()).format('dd-MM-yyyy'));
            }
            
            contractEndDate = String.valueof(DateTime.newInstance(d2.year(),d2.month(),d2.day()).format('dd-MM-yyyy'));
        }
    }
    // Invocable method to render the offboarding letter as pdf and send a email to the Offboarding letter email recipient with the pdf
    // as the attachment. 
    @InvocableMethod
    public static void sendOffboardingEmail(List<Id> contractIds){
        sendOffboardingEmailAndGenerateFile(contractIds);
    }
   
    public static void sendOffboardingEmailAndGenerateFile(List<Id> contractIds){
        // Query the contract id received from the process builder apex invocable method.
        List<Contract> contractList = [Select Id,Account.Owner.Email,ContractNumber,Offboarding_letter_Suppressed__c
                                       from Contract where Id IN :contractIds];
        if(contractList.size() > 0){
            List<OrgWideEmailAddress> oweaList = [select Id,Address from OrgWideEmailAddress where Address = 'tdcerhverv@tdc.dk' LIMIT 1];
            List<String> EmailIds = new List<String>();
            List<ContentVersion> conVersionList = new List<ContentVersion>();
			Map<Id,Id> ContentVersionDocMap = new Map<Id,Id>();
            Map<Id,Id> contractContentDocMap = new Map<Id,Id>();
            List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
            
            EmailIds.add(Label.Offboarding_email_recipient);
            
            List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
            for(Contract ctr :contractList){
                // Generate the offboarding letter in the VF page as a PDF passing the contract id as parameter.
                PageReference ref = Page.OffboardingLetterPDF;
                ref.getParameters().put('id',ctr.Id);
                Blob pdfBody;
                if(Test.isRunningTest()) { 
                    pdfBody = blob.valueOf('Unit.Test');
                } else {
                    pdfBody = ref.getContentAsPDF();
                }
                // Send the email with the PDF attachment containing the offboarding letter.
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                Messaging.EmailFileAttachment efa1 = new Messaging.EmailFileAttachment();
                efa1.setFileName('Offboarding varslingsbrev('+ ctr.ContractNumber +').pdf');
                efa1.setBody(pdfBody);
                if ( oweaList.size() > 0 ){
                    email.setOrgWideEmailAddressId(oweaList[0].Id); 
                }
                email.setSubject( Label.Offboarding_Letter_Subject);
                email.setToAddresses(EmailIds);
                email.setHtmlBody(Label.Offboarding_Letter_Body);
                email.setFileAttachments(new Messaging.EmailFileAttachment[] {efa1});
                emailList.add(email);
                
                 // Attach the generated pdf to the Files section of the Contract.
				ContentVersion contVer = new ContentVersion();
				contVer.Title = 'Offboarding varslingsbrev('+ ctr.ContractNumber +').pdf';
				contVer.PathOnClient = 'PDF.PDF';
				contVer.Description = ctr.Id;
				contVer.VersionData = pdfBody;
				contVer.IsMajorVersion = true;
				conVersionList.add(contVer);
                
            }
            // Send emails
            if(!Test.isRunningTest()) {
                Messaging.sendEmail(emailList);
            } else {
                EmailMessage emailRecord = new EmailMessage();
                emailRecord.HtmlBody = Label.Offboarding_Letter_Body;
                emailRecord.Subject = Label.Offboarding_Letter_Subject;
                insert emailRecord;
            }
            // Insert Content version including the pdf file.
            UtilityController.insertSObjectRecords(conVersionList,'Offboarding Letter on Contract',false);
            
            if(conVersionList.size() > 0){
            
                //Query the content document record
                for(ContentDocument conDoc  :[SELECT Id,LatestPublishedVersionId
                                              FROM ContentDocument 
                                              WHERE LatestPublishedVersionId IN :conVersionList]){
                    ContentVersionDocMap.put(conDoc.LatestPublishedVersionId,conDoc.Id); 
                }
                     
                for(ContentVersion cv :conVersionList){
                    contractContentDocMap.put(Id.valueOf(cv.Description),ContentVersionDocMap.get(cv.Id));
                }
                     
    
                for(Id cont :contractContentDocMap.keySet()){
                    // Insert the ContentDocumentLink to the respective Contract Id.
                    ContentDocumentLink cdl = new ContentDocumentLink();
                    cdl.LinkedEntityId = cont;
                    cdl.ContentDocumentId = contractContentDocMap.get(cont);
                    cdl.shareType = 'V'; 
                    cdlList.add(cdl);
                }
                UtilityController.insertSObjectRecords(cdlList,'Offboarding Letter on Contract',false);
            }
            // if the Offboarding letter is sent from custom button on Contract record page, then
            // do the following updates on the contract record.
            if(contractList.size() == 1 && contractList[0].Offboarding_letter_Suppressed__c == true){
                contractList[0].Offboarding_letter_Suppressed__c = false;
                contractList[0].Offboarding_letter_send_to_Customer__c = true;
                update contractList[0];
            }
        }
        
    }
}