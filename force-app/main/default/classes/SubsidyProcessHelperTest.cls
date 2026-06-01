/*****************************************************************
*   Author  :Abhilash P G
*   Date    :10/Nov/2020
*   Purpose :Test class for SubsidyProcessHelper.
*   **
*  Mads Dupont Heidemann
*  
********************************************************************/
@IsTest 
private class SubsidyProcessHelperTest {

    @TestSetup
    static void makeData(){ 
        
        //Test users with Non Admin profile
        List<Profile> profileId = [SELECT Id FROM Profile WHERE Name = 'TDC: Standard User'];
        List<User> nonAdminUsersWithProfileId = TestDataFactory.createUserRecords(2, profileId[0].Id);
        insert nonAdminUsersWithProfileId;

        Id pricebookId = Test.getStandardPricebookId();
        List<Account> createAccounts = TestDataFactory.createNewAccount(1);
        for(Account acc: createAccounts){
            acc.UltimateMotherKIS__c = '1234';
            acc.Inactive__c =false;
            acc.Order_Entitlement_Token__c = 'Hest';
            acc.Segment_Level2__c = 'B';
        }
        insert createAccounts;

        //create new contact
        String contactRecordTypeId = String.valueOf(Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId());
        List<Contact> contactList = TestDataFactory.createContactRecords(createAccounts, contactRecordTypeId, 1);
        insert contactList;

        List<Opportunity> createoppys = TestDataFactory.createNewOpportunity(3);
        for(Opportunity opp :createoppys){
            opp.AccountId = createAccounts[0].Id;
            opp.Old_ACV_value__c = 1;
            opp.Duration__c = 24;
            opp.WOW_Categorization__c = 'Standard';
            opp.Pricebook2Id = pricebookId;
            opp.subsidyCreated__c = false;
        }
        insert createoppys;

        List<Contract> createContracts = TestDataFactory.createActiveContract(createAccounts[0].Id,createoppys[0].Opportunity_Number__c,'IoT');
        createoppys[0].ContractId = createContracts[0].Id;
        update createoppys;
        Test.startTest();
        List<Product2> Products = TestDataFactory.createProduct(1);
        Products[0].Name = 'MOBIL BASIS 40GB';
        Products[0].Product_Number__c = '3233623';
        Products[0].IsActive = true;
        Products[0].UnitProfitibilityPrice__c=110;
        Products[0].CalculationUserLicens__c=true;
        insert Products;

        List<PricebookEntry> PBEntry = [SELECT Id, UnitPrice, IsActive, Pricebook2Id FROM PricebookEntry];
        PBEntry[0].IsActive = true;
        update PBEntry;

        OpportunityLineItem oli = new OpportunityLineItem();
            oli.opportunityid = createoppys[0].id;
            oli.unitPrice = 5000;
            oli.Quantity = 1;
            oli.Duration__c = 36;
            oli.Quantity_Reporting__c = 2;
            oli.Recurring_Charge__c = 1000;
            oli.Sales_Price__c = 1000;
            oli.PricebookEntryId = PBEntry[0].id;
            oli.Product2Id = Products[0].id;
        insert oli;

        // Create Subsidy and Subsidy lines
         // Create test subsidy line items
         Subsidy__c subsidy = new Subsidy__c();
         subsidy.Opportunity__c = createoppys[1].id;
         subsidy.Contract_Start_Date__c = Date.today();
         subsidy.Contract_duration__c = '3';
         subsidy.Partner__c = 'Team Jylland';  
         insert subsidy;

        String subsidySMBRecordType = String.valueOf(Schema.SObjectType.Subsidy_Line_Item__c.getRecordTypeInfosByDeveloperName().get('Subsidy_Line_Item_SMB').getRecordTypeId());
         List<Subsidy_Line_Item__c> subsidyLineItems = new List<Subsidy_Line_Item__c>();
         for (Integer i = 0; i < 5; i++) {
             subsidyLineItems.add(new Subsidy_Line_Item__c(
                 Terminaltilskud__c = subsidy.Id,
                 RecordTypeId = subsidySMBRecordType
                 ));
         }
         insert subsidyLineItems;

        Test.stopTest();
    }

    @IsTest
    static void testpreventDeleteOfSubsidyLineItemsForNonAdminProfiles(){

        Boolean exceptionThrown = false;

        List<User> myNonAdminUser = [SELECT Id from User];
        System.runAs(myNonAdminUser[0]) {
            List<Subsidy_Line_Item__c> subsidyLineItems = [
                SELECT Id, Name 
                FROM Subsidy_Line_Item__c
                LIMIT 2
            ];

            try {
                Test.startTest();
                SubsidyProcessHelper.preventDeleteOfSubsidyLineItems(subsidyLineItems);
                Test.stopTest();
            } catch (Exception e) {
                exceptionThrown = true;
                Boolean expectedExceptionThrown =  (e.getMessage().contains('Subsidy line items cannot be deleted for SMB Subsidies')) ? true : false; 
                //System.AssertEquals(true, expectedExceptionThrown, e.getMessage()); 
                Assert.areEqual(true, expectedExceptionThrown, e.getMessage()); 
            }
        }
    }
  
    @IsTest
    static void testCreateSubsidyWithProducts(){
        Opportunity srcOpp = [Select Id,AccountId, Opportunity_Number__c, CreatedDate from Opportunity LIMIT 1];
        System.debug('srcOpp: ' + srcOpp);

        Boolean newConfig=false;
        Date cuteOffDateForSubsidy = Date.valueOf(System.Label.SubsidyCuteOffdate);

        Recordtype SMBRecType = [select Id,DeveloperName from recordtype where SobjectType = 'Subsidy__c' and DeveloperName = 'Subsidy_SMB_Customers' LIMIT 1 ];
        Recordtype lineItemRecType = [select Id,DeveloperName from recordtype where SobjectType = 'Subsidy_Line_Item__c' and DeveloperName = 'Subsidy_Line_Item_SMB' LIMIT 1];

        Subsidy_SMB_Config__c SMBsettings = Subsidy_SMB_Config__c.getOrgDefaults();
        SMBsettings.Non_Standard_Subsidy_24_month__c = 20;
        SMBsettings.Non_Standard_Subsidy_36_month__c = 27;
        SMBsettings.Standard_Subsidy_24_month__c = 15 ;
        SMBsettings.Standard_Subsidy_36_month__c = 27;
        SMBsettings.Standard_Subsidy_ACV_Limit__c = 300000;
        SMBsettings.Standard_Subsidy_Subscription_Limit__c = 80;
        insert SMBsettings;

        Subsidy_SMB_Config_new__c SMBsettingsNew = Subsidy_SMB_Config_new__c.getOrgDefaults();
        SMBsettingsNew.Non_Standard_Subsidy_24_month__c = 20;
        SMBsettingsNew.Non_Standard_Subsidy_36_month__c = 25;
        SMBsettingsNew.Standard_Subsidy_24_month__c = 15 ;
        SMBsettingsNew.Standard_Subsidy_36_month__c = 25;
        SMBsettingsNew.Standard_Subsidy_ACV_Limit__c = 300000;
        SMBsettingsNew.Standard_Subsidy_Subscription_Limit__c = 80;
        insert SMBsettingsNew;

        if(cuteOffDateForSubsidy>srcOpp.CreatedDate) {
            newConfig = false;
        } else {
            newConfig = true;
        }

        Subsidy__c subs = new Subsidy__c();
        subs.Account_Name__c = srcOpp.AccountId;
        subs.Opportunity__c = srcOpp.Id;
        subs.Contract_Start_Date__c = Date.today();
        subs.Contract_duration__c = '3';
        subs.RecordtypeId = SMBRecType.Id;
        subs.Extraordinary_Subsidy__c = 1000;
        subs.Partner__c = 'TDC Erhvervscenter Aarhus';
        insert subs;
        
        List<Subsidy_Line_Item__c> sliItems = [Select Id,Terminaltilskud__c,Nr_of_Subscriptions__c,Subscription_Type__c,
                                               Product_Price__c,Standard_Subsidy_Limit__c,Non_Standard_Subsidy_Limit__c,Product_Number__c, Subsidy_Per_Subscription__c
                                               from Subsidy_Line_Item__c where Terminaltilskud__c = :subs.Id];
        
        System.debug('sliItems: ' + sliItems);

        Assert.areEqual(1,sliItems.size(),'Subsidy line item creation issue.');
        Assert.areEqual(sliItems[0].Nr_of_Subscriptions__c,2,'No of Subscription is wrong');
        Assert.areEqual(sliItems[0].Subscription_Type__c,'MOBIL BASIS 40GB','Product name is wrong');
        Assert.areEqual(sliItems[0].Product_Price__c,6000,'Product price is wrong');

        if(newConfig){
            Assert.areEqual(sliItems[0].Standard_Subsidy_Limit__c.setScale(2),3000,'Standard Subsidy is wrong');
            Assert.areEqual(sliItems[0].Non_Standard_Subsidy_Limit__c.setScale(2),3000,'Non Standard Subsidy is wrong');
        } else {
            Assert.areEqual(sliItems[0].Standard_Subsidy_Limit__c.setScale(2),3240,'Standard Subsidy is wrong');
            Assert.areEqual(sliItems[0].Non_Standard_Subsidy_Limit__c.setScale(2),3240,'Non Standard Subsidy is wrong');
        }
        
        Test.startTest();

        // Add New product
        Product2 pro=new Product2(name ='MOBIL PROFESSIONEL 50GB',IsActive=true,Product_Number__c ='3233616',UnitProfitibilityPrice__c=140,CalculationUserLicens__c=true);
        insert pro;

        Id standardPb = Test.getStandardPricebookId();
        PriceBookEntry pbeStandard=[Select Id from PriceBookEntry where Pricebook2Id = :standardPb  and product2Id = :pro.Id and isActive = true];
        
        OpportunityLineItem oli2 = new OpportunityLineItem();
        oli2.opportunityid = srcOpp.id;
        oli2.unitPrice = 200;
        oli2.Quantity = 1;
        oli2.Duration__c = 24;
        oli2.Quantity_Reporting__c = 2;
        oli2.Recurring_Charge__c = 2000;
        oli2.Sales_Price__c = 1000;
        oli2.PricebookEntryId = pbeStandard.id;
        oli2.Product2Id = pro.id;
        insert oli2;

        List<Subsidy_Line_Item__c> sliItemsUpdated = [Select Id,Standard_Subsidy_Limit__c,Non_Standard_Subsidy_Limit__c, Subsidy_Per_Subscription__c from Subsidy_Line_Item__c where Terminaltilskud__c = :subs.Id];
        System.debug('sliItemsUpdate: ' + sliItemsUpdated);

        Assert.areEqual(sliItemsUpdated.size(),2,'Subsidy line item creation issue.');

        // Set Final Subsidy Amount
        subs.Final_Subsidy_Amount__c = 100;
        update subs;
        
        Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
        app.setObjectId(subs.id);
        Approval.ProcessResult result = Approval.process(app);

        List<Subsidy_Line_Item__c> sliItemsUpdate2 = [Select Id,Standard_Subsidy_Limit__c,Non_Standard_Subsidy_Limit__c, Subsidy_Per_Subscription__c from Subsidy_Line_Item__c where Terminaltilskud__c = :subs.Id];
        Subsidy__c subsidyApproved = [Select id,Status__c,Final_Subsidy_Amount__c from Subsidy__c where Id = :subs.id];
        
        Test.stopTest();

        Assert.isNotNull(sliItemsUpdate2[0].Subsidy_Per_Subscription__c,'Subsidy per subscription not calculated');
        Assert.areEqual(subsidyApproved.Status__c,'Approved','Subsidy not approved');
        
    }
    
    @istest
    static void testCreateSubsidyFulfillmentItems(){
        Opportunity srcOpp = [Select Id,AccountId, Opportunity_Number__c from Opportunity LIMIT 1];

        Recordtype SMBRecType = [select Id,DeveloperName from recordtype where SobjectType = 'Subsidy__c' and DeveloperName = 'Subsidy_SMB_Customers' LIMIT 1 ];
        Recordtype lineItemRecType = [select Id,DeveloperName from recordtype where SobjectType = 'Subsidy_Line_Item__c' and DeveloperName = 'Subsidy_Line_Item_SMB' LIMIT 1];
        Subsidy_SMB_Config__c SMBsettings = Subsidy_SMB_Config__c.getOrgDefaults();
        SMBsettings.Non_Standard_Subsidy_24_month__c = 20;
        SMBsettings.Non_Standard_Subsidy_36_month__c = 30;
        SMBsettings.Standard_Subsidy_24_month__c = 15 ;
        SMBsettings.Standard_Subsidy_36_month__c = 25;
        SMBsettings.Standard_Subsidy_ACV_Limit__c = 300000;
        SMBsettings.Standard_Subsidy_Subscription_Limit__c = 80;
        insert SMBsettings;
		
        Subsidy__c subs = new Subsidy__c();
        subs.Account_Name__c = srcOpp.AccountId;
        subs.Opportunity__c = srcOpp.Id;
        subs.Contract_Start_Date__c = Date.today();
        subs.Contract_duration__c = '3';
        subs.RecordtypeId = SMBRecType.Id;
        subs.Partner__c = 'TDC Erhvervscenter Aarhus';
        subs.Extraordinary_Subsidy__c = 1000;
        insert subs;
        
        subs.Final_Subsidy_Amount__c = 100;
        update subs;
        
        Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
        app.setObjectId(subs.id);
        Approval.ProcessResult result = Approval.process(app);
        Test.startTest();   
		Opportunity Oppy = [Select Id,StageName,ContractId,Opportunity_Number__c, subsidyCreated__c from Opportunity LIMIT 1];
        Oppy.StageName = 'Closed Won';
        Update Oppy;
        subs.Status__c = 'Fulfilled';
        update subs;

        Id rectypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Subsidy_Line_Item__c', 'Subsidy_Line_Item_Fulfillment');
        List<Subsidy_Line_Item__c> sliItemsUpdate2 = [Select recordtype.Name,Id,Subsidy_Per_Subscription__c from Subsidy_Line_Item__c where Terminaltilskud__c = :subs.Id
                                                     AND recordtypeId =: rectypeId ];
      
        //system.assertEquals(sliItemsUpdate2.size(),1,'Fulfillment subsidies not created correctly');
        Assert.areEqual(sliItemsUpdate2.size(),1,'Fulfillment subsidies not created correctly');
        
        Contract Contr = [Select Id,Status,SourceOpportunity__c from Contract WHERE Id=: Oppy.ContractId LIMIT 1];
        Contr.SourceOpportunity__c = Oppy.Opportunity_Number__c;
        Contr.Status = 'Terminated';
        update Contr;
        
        Subsidy__c subsUpdateCheck = [Select Id,Status__c,Contract_duration__c,Final_Subsidy_Amount__c from Subsidy__c WHERE Partner__c = 'TDC Erhvervscenter Aarhus' LIMIT 1];
        Test.stopTest();
        //system.assertEquals(subsUpdateCheck.Status__c,'Contract Terminated','Subsidy not updated!');
        Assert.areEqual(subsUpdateCheck.Status__c,'Contract Terminated','Subsidy not updated!');
    }
    
    @istest
    static void testCreateSubsidyFulfillmentItemsMoreThan30000(){
        
        Opportunity srcOpp = [Select Id,AccountId, Opportunity_Number__c from Opportunity LIMIT 1];

        Recordtype SMBRecType = [select Id,DeveloperName from recordtype where SobjectType = 'Subsidy__c' and DeveloperName = 'Subsidy_SMB_Customers' LIMIT 1 ];
        Recordtype lineItemRecType = [select Id,DeveloperName from recordtype where SobjectType = 'Subsidy_Line_Item__c' and DeveloperName = 'Subsidy_Line_Item_SMB' LIMIT 1];
        Subsidy_SMB_Config__c SMBsettings = Subsidy_SMB_Config__c.getOrgDefaults();
        SMBsettings.Non_Standard_Subsidy_24_month__c = 20;
        SMBsettings.Non_Standard_Subsidy_36_month__c = 30;
        SMBsettings.Standard_Subsidy_24_month__c = 15 ;
        SMBsettings.Standard_Subsidy_36_month__c = 25;
        SMBsettings.Standard_Subsidy_ACV_Limit__c = 300000;
        SMBsettings.Standard_Subsidy_Subscription_Limit__c = 80;
        insert SMBsettings;
		
        Subsidy__c subs = new Subsidy__c();
        subs.Account_Name__c = srcOpp.AccountId;
        subs.Opportunity__c = srcOpp.Id;
        subs.Contract_Start_Date__c = Date.today();
        subs.Contract_duration__c = '3';
        subs.RecordtypeId = SMBRecType.Id;
        subs.Partner__c = 'TDC Erhvervscenter Aarhus';
        subs.Extraordinary_Subsidy__c = 1000;
        insert subs;
        
        subs.Final_Subsidy_Amount__c = 100;
        update subs;
        
        Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
        app.setObjectId(subs.id);
        Approval.ProcessResult result = Approval.process(app);
        Test.startTest();   
		Opportunity Oppy = [Select Id,StageName,ContractId,Opportunity_Number__c, subsidyCreated__c from Opportunity LIMIT 1];
        Oppy.StageName = 'Closed Won';
        Update Oppy;
        subs.Status__c = 'Fulfilled';
        Id rectypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Subsidy_Line_Item__c', 'Subsidy_Line_Item_Fulfillment');
        update subs;
        List<Subsidy_Line_Item__c> sliItemsUpdate2 = [Select recordtype.Name,Id,Subsidy_Per_Subscription__c from Subsidy_Line_Item__c where Terminaltilskud__c = :subs.Id
                                                     AND recordtypeId =: rectypeId ];
      
        //system.assertEquals(sliItemsUpdate2.size(),1,'Fulfillment subsidies not created correctly');
        Assert.areEqual(sliItemsUpdate2.size(),1,'Fulfillment subsidies not created correctly');
        
        Contract Contr = [Select Id,Status,SourceOpportunity__c from Contract WHERE Id=: Oppy.ContractId LIMIT 1];
        Contr.SourceOpportunity__c = Oppy.Opportunity_Number__c;
        Contr.Status = 'Terminated';
        update Contr;
        
        Subsidy__c subsUpdateCheck = [Select Id,Status__c,Contract_duration__c,Final_Subsidy_Amount__c from Subsidy__c WHERE Partner__c = 'TDC Erhvervscenter Aarhus' LIMIT 1];
        Test.stopTest();
       
        Assert.areEqual(subsUpdateCheck.Status__c,'Contract Terminated','Subsidy not updated!');
    }

   
    @istest
    static void testCreateSubsidyFulfillmentItemsShortContract(){
        
        Opportunity srcOpp = [Select Id,AccountId, Opportunity_Number__c from Opportunity LIMIT 1];
        Recordtype SMBRecType = [select Id,DeveloperName from recordtype where SobjectType = 'Subsidy__c' and DeveloperName = 'Subsidy_SMB_Customers' LIMIT 1 ];
        Recordtype lineItemRecType = [select Id,DeveloperName from recordtype where SobjectType = 'Subsidy_Line_Item__c' and DeveloperName = 'Subsidy_Line_Item_SMB' LIMIT 1];
        Subsidy_SMB_Config__c SMBsettings = Subsidy_SMB_Config__c.getOrgDefaults();
        SMBsettings.Non_Standard_Subsidy_24_month__c = 20;
        SMBsettings.Non_Standard_Subsidy_36_month__c = 30;
        SMBsettings.Standard_Subsidy_24_month__c = 15 ;
        SMBsettings.Standard_Subsidy_36_month__c = 25;
        SMBsettings.Standard_Subsidy_ACV_Limit__c = 300000;
        SMBsettings.Standard_Subsidy_Subscription_Limit__c = 80;
        insert SMBsettings;

        Subsidy__c subs = new Subsidy__c();
        subs.Account_Name__c = srcOpp.AccountId;
        subs.Opportunity__c = srcOpp.Id;
        subs.Contract_Start_Date__c = Date.today();
        subs.Contract_duration__c = '3';
        subs.RecordtypeId = SMBRecType.Id;
        subs.Partner__c = 'TDC Erhvervscenter Aarhus';
        subs.Extraordinary_Subsidy__c = 1000;
        insert subs;
        
        subs.Final_Subsidy_Amount__c = 100;
        subs.Contract_duration__c = '2';
        update subs;
        
        Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
        app.setObjectId(subs.id);
        Approval.ProcessResult result = Approval.process(app);
        Test.startTest();
		Opportunity Oppy = [Select Id,StageName,ContractId from Opportunity LIMIT 1];
        Oppy.StageName = 'Closed Won';
        
        Update Oppy;
        
        subs.Status__c = 'Fulfilled';
        Id rectypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Subsidy_Line_Item__c', 'Subsidy_Line_Item_Fulfillment');
        update subs;
        List<Subsidy_Line_Item__c> sliItemsUpdate2 = [Select recordtype.Name,Id,Subsidy_Per_Subscription__c from Subsidy_Line_Item__c where Terminaltilskud__c = :subs.Id
                                                     AND recordtypeId =: rectypeId ];
      	test.stopTest();
        Assert.areEqual(sliItemsUpdate2.size(),1,'Fulfillment subsidies not created correctly!'); 
    }
    
	@istest
    static void testDeleteSubsidyItemOnOLIDeleteTest(){
        
        OpportunityLineItem oli = [Select id, Opportunity.Id from OpportunityLineItem LIMIT 1];
        Id myOpp = oli.Opportunity.Id;
        Map<Id, OpportunityLineItem> oliDeleted = new Map<Id, OpportunityLineItem>{ oli.Id => oli };

        Test.startTest();
        SubsidyProcessHelper.deleteSubsidyLineItemOnOLIDelete(oliDeleted);
        Test.stopTest();
        
        List<Subsidy_Line_Item__c> sliListAfterOLIDelete = [Select Id, Terminaltilskud__r.Opportunity__c from Subsidy_Line_Item__c WHERE Terminaltilskud__r.Opportunity__c=: myOpp];
        Assert.areEqual(0, sliListAfterOLIDelete.size(), 'Subsidy Line Item should be deleted.');


    }

}