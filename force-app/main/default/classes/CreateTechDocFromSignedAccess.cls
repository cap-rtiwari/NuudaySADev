/*
*	Author	: Mads Dupont Heidemann
*	Purpose	: SFT-8177 - Class to create a Technical Documentation record after the Access Document has been signed.
*
*/

public with sharing class CreateTechDocFromSignedAccess {

@InvocableMethod(Label='Create Technical Document record From Opportunity')
    public static void createTechDocFromOpportunity(List<Id> opportunityIds) {

    List<Opportunity> opportunityListAfterSecuirtyCheck=getOpportunityRecordInfo(opportunityIds);

        if(!opportunityListAfterSecuirtyCheck.isEmpty()){
            List<Technical_Documentations__c> techDocList = New List<Technical_Documentations__c>(); 
            for(Opportunity opp:opportunityListAfterSecuirtyCheck){
                Technical_Documentations__c  techD = new Technical_Documentations__c();
                 techD.Name = opp.Access_Signer__c + ' Skriveadgang';
                 techD.Account__c = opp.AccountId;
                 techD.Opportunity__c = opp.Id;
                 techDocList.add(techD);
            }

            if(!techDocList.isEmpty()){
                try {
                    insert Security.stripInaccessible(AccessType.CREATABLE,techDocList).getRecords(); }
                catch(Exception e){
                    System.debug('Problem creating record: ' + e.getMessage());
                }
            }
        }
    }

 private static List<Opportunity> getOpportunityRecordInfo(List<Id> opportunityIdList){
        return Security.stripInaccessible(AccessType.READABLE,[SELECT Id, AccountId, RecordTypeId, Name, Description, DocuSignVendor__c, Access_Signer__c, Email_from_Contact__c
        FROM Opportunity WHERE Id = :opportunityIdList]).getRecords();
    }
}