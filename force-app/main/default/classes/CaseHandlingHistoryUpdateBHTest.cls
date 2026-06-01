/*********************************************************************************************************************
* Author    :Kristian Hede
* Date      :19th August, 2019
* Purpose   :Test class for CaseHandlingHistoryUpdateBH

Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Kristian Hede	            19/August/2019      Original Version, SFT-1519
**********************************************************************************************************************/
@isTest
public class CaseHandlingHistoryUpdateBHTest {
    //@description this method helps in setting up necessary data which we can use in other methods.
    @testsetup
    static void inIt(){
        //get entitlement process in the org as entitlement process cannot be created in test class.
        Slaprocess sla = [SELECT Id, NAME,versionnumber FROM Slaprocess WHERE IsActive = true 
                          AND Name='Complaint baseline SLA process' order by versionnumber desc limit 1];
        //Also get the business hours
        BusinessHours bh = [SELECT Id FROM BusinessHours WHERE Name = 'TDC Business Hours'];
        
        system.debug('sla:::'+sla);
        //create new account
        Account a=new Account();
        a.Name='Test Account';
		a.Segment_Level2__c = 'KA';
        insert a;
        
        //Create new contact
        Contact con = new Contact(lastName='Test Entitlements 1234',Phone='90909090',MobilePhone='9090909',email='test@gmail.com',inactive__c=false,accountId=a.Id);
        insert con;
        
        //create dummy account
        Account dummyAcc=new Account();
        dummyAcc.Name=Label.Dummy_Account_Name;
		dummyAcc.Segment_Level2__c = 'KA';
        insert dummyAcc;
        
        //Create new entitlement with above account, business hours and entitlement process
        Entitlement defaultEntitlement = new Entitlement();
        defaultEntitlement.SlaProcessId  = sla.id;
        defaultEntitlement.AccountId     = dummyAcc.id;
        defaultEntitlement.Name = label.Care_Default_Entitlement_name;
        defaultEntitlement.Type__c= 'Complaint';
        defaultEntitlement.SubType__c = 'Standard Complaint';
        defaultEntitlement.StartDate=Date.newInstance(2016, 12, 9);
        defaultEntitlement.BusinessHoursId = bh.id;
        insert defaultEntitlement;
        system.debug('defaultEntitlement type:::'+defaultEntitlement.Name);
    }
    
    //@description Test that the elapsed time gets set when moving the status
    @isTest
    static void testElapsedTimeBH(){
        Entitlement ent = [SELECT Id, BusinessHoursId FROM Entitlement WHERE Name = :label.Care_Default_Entitlement_name];
        
        Test.startTest();
        Case testCase = new Case();
        testCase.recordtypeid=Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        testCase.Type__c='Complaint';
        testCase.Sub_Type__c = 'Standard Complaint';
        testCase.Origin = 'Email - klagebehandling@tdc.dk';
        testCase.EntitlementId = ent.Id;
        insert testCase;
        Test.stopTest();
               
        //Move the status around for testCase and see the elapsed time business hours being set (it's gonna be set to zero)
        testCase.Status = 'In Progress';
        testCase.Reason_for_missing_Account_Contact__c = 'Other';
        update testCase;
        
        List<Case_Handling_History__c> insertedCHHs=[SELECT Id, Elapsed_Time_BusinessHours_Mins__c
                                                     FROM Case_Handling_History__c
                                                     WHERE Case__c=:testCase.Id];
        
		//Test the elapsed time is set (is not null), for the first case handling history
		system.assert(insertedCHHs.size() > 0);
        system.assertNotEquals(null, insertedCHHs.get(0).Elapsed_Time_BusinessHours_Mins__c);
    }
}