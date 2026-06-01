/**
* @File Name          : RedirectToDocuSignNewTabCtrl.cls
* @Author             : Abhilash P G
* @Modification Log   : 
* Ver       Date            Author           Modification
* 1.0    01/03/2023   Abhilash P G           Initial Version
* Mads

**/
public class RedirectToDocuSignNewTabCtrl {
    public String recordId;
    public String fileId;
    public String myButton;
    public String myVendor;
    public String mydocType;
    public String sourceObjectName{get;set;}
    public String envelopeTemplateId;
    
    public RedirectToDocuSignNewTabCtrl(){
        Boolean resultTeams=false;
        //Get the source record id from where Docusign is initiated

        recordId = ApexPages.currentPage().getparameters().get('id'); 
        myButton = ApexPages.currentPage().getparameters().get('button');
        myVendor = ApexPages.currentPage().getparameters().get('vendor');
        mydocType = ApexPages.currentPage().getparameters().get('docType');
        System.debug('currentPage: ' + ApexPages.currentPage());
        System.debug('my button: ' + myButton);
        System.debug('my vendor: ' + myVendor);
        System.debug('mydocType: ' + mydocType);
        // Get the content document id of the document generated.
        fileId = ApexPages.currentPage().getparameters().get('fileId'); 
        // Get the Docusign envelope template information.
        List<dfsle__EnvelopeConfiguration__c> envelopeConfigList = [Select Id,dfsle__SourceObject__c,Name from dfsle__EnvelopeConfiguration__c];
        Map<String,String> objectTemplateMap = new Map<String,String>();
        for(dfsle__EnvelopeConfiguration__c env :envelopeConfigList){
            objectTemplateMap.put(env.Name,env.Id);
        }
        // get the source object for which the document has to be generated and then call the DocuSign endpoint to generate the doc.
        sourceObjectName = Id.valueOf(recordId).getSObjectType().getDescribe().getName();
        System.debug('%%sourceObjectName'+sourceObjectName);

        if(!String.isEmpty(recordId)){
            // get the source object for which the document has to be generated and then call the DocuSign endpoint to generate the doc.
            if(sourceObjectName == 'Contract'){
                List<Contract> contList = [Select Id,Status from Contract where Id =:recordId];
                system.debug(contList[0].Status);
                if(contList[0].Status == 'Draft'){
                    envelopeTemplateId = objectTemplateMap.get('Contract Activation Document');
                    sourceObjectName = 'OnlyDocuSign';
                }else{
                    envelopeTemplateId = objectTemplateMap.get('Contract Extension Document');
                } 
            }
            else if ( sourceObjectName == 'Opportunity'){
                List<Opportunity> oppList = [Select Id,Power_of_Attorney_Signee__c from Opportunity where Id =:recordId];
                If(myButton =='Access'){
                    if(myVendor=='Cisco'){
                        envelopeTemplateId =  objectTemplateMap.get('Cisco access');
                    } else if (myVendor=='Meraki') {
                        envelopeTemplateId =  objectTemplateMap.get('Meraki access');
                    } else if  (myVendor=='Fortigate'){
                        envelopeTemplateId =  objectTemplateMap.get('Fortigate access');
                    }
                   
                }
                else {
                    envelopeTemplateId =  objectTemplateMap.get('Fuldmagt Document');
                }
            }  
            else if ( sourceObjectName == 'Account'){
                System.debug('%%sourceObjectName'+sourceObjectName);
                List<Account> accList = [Select Id,CVR__c,Account_Alias__c, Primary_Contact_For_The_Account__r.MailingCity, Primary_Contact_For_The_Account__r.MailingPostalCode from Account where Id =:recordId];
                If(myButton =='Esim'){
                    if(mydocType=='Standard'){
                        envelopeTemplateId =  objectTemplateMap.get('Standard Simkort');
                    }  
                    else if(mydocType=='SKI'){
                        envelopeTemplateId =  objectTemplateMap.get('SKI Simkort');
                    }  
                    else if(mydocType=='Standard ENG'){
                        envelopeTemplateId =  objectTemplateMap.get('Standard Simkort ENG');
                    }  
                    else if(mydocType=='SKI ENG'){
                        envelopeTemplateId =  objectTemplateMap.get('SKI Simkort ENG');
                    } 
                                      
                }
            }
              
            else if ( sourceObjectName == 'SBQQ__Quote__c'){
                List<SBQQ__Quote__c> quoteList = [SELECT Id, Parent_Products__c,MSProductQuote__c, Addendum_Agreement__c  from SBQQ__Quote__c where Id =:recordId];
                
                String quoteParentProduct = quoteList[0].Parent_Products__c;
                Boolean addendumAgreement = quoteList[0].Addendum_Agreement__c;
                Boolean msProductQuote = quoteList[0].MSProductQuote__c;

                if (quoteParentProduct != null) {
                    resultTeams = quoteParentProduct.contains('F');
                }

                if (resultTeams) {
                    envelopeTemplateId = objectTemplateMap.get('Teams on Broadworks');
                } else if(addendumAgreement) {
                    envelopeTemplateId = objectTemplateMap.get('Quote Document Generation with Addendum');
                }else if(msProductQuote) {
                    envelopeTemplateId = objectTemplateMap.get('Quote Document Generation - Ms Product');
                }
                else {
                    envelopeTemplateId = objectTemplateMap.get('Quote Document Generation');
                }
                
            }
        }
        
    }
    // Method to redirect to Docusign page in a new tab.
    public pageReference redirect() {
        String URLstr ='/apex/dfsle__sending?sId='+recordId+'&templateId='+envelopeTemplateId;
        PageReference pageRef = new PageReference(URLstr);
        pageRef.setRedirect(true);
        return pageRef;
    } 
    // Method to show a preview of the Document generated.
    public pageReference previewDocument(){
        String URLstr ='/'+fileId;
        PageReference pageRef = new PageReference(URLstr);
        pageRef.setRedirect(true);
        return pageRef;
    }
}