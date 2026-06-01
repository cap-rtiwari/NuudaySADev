/****************************************************************************************************************************
*  @description : Test Class class for GenesysAccountService and GenesysServiceHelper Class.
   @author : Chaitali Mistry.
*  @date : May 2024.
*****************************************************************************************************************************/
@isTest
private class GenesysAccountServiceTest {
    
    
    /** ********************************************************
    * @description : Test Setup to use data in test methods
    * **********************************************************/
   
    @TestSetup static void testDataAPI() {
        //Id callCenterId = [Select id from CallCenter where InternalName = 'PureCloudForSalesforceLightning'LIMIT 1][0]?.Id;
        Id profileId = [Select Id From Profile Where Name='TDC: Standard User'].id;
        List<User> userList = TestDataFactory.createUserWithCallCenter(8,profileId);
        insert userList; 
        
        Id genProfileId = [Select Id From Profile Where Name='Minimum Access - Salesforce'].id;
        List<User> genUserList = TestDataFactory.createUserWithCallCenter(1,genProfileId);
        genUserList[0].MID__c = 'G11000';
        insert genUserList; 
        
        TestDataFactory.assignGenesysPermission(genUserList[0].Id);
        
        test.startTest();
        Id smallRecordtypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Account', 'Small_Accounts');
        List < Account > accSegmentBList = TestDataFactory.createAccountRecords(2, smallRecordtypeId, 'B');
        insert accSegmentBList;

        List < Account > accSegmentSELList = TestDataFactory.createAccountRecords(2, smallRecordtypeId, 'SEL');
        insert accSegmentSELList;

        Id largeRecordtypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Account', 'Large_Accounts');
        List < Account > accSegmentEntList = TestDataFactory.createAccountRecords(2, largeRecordtypeId, 'KA');
        insert accSegmentEntList;

        List < Account > accList = [select Id from Account];

        List < Lead > leadList = TestDataUtil.createLeads(false, 6);
        List < Account_Campaign_Member__c > acmList = new List< Account_Campaign_Member__c >();
        List < Opportunity > oppList = new List<Opportunity>();
        List < Contact > conList = new List<Contact>();

        
        for (integer i = 0; i < 6; i++) {
            Id accId = accList[i].Id;
            accList[i].Cvr__c = 'X555688'+i;
            accList[i].Phone = '4577777'+i;
            Contact con = TestDataUtil.createContact(false, accId);
            con.Phone = '4588888'+i;
            conList.add(con);
            Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(false, accId);
            acm.OwnerId= userList[i+1].Id;
            acmList.add(acm);
            Opportunity opp = TestDataUtil.createOpportunity(false, accId);
            opp.OwnerId = userList[i+2].Id;
            oppList.add(opp);
            leadList[i].Account_name__c = accId;
        }
        update accList;
        insert conList;
        insert acmList;
        insert oppList;
        insert leadList;
        Test.StopTest();
    }

    /********************************************************************************
    * @description - Test input as CVR and most recent related record is valid ACM.
    **********************************************************************************/
    @isTest
    static void testCvr01() {
      Test.startTest();
      User genesysIntUser = [select Id from User where Profile.Name ='Minimum Access - Salesforce' AND LastName ='TestingGen' limit 1 ];
      
      Account acc = [select Id,Cvr__c,Segment_Level2__c from Account where Segment_Level2__c ='B' limit 1];
      String cvrValue = acc.Cvr__c;
      Account_Campaign_Member__c acm = [select Id,OwnerId,Account__c,Description__c,lastmodifiedDate,Account__r.Segment_Level2__c from Account_Campaign_Member__c where Account__c =:acc.Id limit 1];
      acm.Description__c = 'test acm';
      update acm;
      User u= [select Id,MID__c from User where Id =:acm.OwnerId limit 1];
      GenesysAccountService.GenesysResponse results;
      
      System.runAs(genesysIntUser){
      results = setRequest('cvr',cvrValue);
      }
        
      String actual = results.recorddata.toString();
      String expected = '(AccountWrapper:[accountId='+acc.Id+', ownerMid='+u.MID__c+', segmentLevel='+acc.Segment_Level2__c+'])'; 
      
      System.assertEquals(expected,actual, 'Incorrect MID/Account');
      System.assertEquals(200,results.statusCode,'No Account/Data or Error occured');
      Test.stopTest();   
    }
    
    /********************************************************************************
    * @description - Test input as CVR and most recent related record is valid Opp
    **********************************************************************************/
    @isTest
    static void testCvr02() {
        
      User genesysIntUser = [select Id from User where Profile.Name ='Minimum Access - Salesforce' AND LastName ='TestingGen' limit 1 ];
     
      Test.startTest();
      Account acc = [select Id,Cvr__c,Segment_Level2__c from Account where Segment_Level2__c ='SEL' limit 1];
      String cvrValue = acc.Cvr__c;
      Opportunity opp = [select Id,OwnerId,AccountId,Description,lastmodifiedDate,Account.Segment_Level2__c from Opportunity where AccountId =:acc.Id limit 1];
      opp.Description = 'test opp';
      update opp;
      User u= [select Id,MID__c from User where Id =:opp.OwnerId limit 1];
      
      GenesysAccountService.GenesysResponse results;
      System.runAs(genesysIntUser){
      results = setRequest('cvr',cvrValue); 
      } 
      String actual = results.recorddata.toString();
      String expected = '(AccountWrapper:[accountId='+acc.Id+', ownerMid='+u.MID__c+', segmentLevel='+acc.Segment_Level2__c+'])'; 
      
      System.assertEquals(expected,actual,'Incorrect MID/Account');
      System.assertEquals(200,results.statusCode, 'No Account/Data or Error occured');    
      Test.stopTest();   
    }
    
    /*********************************************************************************************
    * @description - Test input as Account's Phone Number and most recent related record is valid ACM
    ***********************************************************************************************/
    @isTest
    static void testAccPhone01() {
      
      User genesysIntUser = [select Id from User where Profile.Name ='Minimum Access - Salesforce' AND LastName ='TestingGen' limit 1 ];
        
      Test.startTest();
      Account acc = [select Id,Cvr__c,Phone,Segment_Level2__c from Account where Segment_Level2__c ='B' limit 1];
      String phoneValue = acc.Phone;
      Account_Campaign_Member__c acm = [select Id,OwnerId,Account__c,Description__c,lastmodifiedDate,Account__r.Segment_Level2__c from Account_Campaign_Member__c where Account__c =:acc.Id limit 1];
      acm.Description__c = 'test acm';
      update acm;
      User u= [select Id,MID__c from User where Id =:acm.OwnerId limit 1];
      
      GenesysAccountService.GenesysResponse results;
      System.runAs(genesysIntUser){
      results = setRequest('accountPhone',phoneValue); 
      }
      String actual = results.recorddata.toString();
      String expected = '(AccountWrapper:[accountId='+acc.Id+', ownerMid='+u.MID__c+', segmentLevel='+acc.Segment_Level2__c+'])'; 
      
      System.assertEquals(expected,actual,'Incorrect MID/Account');
      System.assertEquals(200,results.statusCode,'No Account/Data or Error occured');
      Test.stopTest();   
    }
    
    
    /*********************************************************************************************
    * @description - Test input as Account's Phone Number and most recent related record is valid Opp
    ***********************************************************************************************/
    @isTest
    static void testAccPhone02() {
      User genesysIntUser = [select Id from User where Profile.Name ='Minimum Access - Salesforce' AND LastName ='TestingGen' limit 1 ];
      Test.startTest();
      Account acc = [select Id,Cvr__c,Phone, Segment_Level2__c from Account where Segment_Level2__c ='SEL' limit 1];
      String phoneValue = acc.Phone;
      Opportunity opp = [select Id,OwnerId,AccountId,Description,lastmodifiedDate,Account.Segment_Level2__c from Opportunity where AccountId =:acc.Id limit 1];
      opp.Description = 'test opp';
      update opp;
      User u= [select Id,MID__c from User where Id =:opp.OwnerId limit 1];
      
      GenesysAccountService.GenesysResponse results;
      System.runAs(genesysIntUser){
      results = setRequest('accountPhone',phoneValue); 
      }
        
      String actual = results.recorddata.toString();
      String expected = '(AccountWrapper:[accountId='+acc.Id+', ownerMid='+u.MID__c+', segmentLevel='+acc.Segment_Level2__c+'])'; 
      
      System.assertEquals(expected,actual,'Incorrect MID/Account');
      System.assertEquals(200,results.statusCode,'No Account/Data or Error occured');    
      Test.stopTest();   
    }
    
    /*********************************************************************************************
    * @description - Test input as Contacts's Phone Number and most recent related record is valid ACM
    ***********************************************************************************************/
    @isTest
    static void testConPhone01() {
        
      User genesysIntUser = [select Id from User where Profile.Name ='Minimum Access - Salesforce' AND LastName ='TestingGen' limit 1 ];
      Test.startTest();
      Account acc = [select Id,Cvr__c,Segment_Level2__c from Account where Segment_Level2__c ='B' limit 1];
      Contact con = [select Id,Phone,AccountId from Contact where AccountId = :acc.Id limit 1];
      String conPhoneValue = con.Phone;
      Account_Campaign_Member__c acm = [select Id,OwnerId,Account__c,Description__c,lastmodifiedDate,Account__r.Segment_Level2__c from Account_Campaign_Member__c where Account__c =:acc.Id limit 1];
      acm.Description__c = 'test acm';
      update acm;
      User u= [select Id,MID__c from User where Id =:acm.OwnerId limit 1];
      
      GenesysAccountService.GenesysResponse results;        
      System.runAs(genesysIntUser){
      results = setRequest('contactPhone',conPhoneValue); 
      }
      String actual = results.recorddata.toString();
      String expected = '(AccountWrapper:[accountId='+acc.Id+', ownerMid='+u.MID__c+', segmentLevel='+acc.Segment_Level2__c+'])'; 
      
      System.assertEquals(expected,actual,'Incorrect MID/Account');
      System.assertEquals(200,results.statusCode,'No Account/Data or Error occured');
      Test.stopTest();   
    }
    
    /*********************************************************************************************
    * @description - Test input as Contact's Phone Number and most recent related record is valid Opp
    ***********************************************************************************************/
    @isTest
    static void testConPhone02() {
      User genesysIntUser = [select Id from User where Profile.Name ='Minimum Access - Salesforce' AND LastName ='TestingGen' limit 1 ];
      Test.startTest();
      Account acc = [select Id,Cvr__c,Segment_Level2__c from Account where Segment_Level2__c ='SEL' limit 1];
      Contact con = [select Id,Phone,AccountId,Account.Segment_Level2__c from Contact where AccountId = : acc.Id Limit 1];
      String conPhoneValue = con.Phone;
      
      Opportunity opp = [select Id,OwnerId,AccountId,Description,lastmodifiedDate,Account.Segment_Level2__c from Opportunity where AccountId =:acc.Id limit 1];
      opp.Description = 'test opp';
      update opp;
      User u= [select Id,MID__c from User where Id =:opp.OwnerId limit 1];
      
      GenesysAccountService.GenesysResponse results;
      System.runAs(genesysIntUser){
      results = setRequest('contactPhone',conPhoneValue); 
      } 
      String actual = results.recorddata.toString();
      String expected = '(AccountWrapper:[accountId='+acc.Id+', ownerMid='+u.MID__c+', segmentLevel='+acc.Segment_Level2__c+'])'; 
      
      System.assertEquals(expected,actual,'sIncorrect MID/Account');
      System.assertEquals(200,results.statusCode,'No Account/Data or Error occured');
      Test.stopTest();   
    }
    
    /*********************************************************************************************
    * @description - Test when no valid Account is found
    ***********************************************************************************************/
    @isTest
    static void testNoAccountFound() {
      User genesysIntUser = [select Id from User where Profile.Name ='Minimum Access - Salesforce' AND LastName ='TestingGen' limit 1 ];
      Test.startTest();
      String cvrValue = '45323662';      
        
      GenesysAccountService.GenesysResponse results;
      System.runAs(genesysIntUser){  
      results = setRequest('cvr',cvrValue);
      }
      System.assertEquals(204,results.statusCode, 'Account found');
      Test.stopTest();   
    }
    
    /*********************************************************************************************
    * @description - Test when no valid data is found
    ***********************************************************************************************/
    @isTest
    static void testNoDataFound() {
      User genesysIntUser = [select Id from User where Profile.Name ='Minimum Access - Salesforce' AND LastName ='TestingGen' limit 1 ];
      Test.startTest();
      Id smallRecordtypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Account', 'Small_Accounts');
      List < Account > acc = TestDataFactory.createAccountRecords(1, smallRecordtypeId, 'B');
      insert acc;  
      acc[0].Cvr__c = 'X5556000';
      String cvrValue = 'X5556000';
      acc[0].Phone = '45777770';
        
      GenesysAccountService.GenesysResponse results;
      System.runAs(genesysIntUser){
      results = setRequest('cvr',cvrValue);
      }
      System.assertEquals(204,results.statusCode, 'Related records found');
      Test.stopTest();   
    }
    
    /*********************************************************************************************
    * @description - Test when input value is of Segment Enterprise
    ***********************************************************************************************/
    @isTest
    static void testEnterprise01() {
      User genesysIntUser = [select Id from User where Profile.Name ='Minimum Access - Salesforce' AND LastName ='TestingGen' limit 1 ];
      Test.startTest();
      Account acc = [select Id,Cvr__c,Segment_Level2__c from Account where Segment_Level2__c ='KA' limit 1];
      String cvrValue = acc.Cvr__c;
      Opportunity opp = [select Id,OwnerId,AccountId,Description,lastmodifiedDate,Account.Segment_Level2__c from Opportunity where AccountId =:acc.Id limit 1];
      opp.Description = 'test opp';
      update opp;
      User u= [select Id,MID__c from User where Id =:opp.OwnerId limit 1];
      
      GenesysAccountService.GenesysResponse results;
      System.runAs(genesysIntUser){
          results = setRequest('cvr',cvrValue); 
      } 
      String actual = results.recorddata.toString();
      String expected = '(AccountWrapper:[accountId='+acc.Id+', ownerMid=, segmentLevel='+acc.Segment_Level2__c+'])'; 
      
      System.assertEquals(expected,actual, 'Owner MID in response');
      System.assertEquals(200,results.statusCode, 'No Account/Data or Error occured' );    
      Test.stopTest();   
    }
    
    /*********************************************************************************************
    * @description - Test most recent record is Opportunity but it is closed Lost
    ***********************************************************************************************/
    @isTest
    static void testOppStatus01() {
      User genesysIntUser = [select Id from User where Profile.Name ='Minimum Access - Salesforce' AND LastName ='TestingGen' limit 1 ];
      Test.startTest();
      Account acc = [select Id,Cvr__c,Segment_Level2__c from Account where Segment_Level2__c ='B' limit 1];
      String cvrValue = acc.Cvr__c;
      Opportunity opp = [select Id,OwnerId,AccountId,Closed_Lost_Reason__c,StageName,Description,lastmodifiedDate,Account.Segment_Level2__c from Opportunity where AccountId =:acc.Id limit 1];
      opp.StageName = 'Closed Lost';
      opp.Closed_Lost_Reason__c = '(G) Lost – but customer continues with TDC';
      update opp;
      Account_Campaign_Member__c acm = [select Id,OwnerId,Account__c,Description__c,lastmodifiedDate,Account__r.Segment_Level2__c from Account_Campaign_Member__c where Account__c =:acc.Id limit 1];
      User u= [select Id,MID__c from User where Id =:acm.OwnerId limit 1];
      
      GenesysAccountService.GenesysResponse results;
      System.runAs(genesysIntUser){
      results = setRequest('cvr',cvrValue); 
      }
      String actual = results.recorddata.toString();
      String expected = '(AccountWrapper:[accountId='+acc.Id+', ownerMid='+u.MID__c+', segmentLevel='+acc.Segment_Level2__c+'])'; 
      
      System.assertEquals(expected,actual, 'Incorrect MID/Account');
      System.assertEquals(200,results.statusCode,'No Account/Data or Error occured');    
      Test.stopTest();   
    }
    
    /*********************************************************************************************
    * @description Set Request and Response
    * @param  pType
    * @param  pValue    
    * @return GenesysAccountService.GenesysResponse
    ***********************************************************************************************/   
    static GenesysAccountService.GenesysResponse setRequest(String pType, String pValue) {
        RestResponse res = new RestResponse();
        RestRequest req = new RestRequest(); 
        req.httpMethod = 'Get';
        req.addHeader('Content-Type', 'application/json'); // Add a JSON Header as it is validated 
        req.requestURI = '/services/apexrest/accountservice/'+pType+'/'+pValue;  
        RestContext.request = req;
        RestContext.response = res;
        GenesysAccountService.GenesysResponse resp = GenesysAccountService.getAccounts();
        return resp;
    }
}