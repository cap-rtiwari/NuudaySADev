/*********************************************************************************
* @author: Carsten Stage
* @date: 15-11-2019
*
*
*@test class: ServiceListViewTest 
*@purpose: SFT-2556. This class is testing that service cases are visible in only the correct service list views. 
* Before running this make sure the queries are correct because thay are not loaded dynamically at runtime
*
*
****************************************************************************************/
@isTest
class ServiceListViewTest {
	
    //inner class to ensure reuse of query strings between the apex test class methods. Consider to fetch the query strings dynamically with REST API calls
    class ListViewQueries{
    	String complaintListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND status not in (\'Waiting\', \'Closed\') AND type__c = \'Complaint\' ';
        String eBillingFejllisterListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND status not in (\'Waiting\', \'Closed\') AND type__c = \'E-billing\' AND sub_type__c = \'OIO/EDI Error Lists\' ';
        String eBillingTestListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND status not in (\'Waiting\', \'Closed\') AND type__c = \'E-billing\'AND sub_type__c = \'OIO/EDI+Test\' ';
        String errorListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND status not in (\'Waiting\', \'Closed\') AND type__c = \'Error\' AND sub_type__c = \'Standard Error\' ';
        String errorFASFallbackListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND status not in (\'Waiting\', \'Closed\') AND type__c = \'Error\' AND sub_type__c = \'FAS Fallback\' ';
        String errorSSOListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND status not in (\'Waiting\', \'Closed\') AND type__c = \'Error\' AND sub_type__c = \'SSO\' ';
        String selfServiceContentListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND status not in (\'Waiting\', \'Closed\') AND type__c = \'Inquiry\' AND sub_type__c = \'Selfservice\' ';
        String visiteringListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND status not in (\'Waiting\', \'Closed\') AND (sub_type__c = \'Unknown\' OR (type__c = \'Inquiry\' AND sub_type__c = \'Standard Inquiry\' AND case.account.name = \'\' AND reason_for_missing_account_contact__c not in (\'Debt collection\',\'Administrative task\',\'Missing Information\',\'Other\')))';   
		String JNDataListViewQuery ='SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND status not in (\'Waiting\', \'Closed\') AND special_agreement__c =\'JN Data\' AND case.account.Segment_Level2__c = \'KA\' AND ((type__c = \'Billing\' AND sub_type__c = \'Enterprise\') OR  (type__c = \'Inquiry\' AND sub_type__c = \'Standard Inquiry\'))';
        String SKIPAListViewQuery ='SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND status not in (\'Waiting\', \'Closed\') AND (special_agreement__c =\'Non-public SKI\' OR segment_type__c LIKE \'X%\') AND case.account.Segment_Level2__c = \'KA\' AND ((type__c = \'Billing\' AND sub_type__c = \'Enterprise\') OR (type__c = \'Inquiry\' AND sub_type__c = \'Standard Inquiry\'))';
        String SPOCListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND status not in (\'Waiting\', \'Closed\') AND special_agreement__c =\'SPOC\' AND case.account.Segment_Level2__c = \'KA\' AND ((type__c = \'Billing\' AND sub_type__c = \'Enterprise\') OR (type__c = \'Inquiry\' AND sub_type__c = \'Standard Inquiry\'))';
		String serviceSimpleBusinessSolutionsListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND status not in (\'Waiting\', \'Closed\') AND ((type__c = \'Billing\' AND sub_type__c = \'Simple\') OR (type__c = \'Inquiry\' AND sub_type__c = \'Standard Inquiry\' AND case.account.Segment_Level2__c != \'KA\' AND (case.account.name !=\'\' OR (reason_for_missing_account_contact__c != \'\' AND case.account.name=\'\'))))';
        String serviceSimpleEnterpriseSolutionsListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND status not in (\'Waiting\', \'Closed\') AND case.account.Segment_Level2__c = \'KA\' AND special_agreement__c =\'\' AND(NOT segment_type__c LIKE \'X%\') AND ((type__c = \'Billing\' AND sub_type__c = \'Enterprise\') OR (type__c = \'Inquiry\' AND sub_type__c = \'Standard Inquiry\'))'; 
		String TOFOServiceListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND secret_case__c = true AND status != \'Closed\' ';
		String CHBillingEnterpriseListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND type__c = \'Billing\' AND sub_type__c = \'Complex\' AND case.account.Segment_Level2__c = \'KA\' AND status not in (\'Waiting\', \'Closed\')   ';
		String CHBillingBusinessSolutionsListViewQuery = 'SELECT CaseNumber FROM Case WHERE Care_Optimization__c = true AND type__c = \'Billing\' AND sub_type__c = \'Complex\' AND case.account.Segment_Level2__c != \'KA\' AND status not in (\'Waiting\', \'Closed\') ';
    }
    
    @TestSetup
    static void makeData(){
        //create dummy account
        Account dummyAcc=new Account();
        dummyAcc.Name=Label.Dummy_Account_Name;
		dummyAcc.Segment_Level2__c = 'KA';
        insert dummyAcc;
        //create Entitlement
        List<Account> dummyAccList = New List<Account>();
        dummyAccList.add(dummyAcc);
        List<Entitlement> entitlementList = TestDataFactory.createEntitlementRecords(dummyAccList, 
                                                             'complaint baseline sla process',
                                                             'Complaint', 
                                                             '', 
                                                             'TDC Business Hours');
        insert entitlementList;
        //create new accounts - [0] normal, [1] secret
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(5, accountRecordTypeId, 'KA');
		
        //add account for BS
        accountList.add(new Account(Name='TestBusinessSolutionsAccount', RecordTypeId = accountRecordTypeId, Segment_Level2__c = 'B'));	
        
        //add account for BS with JN Data
        Account bSwithJN = new Account(Name='TestBusinessSolutionsAccountJN', RecordTypeId = accountRecordTypeId, Segment_Level2__c = 'B');	
		bSwithJN.Special_agreement__c = 'JN Data';
        accountList.add(bSwithJN);
        
        //make 2nd Account secret
        accountList[1].Secret_Account__c = true;

        //make 3rd account JN Data
        accountList[2].Special_agreement__c = 'JN Data';

        //make 4th account SKI/PA and segment_type staring with X
        accountList[3].Special_agreement__c = 'Non-public SKI';
        accountList[3].Segment_type__c = 'X4646';

        //make 5th account SPOC
        accountList[4].Special_agreement__c = 'SPOC';

        insert accountList;
        //create new contact
        String contactRecordTypeId = String.valueOf(Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId());
        List<Contact> contactList = TestDataFactory.createContactRecords(accountList, contactRecordTypeId, 1);
        insert contactList;
    }

   	//List view "CH: Billing Enterprise"
    @isTest static void testBillingEnterpriseServiceListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Billing';
        caseList[0].sub_type__c='Complex';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false and Segment_Level2__c = 'KA' AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute quesries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
   		List<Case> CHBillingEnterpriseContent = Database.query(queries.CHBillingEnterpriseListViewQuery);
   		List<Case> CHBillingBusinessSolutionsContent = Database.query(queries.CHBillingBusinessSolutionsListViewQuery);
            
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
        system.assertEquals(1, CHBillingEnterpriseContent.size());
        system.assertEquals(0, CHBillingBusinessSolutionsContent.size());
    }
    
       	//List view "CH: Billing Business Solutions"
    @isTest static void testBillingBusinessSolutionsServiceListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Billing';
        caseList[0].sub_type__c='Complex';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false and Segment_Level2__c = 'B' AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
   		List<Case> CHBillingEnterpriseContent = Database.query(queries.CHBillingEnterpriseListViewQuery);
   		List<Case> CHBillingBusinessSolutionsContent = Database.query(queries.CHBillingBusinessSolutionsListViewQuery);
            
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
        system.assertEquals(0, CHBillingEnterpriseContent.size());
        system.assertEquals(1, CHBillingBusinessSolutionsContent.size());

    }

    
/*
    @isTest static void testTOFOServiceListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Complaint';
        caseList[0].sub_type__c='Standard Complaint';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = true AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for TOFO list view only. Sharing rules will take care of removing from other views when the user don't have access to secret cases 
        ListViewQueries queries = new ListViewQueries();
   		List<Case> TOFOServiceContent = Database.query(queries.TOFOServiceListViewQuery);

        system.assertEquals(1, TOFOServiceContent.size());
    }
       
	//List view "S: Complaints"
    @isTest static void testComplaintListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Complaint';
        caseList[0].sub_type__c='Standard Complaint';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute quesries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
            
        System.debug('Value of complaintListViewContent: '+ complaintContent);
        System.debug('Value of eBillingFejllisterContent: '+ eBillingFejllisterContent);
        System.debug('Value of eBillingTestContent: '+ eBillingTestContent);
        System.debug('Value of errorContent: '+ errorContent);
        System.debug('Value of errorFASFallbackContent: '+ errorFASFallbackContent);
        System.debug('Value of errorSSOContent: '+ errorSSOContent);
        System.debug('Value of selfServiceContent: '+ selfServiceContent);
        System.debug('Value of visiteringContent: '+ visiteringContent);
        System.debug('Value of JNDataContent: '+ JNDataContent);
        System.debug('Value of SKIPAContent: '+ SKIPAContent);
        System.debug('Value of SPOCContent: '+ SPOCContent);
        System.debug('Value of serviceSimpleBusinessSolutionsContent: '+ serviceSimpleBusinessSolutionsContent);
        System.debug('Value of serviceSimpleEnterpriseSolutionsContent: '+ serviceSimpleEnterpriseSolutionsContent);
        
        system.assertEquals(1, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
    }

	//List view "S: Error"
    @isTest static void testErrorListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Error';
        caseList[0].sub_type__c='Standard Error';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute quesries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
            
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(1, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
    }

	//List view "S: Error - SSO"
    @isTest static void testErrorSSOListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Error';
        caseList[0].sub_type__c='SSO';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute quesries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);            
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(1, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
    }

	//List view "S: Error - FAS Fallback"
    @isTest static void testErrorFASFallbackListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Error';
        caseList[0].sub_type__c='FAS Fallback';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute quesries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(1, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
    }
    

	//List view "S: E-billing OIO/EDI Fejllister"
    @isTest static void testEBillingFejllisterListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='E-billing';
        caseList[0].sub_type__c='OIO/EDI Error Lists';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute quesries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(1, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
    }

    //List view "S: E-billing OIO/EDI+Test"
    @isTest static void testEBillingTestListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='E-billing';
        caseList[0].sub_type__c='OIO/EDI+Test';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute quesries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(1, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
    }

    //List view "S: Selvbetjening"
    @isTest static void testSelfserviceListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Inquiry';
        caseList[0].sub_type__c='Selfservice';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(1, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
    }


    
    //List view "S: Visitering"
    @isTest static void testVisiteringListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Unknown';
        caseList[0].sub_type__c='Unknown';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(1, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());

        //no account
        caseList[0].status='In Progress';
        caseList[0].type__c='Inquiry';
        caseList[0].sub_type__c='Standard Inquiry';
        //caseList[0].reason_for_missing_account_contact__c = 'Other'; 
        //caseList[0].AccountId = null;
        //caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        queries = new ListViewQueries();
   		complaintContent = Database.query(queries.complaintListViewQuery);
   		eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		errorContent = Database.query(queries.errorListViewQuery);
   		errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		visiteringContent = Database.query(queries.visiteringListViewQuery);
   		JNDataContent = Database.query(queries.JNDataListViewQuery);
   		SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		SPOCContent = Database.query(queries.SPOCListViewQuery);
   		serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(1, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
    }

	//List view "S: JN Data"
    @isTest static void testJNDataListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Billing';
        caseList[0].sub_type__c='Enterprise';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Special_agreement__c = 'JN Data' and Segment_Level2__c = 'KA' AND Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(1, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());

        caseList[0].type__c='Inquiry';
        caseList[0].sub_type__c='Standard Inquiry';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Special_agreement__c = 'JN Data' and Segment_Level2__c = 'KA' AND Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        queries = new ListViewQueries();
   		complaintContent = Database.query(queries.complaintListViewQuery);
   		eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		errorContent = Database.query(queries.errorListViewQuery);
   		errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		visiteringContent = Database.query(queries.visiteringListViewQuery);
   		JNDataContent = Database.query(queries.JNDataListViewQuery);
   		SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		SPOCContent = Database.query(queries.SPOCListViewQuery);
   		serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(1, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
    }

    //List view "S: SPOC"
    @isTest static void testSPOCListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Billing';
        caseList[0].sub_type__c='Enterprise';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Special_agreement__c = 'SPOC' and Segment_Level2__c = 'KA' AND Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(1, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());

        caseList[0].type__c='Inquiry';
        caseList[0].sub_type__c='Standard Inquiry';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Special_agreement__c = 'SPOC' and Segment_Level2__c = 'KA' AND Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        queries = new ListViewQueries();
   		complaintContent = Database.query(queries.complaintListViewQuery);
   		eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		errorContent = Database.query(queries.errorListViewQuery);
   		errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		visiteringContent = Database.query(queries.visiteringListViewQuery);
   		JNDataContent = Database.query(queries.JNDataListViewQuery);
   		SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		SPOCContent = Database.query(queries.SPOCListViewQuery);
   		serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(1, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
    }

    //List view "S: SKI/PA"
    @isTest static void testSKIPAListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Billing';
        caseList[0].sub_type__c='Enterprise';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Special_agreement__c = 'Non-public SKI' and Segment_Level2__c = 'KA' AND Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(1, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());

        caseList[0].type__c='Inquiry';
        caseList[0].sub_type__c='Standard Inquiry';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Special_agreement__c = 'Non-public SKI' and Segment_Level2__c = 'KA' AND Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        queries = new ListViewQueries();
   		complaintContent = Database.query(queries.complaintListViewQuery);
   		eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		errorContent = Database.query(queries.errorListViewQuery);
   		errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		visiteringContent = Database.query(queries.visiteringListViewQuery);
   		JNDataContent = Database.query(queries.JNDataListViewQuery);
   		SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		SPOCContent = Database.query(queries.SPOCListViewQuery);
   		serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(1, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
    }

    //List view "S: SKI/PA"
    @isTest static void testSKIPAwithXListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Billing';
        caseList[0].sub_type__c='Enterprise';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Segment_type__c like 'X%' and Segment_Level2__c = 'KA' AND Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(1, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());

        caseList[0].type__c='Inquiry';
        caseList[0].sub_type__c='Standard Inquiry';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Segment_type__c like 'X%' and Segment_Level2__c = 'KA' AND Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        queries = new ListViewQueries();
   		complaintContent = Database.query(queries.complaintListViewQuery);
   		eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		errorContent = Database.query(queries.errorListViewQuery);
   		errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		visiteringContent = Database.query(queries.visiteringListViewQuery);
   		JNDataContent = Database.query(queries.JNDataListViewQuery);
   		SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		SPOCContent = Database.query(queries.SPOCListViewQuery);
   		serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(1, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
    }

	//List view "S: Service Simple Enterprise Solutions"
    @isTest static void testServiceSimpleEnterpriseSolutionsListView(){
        
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        
        caseList[0].status='In Progress';
        caseList[0].type__c='Billing';
        caseList[0].sub_type__c='Enterprise';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false and Segment_Level2__c = 'KA' and special_agreement__c = '' AND (not segment_type__c like 'X%') AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(1, serviceSimpleEnterpriseSolutionsContent.size());

        caseList[0].status='In Progress';
        caseList[0].type__c='Inquiry';
        caseList[0].sub_type__c='Standard Inquiry';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false and Segment_Level2__c = 'KA' and special_agreement__c = '' AND (not segment_type__c like 'X%') AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        queries = new ListViewQueries();
   		complaintContent = Database.query(queries.complaintListViewQuery);
   		eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		errorContent = Database.query(queries.errorListViewQuery);
   		errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		visiteringContent = Database.query(queries.visiteringListViewQuery);
   		JNDataContent = Database.query(queries.JNDataListViewQuery);
   		SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		SPOCContent = Database.query(queries.SPOCListViewQuery);
   		serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(0, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(1, serviceSimpleEnterpriseSolutionsContent.size());
    }

	//List view "S: Service Simple Business Solutions"
    @isTest static void testServiceSimpleBusinessSolutionsListView(){
       
        //create new case and add releated account & contact
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
       
        caseList[0].status='In Progress';
        caseList[0].type__c='Inquiry';
        caseList[0].sub_type__c='Standard Inquiry';
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false and Segment_Level2__c = 'B' and special_agreement__c = '' AND (not segment_type__c like 'X%') AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        ListViewQueries queries = new ListViewQueries();
   		List<Case> complaintContent = Database.query(queries.complaintListViewQuery);
   		List<Case> eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		List<Case> eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		List<Case> errorContent = Database.query(queries.errorListViewQuery);
   		List<Case> errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        List<Case> errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		List<Case> selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		List<Case> visiteringContent = Database.query(queries.visiteringListViewQuery);
   		List<Case> JNDataContent = Database.query(queries.JNDataListViewQuery);
   		List<Case> SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		List<Case> SPOCContent = Database.query(queries.SPOCListViewQuery);
   		List<Case> serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		List<Case> serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(1, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());

        //no account with reason for no account
        caseList[0].status='In Progress';
        caseList[0].type__c='Inquiry';
        caseList[0].sub_type__c='Standard Inquiry';
        caseList[0].reason_for_missing_account_contact__c = 'Other'; 
        caseList[0].AccountId = null;

        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false and Segment_Level2__c = 'B' and special_agreement__c = '' AND (not segment_type__c like 'X%') AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        queries = new ListViewQueries();
   		complaintContent = Database.query(queries.complaintListViewQuery);
   		eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		errorContent = Database.query(queries.errorListViewQuery);
   		errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		visiteringContent = Database.query(queries.visiteringListViewQuery);
   		JNDataContent = Database.query(queries.JNDataListViewQuery);
   		SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		SPOCContent = Database.query(queries.SPOCListViewQuery);
   		serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(1, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());

        caseList[0].status='In Progress';
        caseList[0].type__c='Billing';
        caseList[0].sub_type__c='Simple';
        //according to agreements Business Solutions handle Billing Simple cases for Enterprise Solutions so this is NOT an error:
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false and Segment_Level2__c = 'KA' and special_agreement__c = '' AND (not segment_type__c like 'X%') AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        queries = new ListViewQueries();
   		complaintContent = Database.query(queries.complaintListViewQuery);
   		eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		errorContent = Database.query(queries.errorListViewQuery);
   		errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		visiteringContent = Database.query(queries.visiteringListViewQuery);
   		JNDataContent = Database.query(queries.JNDataListViewQuery);
   		SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		SPOCContent = Database.query(queries.SPOCListViewQuery);
   		serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(1, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());

        caseList[0].status='In Progress';
        caseList[0].type__c='Billing';
        caseList[0].sub_type__c='Simple';
        //special agreement cases for Billing Simple should be placed only in "S: Service Simple Business Solutions" so adding JN Data here is not an error:
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false and Segment_Level2__c = 'B' and special_agreement__c = 'JN Data' AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        update caseList;
        
        //execute queries for all list views
        queries = new ListViewQueries();
   		complaintContent = Database.query(queries.complaintListViewQuery);
   		eBillingFejllisterContent = Database.query(queries.eBillingFejllisterListViewQuery);
   		eBillingTestContent = Database.query(queries.eBillingTestListViewQuery);
   		errorContent = Database.query(queries.errorListViewQuery);
   		errorFASFallbackContent = Database.query(queries.errorFASFallbackListViewQuery);
        errorSSOContent = Database.query(queries.errorSSOListViewQuery);
   		selfServiceContent = Database.query(queries.selfServiceContentListViewQuery);
   		visiteringContent = Database.query(queries.visiteringListViewQuery);
   		JNDataContent = Database.query(queries.JNDataListViewQuery);
   		SKIPAContent = Database.query(queries.SKIPAListViewQuery);
   		SPOCContent = Database.query(queries.SPOCListViewQuery);
   		serviceSimpleBusinessSolutionsContent = Database.query(queries.serviceSimpleBusinessSolutionsListViewQuery);
   		serviceSimpleEnterpriseSolutionsContent = Database.query(queries.serviceSimpleEnterpriseSolutionsListViewQuery);
        
        system.assertEquals(0, complaintContent.size());
        system.assertEquals(0, eBillingFejllisterContent.size());
        system.assertEquals(0, eBillingTestContent.size());
        system.assertEquals(0, errorContent.size());
        system.assertEquals(0, errorFASFallbackContent.size());
        system.assertEquals(0, errorSSOContent.size());
        system.assertEquals(0, selfServiceContent.size());
        system.assertEquals(0, visiteringContent.size());
        system.assertEquals(0, JNDataContent.size());
        system.assertEquals(0, SKIPAContent.size());
        system.assertEquals(0, SPOCContent.size());
        system.assertEquals(1, serviceSimpleBusinessSolutionsContent.size());
        system.assertEquals(0, serviceSimpleEnterpriseSolutionsContent.size());
    }
*/
}