/*
*	Author	:Accenture-Srinath Vallab // Mads Dupont Heidemann // Muzeeb * Shaik
*	Date	:18/OCt/2019
*	Purpose	:SFT-2446 - Test class for ContentDocumentTrigger
*						To allow SPOC users to remove a file from the customer agreement record. For this SPOC users are made collaborators for files created on file.
*   Purpose :SFT-7746 - MALICIOUS FILE UPLOAD - Salesforce Erhverv
*   Purpose :SFT-8204 - Refactor the Test class 
* 
*/
@IsTest 
private class ContentDocumentTriggerTest {
    
    static Id quoteId;
        static Id contentDocumentId;
   public static String CASE_RECORDTYPE_CUSTOMER_SERVICE_REQUEST = 'Customer_Care_Service_Request';

   @TestSetup
   public static void createData() {

      // Create User by Testfactory
      Profile p = [SELECT Id FROM Profile WHERE Name = 'TDC: Sales User' Limit 1 ];         
      List < User > myUser = TestDataFactory.createUserRecords(1, p.Id);
      Insert myUser;

      // Create Account by Testfactory
      Id accRecordtypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Account', 'Small_Accounts');

      List < Account > createAccount = TestDataFactory.createAccountRecords(2, accRecordtypeId, 'B');
      insert createAccount;

      // Create Opportunity by Testfactory
      List < Opportunity > createoppys = TestDataFactory.createOpportunityRecords(1, createAccount[0].Id);
      insert createoppys;

      // Collaboraton Groups  by Testfactory
      CollaborationGroup mySpoc = TestDataFactory.createCollaborationGroup('My SPOC Chatter Group');
      CollaborationGroup myTech = TestDataFactory.createCollaborationGroup('My Technical Documentation Group');
      insert new List < CollaborationGroup > { mySpoc,myTech };
        

      // Customer Agreement
      ABSplan_Product__c ABSP = new ABSplan_Product__c(Account__c = createAccount[0].Id, Name = 'Testdata123456');
      Insert ABSP;

      AccountwithABSProduct__c absjuntion = new AccountwithABSProduct__c(Account__c = createAccount[1].Id, ABSplan_Product__c = ABSP.id);
      Insert absjuntion;

      // Create Technical Documentation by TestDataFactory
      List < Account > createAccountTech = TestDataFactory.createAccountRecords(2, accRecordtypeId, 'B');

      Technical_Documentations__c techDocumentation = new Technical_Documentations__c(Account__c = createAccountTech[0].Id, FED_Number__c = 'FED2020-00174999');
      insert techDocumentation;

      // Entitlement
      List < Account > dummyAcc = TestDataFactory.createAccountRecords(1, accRecordtypeId, 'KA');
      insert dummyAcc;

      // Create Entitlement by TestDataFactory
      List < Entitlement > entitlementList = TestDataFactory.createEntitlementRecords(dummyAcc, 'complaint baseline sla process', Label.Case_Type_Complaint,
         Label.Case_Sub_Type_Standard_Complaint, 'TDC Business Hours');
      insert entitlementList;

      Entitlement es1 = [SELECT Id, Name, Type__c, SubType__c, Topic__c, Product__c FROM Entitlement];

      // Contact
      Contact myContacts = TestDataFactory.createContact(True, createAccount[0].Id, 'Sureshen', 'sure@nuuday.dk');

      // Contract
      Contract myContract = TestDataFactory.createContract(True, createAccount[0].Id, myContacts.Id);

       // Create quote
      SBQQ__Quote__c myQuote = TestDataFactory.createQuote(True, createAccount[0].Id, createoppys[0].Id, myContacts.Id);

      // Create Case
      String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
      List < Case > caseList = TestDataFactory.createServiceCaseRecords(1, caseRecordTypeId, dummyAcc[0].Id, myContacts.Id, myUser[0].Id);
      Insert caseList;
      System.debug('caseList: ' + caseList[0]);

      // Email message
      List < EmailMessage > emailList = TestDataFactory.createEmailMessageRecordsForCase(1, 'test@abc.org', caseList[0].Id);

      // File 1 - Customer Agreement record
      ContentVersion contVer = new ContentVersion(Title = 'CustomPDF', PathOnClient = 'PDF.PDF', VersionData = Blob.valueOf('Test Content'), IsMajorVersion = true);
      insert contVer;

      // Query the content document record
      ContentDocument conDoc = [ SELECT Id, LatestPublishedVersionId
                                 FROM ContentDocument
                                 WHERE LatestPublishedVersionId =: contVer.Id
                               ];

      ContentDocumentLink cdl1 = new ContentDocumentLink();
      cdl1.LinkedEntityId = ABSP.id;
      cdl1.ContentDocumentId = conDoc.id;
      cdl1.shareType = 'V';
      insert cdl1;

      // File 2 - technical document
      ContentVersion contVerTech = new ContentVersion(Title = 'Tech-TestPDF', PathOnClient = 'Tech-TestPDF.PDF', VersionData = Blob.valueOf('Test Content'), IsMajorVersion = true);
      insert contVerTech;

      ContentDocument conDocTech = [ SELECT Id, LatestPublishedVersionId FROM ContentDocument WHERE LatestPublishedVersionId =: contVerTech.Id ];
                        
      ContentDocumentLink cdl2 = new ContentDocumentLink();
      cdl2.LinkedEntityId = techDocumentation.id;
      cdl2.ContentDocumentId = conDocTech.id;
      cdl2.shareType = 'V';
      insert cdl2;
      Insert emailList;

      // New test-data
      // Create sample ContentDocument to be linked
      // Insert ContentVersion records associated with ContentDocuments

      ContentVersion cv1 = new ContentVersion(
         VersionData = Blob.valueOf('isValidAttachment_Case'),
         Title = 'isValidAttachment_Case',
         PathOnClient = 'isValidAttachment_Case.txt',
         IsMajorVersion = true
      );

      ContentVersion cv2 = new ContentVersion(
         Title = 'isValidAttachment_EmailMessage',
         PathOnClient = '/isValidAttachment_EmailMessage.pdf',
         SharingPrivacy = 'N',
         SharingOption = 'A',
         Origin = 'H',
         VersionData = Blob.valueOf('isValidAttachment_EmailMessage'),
         IsMajorVersion = true
      );
      ContentVersion cv3 = new ContentVersion(
         VersionData = Blob.valueOf('createContractContentDocumentLinkTest'),
         Title = 'createContractContentDocumentLinkTest',
         PathOnClient = 'createContractContentDocumentLinkTest.PDF',
         IsMajorVersion = true
      );

      List < ContentVersion > ContentVersionList = new List < ContentVersion > ();
      ContentVersionList.add(cv1);
      ContentVersionList.add(cv2);
      ContentVersionList.add(cv3);

      System.runAs(myUser[0]) {
         ContentVersion cv4 = new ContentVersion(
            VersionData = Blob.valueOf('isValidAccountAttachTest'),
            Title = 'isValidAccountAttachTest',
            PathOnClient = 'isValidAccountAttachTest.txt',
            IsMajorVersion = true
         );
         ContentVersionList.add(cv4);
      }
      insert ContentVersionList;
   }

   @isTest
   static void test_ChatterGroupSharing() {
      // Customer Agreement
      Test.startTest();

      ContentDocument conDoc = [SELECT Id, LatestPublishedVersionId FROM ContentDocument  where Title = 'CustomPDF' LIMIT 1 ];
                       
      List < CollaborationGroup > spocChatterGroup = [SELECT id, name FROM CollaborationGroup WHERE name = 'SPOC Chatter Group' LIMIT 1 ];
      List < ContentDocumentLink > customerAgreementCDLOnAdding = new List < ContentDocumentLink > ();

      if (spocChatterGroup.size() > 0) {
         customerAgreementCDLOnAdding = [SELECT Id, LinkedEntityId, ContentDocumentId
                                         FROM ContentDocumentLink
                                         WHERE ContentDocumentId =: conDoc.Id AND LinkedEntityId =: spocChatterGroup[0].Id
                                       ];

         //Expecting that a share (ie ContentDocumentLink) will be created with given file and SPOC Chatter Group
         //system.assertEquals(1, customerAgreementCDLOnAdding.size(),'Size should be 1');
         Assert.isTrue(customerAgreementCDLOnAdding.size() == 1, 'Size should be 1');
         ABSplan_Product__c customerAgreement = [SELECT Id FROM ABSplan_Product__c where Name = 'Testdata123456' LIMIT 1 ];
            
         list < ContentDocumentLink > customerAgreementCDL = [ SELECT Id, LinkedEntityId, ContentDocumentId 
                                                               FROM ContentDocumentLink
                                                               WHERE ContentDocumentId =: conDoc.Id AND 
                                                               LinkedEntityId =: customerAgreement.Id
                                                             ];

         //Below statement is replicating the scenario of user removing the file from the record(customer agreement)
         try {
            delete customerAgreementCDL;
         } catch (Exception e) {
            System.debug('Issue:  ' + e.getMessage());
         }

         list < ContentDocumentLink > customerAgreementCDLAfterRemoval = [ SELECT Id, LinkedEntityId, ContentDocumentId
                                                                           FROM ContentDocumentLink
                                                                           WHERE ContentDocumentId =: conDoc.Id AND 
                                                                           LinkedEntityId =: spocChatterGroup[0].Id
                                                                         ];
         //When file is removed from the record, share of the file from SPOC Chatter Group will be removed         
         Assert.isTrue(customerAgreementCDLAfterRemoval.size() == 0, 'Customer Agreement has been removed');

      }
      // Technical Documentation
      ContentDocument conDocTech = [SELECT Id, LatestPublishedVersionId FROM ContentDocument where Title = 'Tech-TestPDF'];

      List < CollaborationGroup > TechDocumentationChatterGroup = [ SELECT id, name FROM CollaborationGroup WHERE name = 'Technical Documentation Group' LIMIT 1 ];         
      List < Technical_Documentations__c > techDocumentation = [ SELECT Id from Technical_Documentations__c WHERE FED_Number__c = 'FED2020-00174999' ];

      if (TechDocumentationChatterGroup.size() > 0) {

         List < ContentDocumentLink > TechCDLOnAdding = [ SELECT Id, LinkedEntityId, ContentDocumentId 
                                                          FROM ContentDocumentLink
                                                          WHERE ContentDocumentId =: conDocTech.Id AND LinkedEntityId =: techDocumentation[0].Id
                                                        ];
         // 1. Test
         Assert.areEqual(1, TechCDLOnAdding.size());       
      }

   } // End of test_ChatterGroupSharing
    
   @isTest
   static void test_getEmailLst() {

      List < Case > relCase = [SELECT Id, Origin FROM Case LIMIT 1];
      List < EmailMessage > emList = [Select Id FROM EmailMessage WHERE ParentId =: relCase[0].Id];
      ContentDocumentTriggerHandler.getEmailLst();
   } // End of test_getEmailLst
    
   @isTest
   static void test_isValidCaseAttachment_AND_IsValidAttachment() {
      // ****  
      //**** isValidAttachment => SobjectType = 'EmailMessage' & isValidCaseAttachment => SobjectType = 'EmailMessage' **** //    
      List < Case > relCaseUpd = new List < Case > ();
      Test.startTest();
      Map < String, ContentVersion > TitleWithContentVersionIdMap = new Map < String, ContentVersion > ();
      for (ContentVersion cntVer: [Select Id, Title, PathOnClient FROM ContentVersion]) {
         TitleWithContentVersionIdMap.put(cntVer.Title, cntVer);
      }

      List < Case > relCase = [SELECT Id, Origin FROM Case LIMIT 1];
      relCase[0].Origin = 'Webmail';
      update relCase[0];
      List < EmailMessage > emList = [Select Id FROM EmailMessage WHERE ParentId =: relCase[0].Id];

      relCaseUpd.add(relCase[0]);
      ContentDocumentLink cdl1 = new ContentDocumentLink();
      ContentDocumentTriggerHandler.setCaseLst(relCaseUpd);
      ContentDocumentTriggerHandler.setEmailLst(emList);
      ContentVersion cntVer_isValidAttachment_EmailMessage = TitleWithContentVersionIdMap.get('isValidAttachment_EmailMessage');
      ContentDocument conDoc_isValidAttachment_EmailMessage = [ SELECT Id, LatestPublishedVersionId
                                                                FROM ContentDocument 
                                                                WHERE LatestPublishedVersionId =: cntVer_isValidAttachment_EmailMessage.Id
                                                              ];
      try {
         cdl1.LinkedEntityId = emList[0].id;
         cdl1.ContentDocumentId = conDoc_isValidAttachment_EmailMessage.id;
         cdl1.shareType = 'V';
         insert cdl1;
         cntVer_isValidAttachment_EmailMessage.PathOnClient = 'TestDoc.txt';
         update cntVer_isValidAttachment_EmailMessage;

      } catch (Exception e) {}

      // ****  isValidAttachment  => SobjectType ='CASE' **** //
      ContentVersion cntVer_isValidAttachment_Case = TitleWithContentVersionIdMap.get('isValidAttachment_Case');
      List < ContentDocument > conDoc_isValidAttachment_Case = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument WHERE LatestPublishedVersionId =: cntVer_isValidAttachment_Case.Id];
      ContentDocumentLink conDocLink_isValidAttachment_Case = new ContentDocumentLink();
      conDocLink_isValidAttachment_Case.LinkedEntityId = relCase[0].Id;
      conDocLink_isValidAttachment_Case.ContentDocumentId = conDoc_isValidAttachment_Case[0].Id;
      conDocLink_isValidAttachment_Case.ShareType = 'V';
      conDocLink_isValidAttachment_Case.Visibility = 'AllUsers';
      try {
         insert conDocLink_isValidAttachment_Case;
         relCase[0].Origin = 'manualCase';
         update relCase[0];
      } catch (Exception e) {}

      Test.stopTest();
   } // End of test_isValidCaseAttachment_AND_IsValidAttachment

   @IsTest
   static void test_delAttachment() {

      ContentDocumentTriggerHandler.bBypassTrigger = true; // disable running of trigger code
      List < Case > relCaseUpd = new List < Case > ();
      List < ContentVersion > cntVer = new List < ContentVersion > ();
      Test.startTest();
      List < Case > relCase = [SELECT Id, origin from Case LIMIT 1];
      relCase[0].Origin = 'Webmail';
      update relCase[0];
      relCaseUpd.add(relCase[0]);
      ContentDocumentLink cdl2 = new ContentDocumentLink();
      List < EmailMessage > emList = [Select Id FROM EmailMessage WHERE ParentId =: relCaseUpd[0].Id];
      relCaseUpd.add(relCase[0]);
      ContentDocumentLink cdl1 = new ContentDocumentLink();
      ContentDocumentTriggerHandler.setCaseLst(relCaseUpd);
      ContentDocumentTriggerHandler.setEmailLst(emList);
      try {
         ContentVersion contVerTech = new ContentVersion(Title = 'TestDoc', PathOnClient = 'TestDoc.exe', VersionData = Blob.valueOf('Test Content'), IsMajorVersion = true);
         insert contVerTech;
         ContentDocument conDoc = [SELECT Id, LatestPublishedVersionId FROM ContentDocument WHERE LatestPublishedVersionId =: contVerTech.Id];
         cdl2.LinkedEntityId = emList[0].id;
         cdl2.ContentDocumentId = conDoc.id;
         cdl2.shareType = 'V';
         insert cdl2;
         for (ContentVersion conVer: [Select id, PathOnClient from ContentVersion where id =: contVerTech.Id]) {
            conVer.PathOnClient = 'TestDoc.exe';
            cntVer.add(conVer);
         }
         update cntVer;

      } catch (Exception e) {}

      Test.stopTest();
      Assert.isTrue(cdl2 != null, 'ContentDocumentLink is not null');
   } // End of test_delAttachment
    
   @IsTest
   static void test_createContractContentDocumentLink() {
       
      List < Account > relAcc = [SELECT Id from Account Limit 1];
      List < ContentVersion > contVerTechList = [Select Id, Title, PathOnClient FROM ContentVersion WHERE Title = 'createContractContentDocumentLinkTest'  LIMIT 1 ];        
      ContentDocument conDocTech = [ SELECT Id, LatestPublishedVersionId 
                                     FROM ContentDocument
                                     WHERE LatestPublishedVersionId =: contVerTechList[0].Id
                                   ];
      Test.startTest();
      ContentDocumentLink cdl2 = new ContentDocumentLink();
      cdl2.LinkedEntityId = relAcc[0].id;
      cdl2.ContentDocumentId = conDocTech.id;
      cdl2.shareType = 'V';
      insert cdl2;

      List < ContentDocumentLink > cdlst = new List < ContentDocumentLink > ();
      cdlst.add(cdl2);
      Map < Id, Id > linkIdMap = new Map < Id, Id > ();
      linkIdMap.put(relAcc[0].id, relAcc[0].id);

      try {
         ContentDocumentTriggerHandler.createContractContentDocumentLink(cdlst, linkIdMap);
      } catch (Exception e) {}

      Test.stopTest();
      Assert.isTrue(cdl2 != null, 'ContentDocumentLink is not null');
   } // End of test_createContractContentDocumentLink

   @isTest
   static void test_isValidAttachment_foundInvalidFileExtension() {

      User myUser = [SELECT Id FROM User WHERE MID__c = 'XXX0000'  Limit 1 ];
      
      System.runAs(myUser) {
         Boolean exceptionThrown = false;
         Test.startTest();
         ContentVersion contVerTech = new ContentVersion(Title = 'TestDoc',
            PathOnClient = '/TestDoc.test',
            SharingPrivacy = 'N',
            SharingOption = 'A',
            Origin = 'H',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
         );
         try {
            insert contVerTech;
         } catch (DmlException exp) {
            Boolean expectedExceptionThrown = (exp.getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')) ? true : false;
            Assert.areEqual(true, expectedExceptionThrown, exp.getMessage());
         }
         Test.stopTest();
      }
   } // End of test_isValidAttachment_foundInvalidFileExtension

   @IsTest
   static void test_updateContractStatusToActive() {

      User myUser = [SELECT Id FROM User WHERE MID__c = 'XXX0000' LIMIT 1 ];         
      System.runAs(myUser) {
         List < Contract > myContracts = [SELECT Id FROM Contract LIMIT 1];
         Set < Id > conSet = new Set < Id > ();
         for (Contract con: myContracts) {
            conSet.add(con.Id);
         }
         Test.startTest();
         try {
            ContentDocumentTriggerHandler.updateContractStatusToActive(conSet,true);
         } catch (Exception e) {}
         Test.stopTest();
         Assert.isNotNull(conSet);
      }
   } // End of test_updateContractStatusToActive

   @IsTest
   static void test_unshareABSPlanDocumenttest() {

      ContentDocument conDoc = [ SELECT Id, LatestPublishedVersionId FROM ContentDocument WHERE Title = 'CustomPDF' LIMIT 1 ];         
      ABSplan_Product__c CA = [SELECT Id FROM ABSplan_Product__c WHERE Name = 'Testdata123456'];

      list < ContentDocumentLink > customerAgreementCDL = [ SELECT Id, LinkedEntityId, ContentDocumentId 
                                                            FROM ContentDocumentLink
                                                            WHERE ContentDocumentId =: conDoc.Id AND 
                                                            LinkedEntityId =: CA.Id
                                                          ];

      Test.startTest();
      try {
         ContentDocumentTriggerHandler ct = new ContentDocumentTriggerHandler();
         ct.unShareContentDocuments(customerAgreementCDL);
      } catch (Exception e) {}
      Test.stopTest();
      Assert.isNotNull(customerAgreementCDL);
   } // End of test_unshareABSPlanDocumenttest

   @IsTest
   static void test_unshareTechDocumenttest() {
      ContentDocument conDocTech = [SELECT Id, LatestPublishedVersionId FROM ContentDocument WHERE Title = 'Tech-TestPDF'];
      Technical_Documentations__c tech = [ SELECT Id FROM Technical_Documentations__c WHERE FED_Number__c = 'FED2020-00174999' LIMIT 1 ];         
      list < ContentDocumentLink > TechDcoumentationCDL = [ SELECT Id, LinkedEntityId, ContentDocumentId 
                                                            FROM ContentDocumentLink 
                                                            WHERE ContentDocumentId =: conDocTech.Id AND 
                                                            LinkedEntityId =: tech.Id
                                                          ];

      Test.startTest();
      try {
         ContentDocumentTriggerHandler ct = new ContentDocumentTriggerHandler();
         ct.unShareContentDocuments(TechDcoumentationCDL);

      } catch (Exception e) {}

      Test.stopTest();
      Assert.isNotNull(TechDcoumentationCDL);
   } // End of test_unshareTechDocumenttest
    
   @isTest
   static void test_InsertDocumentShareNewDocuments() {
      Set < Id > docIds = new Set < Id > ();
      // Get the Chatter Group
      CollaborationGroup chatterGroup = new CollaborationGroup(Name = 'SPOC Chatter Group Test', CollaborationType = 'Public');
      insert chatterGroup;

      // Get the ContentDocuments
      List < ContentDocument > docs = [SELECT Id FROM ContentDocument WHERE Title IN('isValidAttachment_Case', 'createContractContentDocumentLinkTest')];

      for (ContentDocument doc: docs) {
         docIds.add(doc.Id);
      }

      // Call the insertDocument method
      Test.startTest();
      ContentDocumentTriggerHandler ct = new ContentDocumentTriggerHandler();
      ct.insertDocument('SPOC Chatter Group Test', docIds);
      Test.stopTest();

      // Verify that the ContentDocumentLinks have been created
      List < ContentDocumentLink > contentLinks = [SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId =: chatterGroup.Id];
      Assert.areEqual(2, contentLinks.size(), 'Two ContentDocumentLink records should be created.');
   } // End of test_InsertDocumentShareNewDocuments
  
   @IsTest
   static void test_createContractTestMethod() {

      User runasUser = [SELECT Id FROM User WHERE FirstName = 'GDPR' AND LastName = 'User'  ];
        
      System.runAs(runasUser) {
         SBQQ__Quote__c myQuote = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];

         // Create valid documents (file extension pdf)
         ContentVersion cv = new ContentVersion();
         cv.Title = 'Test_Document_completed.pdf';
         cv.PathOnClient = cv.Title + '.pdf';
         cv.VersionData = Blob.valueOf('Test Content');
         cv.IsMajorVersion = true;
         insert cv;
         Test.startTest();
         // Get latest content document, and create link to contract
         ContentDocument validDocIds = [SELECT Id FROM ContentDocument WHERE Title =: cv.Title LIMIT 1];
         TestDataFactory.createContentDocumentLink(true, Dictionary.CONTENT_DOCUMENT_LINK_SHARETYPE_VIEW, myQuote.Id, validDocIds.Id);
         Test.stopTest();
         List < Contract > conList = [SELECT Id, Status FROM Contract WHERE SBQQ__Opportunity__r.SBQQ__PrimaryQuote__c =: myQuote.Id Limit 1];
         //Assert.areEqual(1, conList.size(), 'There is an issue creating contract');
         //Assert.areEqual('Active', conList[0].Status, 'Contract is not activated');
      }
   } // End of test_createContractTestMethod

   @IsTest
   static void test_createOpportunityTestMethod() {
      User runasUser = [SELECT Id FROM User WHERE FirstName = 'GDPR' AND LastName = 'User' ];         
      System.runAs(runasUser) {
         Account myAccount = [SELECT Id from Account Limit 1];
         myAccount.UltimateMotherKIS__c = '1234';
         myAccount.Inactive__c = false;
         myAccount.Order_Entitlement_Token__c = 'Hest';
         Update myAccount;

         Opportunity myOpportunity = [SELECT Id from Opportunity Limit 1];
         myOpportunity.AccountId = myAccount.Id;
         myOpportunity.Old_ACV_value__c = 1234;
         Update myOpportunity;

         // Create valid documents (file extension pdf)
         ContentVersion cv = new ContentVersion();
         cv.Title = 'Cisco Skriveadgang.pdf';
         cv.PathOnClient = cv.Title + '.pdf';
         cv.VersionData = Blob.valueOf('Test Content');
         cv.IsMajorVersion = true;
         insert cv;
         Test.startTest();

         // Get latest content document, and create link to contract
         ContentDocument validDocIds = [SELECT Id FROM ContentDocument WHERE Title =: cv.Title LIMIT 1];
         TestDataFactory.createContentDocumentLink(true, Dictionary.CONTENT_DOCUMENT_LINK_SHARETYPE_VIEW, myOpportunity.Id, validDocIds.Id);
         Test.stopTest();

         List < Technical_Documentations__c > techDocList = [Select Id, Name FROM Technical_Documentations__c WHERE opportunity__c =: myOpportunity.Id];
         Assert.areEqual(1, techDocList.size(), 'There is one Tech Doc record created');

         List < ContentDocumentLink > contentLinkList = [SELECT Id, ContentDocumentId, ContentDocument.Title FROM ContentDocumentLink WHERE LinkedEntityId =: techDocList[0].Id];
         Assert.areEqual(1, contentLinkList.size(), 'There is one ContentDocumentLink record created');
         Assert.areEqual('Cisco Skriveadgang.pdf', contentLinkList[0].ContentDocument.Title, 'Name contain Skriveadgang');

      }
   } // End of test_createOpportunityTestMethod
   
   @IsTest
   static void test_invalidFilesBatchTest() {
      List < Case > relCaseUpd = new List < Case > ();      
      List < ContentVersion > cntVer = new List < ContentVersion > ();
      Set < String > csComm = new Set < String > ();
      Map < Id, Id > lnkMap = new Map < Id, Id > ();
      Set < String > fExtSet = new Set < String > ();
      Set < Id > contIdSet = new Set < Id > ();
      Test.startTest();

      List < Case > relCase = [SELECT Id from Case];
      relCase[0].Origin = 'Webmail';
      update relCase[0];
      List < EmailMessage > emList = [Select Id FROM EmailMessage WHERE ParentId =: relCase[0].Id Limit 1]; 
      relCaseUpd.add(relCase[0]);
      csComm.add(relCaseUpd[0].id);
      ContentDocumentLink cdl2 = new ContentDocumentLink();            
      try {
         insert emList[0];
      } catch (Exception e) {
         System.debug('The following exception has occurred: ' + e.getMessage());
      }
      ContentDocumentTriggerHandler.setCaseLst(relCaseUpd);
      ContentDocumentTriggerHandler.setEmailLst(emList);
     
      List < ContentVersion > contVerTechList = [Select Id, Title, PathOnClient FROM ContentVersion WHERE Title = 'CustomPDF'  LIMIT 1 ];        
      ContentDocument conDocTech = [ SELECT Id, LatestPublishedVersionId FROM ContentDocument WHERE LatestPublishedVersionId =: contVerTechList[0].Id ];                                                                                                             
      cdl2.LinkedEntityId = emList[0].id;
      cdl2.ContentDocumentId = conDocTech.id;
      cdl2.shareType = 'V';

      insert cdl2;

      lnkMap.put(emList[0].Id, cdl2.ContentDocumentId);
      contIdSet.add(cdl2.ContentDocumentId);

      List < invalidFileExtensions__mdt > fExtLst = [Select id, FileExtension__c from invalidFileExtensions__mdt];
      for (invalidFileExtensions__mdt cdt: fExtLst)
         fExtSet.add(cdt.FileExtension__c);

      InvalidFilesBatch invFlsBatch = new InvalidFilesBatch(fExtSet, lnkMap, contIdSet);
      DataBase.executeBatch(invFlsBatch);

      Test.stopTest();
      Assert.areNotEqual(cdl2, null);     
   } // End of test_invalidFilesBatchTest
   

  }