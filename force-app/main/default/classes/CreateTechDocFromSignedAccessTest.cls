// Create by Mads Dupont Heidemann

@IsTest
public with sharing class CreateTechDocFromSignedAccessTest {

        @isTest
        public static void testCreateTechDocFromOpportunity() {
            
            List<Account> createAccounts = TestDataUtil.createNewAccount(2);
            for(Account acc: createAccounts){
                acc.UltimateMotherKIS__c = '1234';
                acc.Inactive__c =false;
                acc.Order_Entitlement_Token__c = 'Hest';
            }
            insert createAccounts;

            List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(2);
            for(Opportunity opp :createoppys){
                opp.AccountId = createAccounts[0].Id;
                opp.Old_ACV_value__c = 1234;
            }
            
            insert createoppys;
            
            List<Opportunity> oppList=[Select Id from Opportunity];
            List<Id> oppIds=New List<Id>();
            for(Opportunity opp:oppList){
                oppIds.add(opp.Id);
            }

            Test.startTest();
            CreateTechDocFromSignedAccess.createTechDocFromOpportunity(oppIds);
            Test.stopTest();
            List<Technical_Documentations__c> techDocList=[Select Id, Name from Technical_Documentations__c];

            System.assertEquals(2, techDocList.size(),'Got the right number of records');
            System.assertEquals('Cisco Skriveadgang', techDocList[0].Name, 'Got the right name for the record');

    }
}