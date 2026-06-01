/**
* @File Name          : SendToDocuSignCtrl.cls
* @Author             : Srinath Vallab
* @Modification Log   : 
* Ver       Date            Author                 Modification
* 1.0    11/20/2019   Srinath Vallab     Initial Version
* 2.0    08/Jun/2020   Vinay Tej Nissankula    SFT-3432
* 3.0    10/Dec/2021   Abhilash P G            SFT-5598/SFT-5870
* 4.0    04/07/2022	   Abhilash P G 		   SFT-6581
* 5.0	 15/11/2022	   Manas Behera			   SFT-	
**/
public without sharing class SendToDocuSignCtrl {
    
    @AuraEnabled
    public static void redirectToDocuSign(String recordId) {
        // Get the Docusign envelope template information.
        List<dfsle__EnvelopeConfiguration__c> envelopeConfigList = [Select Id,dfsle__SourceObject__c,Name from dfsle__EnvelopeConfiguration__c];
        Map<String,String> objectTemplateMap = new Map<String,String>();
        for(dfsle__EnvelopeConfiguration__c env :envelopeConfigList){
             objectTemplateMap.put(env.Name,env.Id);
        }
        System.debug('objectTemplateMap :'+objectTemplateMap);
        String envelopeTemplateId;
        if(!String.isEmpty(recordId)){
            // get the source object for which the document has to be generated and then call the DocuSign endpoint to generate the doc.
            String sourceObjectName = Id.valueOf(recordId).getSObjectType().getDescribe().getName();
            if(sourceObjectName == 'Contract'){
                List<Contract> contList = [Select Id,Status from Contract where Id =:recordId];
                system.debug(contList[0].Status);
                if(contList[0].Status == 'Draft'){
                    envelopeTemplateId = objectTemplateMap.get('Contract Activation Document');
                }else{
                    envelopeTemplateId = objectTemplateMap.get('Contract Extension Document');
                } 
            }
            else if ( sourceObjectName == 'Opportunity'){
                 List<Opportunity> oppList = [Select Id,Power_of_Attorney_Signee__c from Opportunity where Id =:recordId];
				 envelopeTemplateId =  objectTemplateMap.get('Fuldmagt Document');
            }  
            else if ( sourceObjectName == 'SBQQ__Quote__c'){
                envelopeTemplateId = objectTemplateMap.get('Quote Document Generation');
            }
            
            system.debug('envelopeTemplateId :'+envelopeTemplateId);
            String URLstr ='/apex/dfsle__sending?sId='+recordId+'&templateId='+envelopeTemplateId;
            
            PageReference pageRef = new PageReference(URLstr);
            if(!Test.isRunningTest()){
                aura.redirect(pageRef);
            } 
        }
    }
}