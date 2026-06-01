/*****************************************************************
*   Author  :Uday Kumar Karekallu
*   Date    :08/Oct/2020
*   Purpose :Test class for RenegotiationOpportunityNotificationCtrl.
********************************************************************/
@IsTest 
public class RenegotiationOpportunityctrlTest{
    
    @IsTest
    static void sendRenegotiationOpportunityNotificationtest(){
        // Create Account and Contact for test
        Account acc = TestDataUtil.createAccount(true);
        acc.Segment_Level2__c = 'KA';
        update acc;
        
        Contact con = TestDataUtil.createContact(true, acc.Id);
        
        Opportunity opp = TestDataUtil.createOpportunity(true, acc.Id);
        
        Opportunity opp1 = [Select Id,Opportunity_Number__c From Opportunity Where Id =:opp.Id LIMIT 1];
        
        Recordtype netdesignrectype = [select id from RecordType where SobjectType = 'Contract' and DeveloperName = 'Netdesign_contracts'];
        // Create contract
        Contract contract = TestDataUtil.createContract(false, acc.Id);
        contract.SourceOpportunity__c = opp1.Opportunity_Number__c;
        contract.Product_Groups__c = 'Service';
        contract.ContractTerm = 12;
        contract.Main_Contract__c = 'Yes';
        contract.Total_Contract_Value__c = 10000;
        contract.RecordTypeId = netdesignrectype.Id;
        insert contract;
        
        // Create valid documents (file extension pdf)
        List<ContentVersion> validContentVersions = TestDataUtil.createContentVersions(true, 5, 'pdf');
        
        // Get latest content document, and create link to contract
        Map<Id, ContentDocument> validDocIds = new Map<Id, ContentDocument>([SELECT Id
                                                                             FROM ContentDocument 
                                                                             WHERE LatestPublishedVersionId IN: validContentVersions]);
        Set<ID> validContentDocumentIds = validDocIds.keyset();
        List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
        for (Id validContentDocumentId : validContentDocumentIds){
            ContentDocumentLink cdl = TestDataUtil.createContentDocumentLink(false, Dictionary.CONTENT_DOCUMENT_LINK_SHARETYPE_VIEW, contract.Id, validContentDocumentId);
            contentDocumentLinks.add(cdl);
        }   
        insert contentDocumentLinks;
        
        // We try updating the contract's Status to Active, with valid files attached
        
        contract.Status = Dictionary.CONTRACT_STATUS_ACTIVE;
        contract.Expiration_Notice__c = true;
        update contract;
        
        List<Opportunity> oppys= [Select Id,Opportunity_Number__c From Opportunity where Type = 'Renegotiation'];
        
        system.assertEquals(oppys.size(), 1, 'Renegotiation Opportunity is not created');
        
        
    }

}