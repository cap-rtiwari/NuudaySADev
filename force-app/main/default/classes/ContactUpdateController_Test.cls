/**********************************************************
Author: Accenture
Date: 20 Sep 2017
Description: Test class for ContactUpdateController.
**********************************************************/
@isTest
public class ContactUpdateController_Test{
      //save method scenario test
      static testMethod void saveTest(){
          Test.startTest();
              Account testAccount = new Account();
              testAccount.Name='Test Account' ;
			  testAccount.Segment_Level2__c = 'KA';
              insert testAccount;
              Contact cont = new Contact();
              cont.FirstName = 'FirstName';
              cont.LastName = 'LastName';
              cont.Email='email@email.com';
              cont.Mobilephone='12345678';
              cont.Phone='12345679';
              cont.AccountId=testAccount.Id;
              insert cont;
              
              PageReference testPage = new pagereference('/apex/ContactUpdatePage');
              ApexPages.currentPage().getParameters().put( 'id', cont.id );
        
              ContactUpdateController MyControllerObj = new ContactUpdateController();
              PageReference pageref = MyControllerObj.save();
              MyControllerObj.getContact();
          Test.StopTest();
      }
      //Catch Exception scenario test
      static testMethod void save1Test(){
          Test.startTest();
              Account testAccount = new Account();
              testAccount.Name='Test Account' ;
			  testAccount.Segment_Level2__c = 'KA';
              insert testAccount;
              Contact cont = new Contact();
              cont.FirstName = 'FirstName';
              cont.LastName = 'LastName';
              cont.Email='email@email.com';
              cont.Mobilephone='12345678';
              cont.Phone='12345679';
              cont.AccountId=testAccount.Id;
              insert cont;
              
              PageReference testPage2 = new pagereference('/apex/ContactUpdatePage');
              ApexPages.currentPage().getParameters().put( 'id', null );
        
              ContactUpdateController MyControllerObj2 = new ContactUpdateController();
              PageReference pageref2 = MyControllerObj2.save();
              MyControllerObj2.getContact();
          Test.StopTest();
      }
    //cancel method scenario test
    static testMethod void cancelTest()
      {
      Test.startTest();
      Account testAccount = new Account();
      testAccount.Name='Test Account' ;
	  testAccount.Segment_Level2__c = 'KA';
      insert testAccount;
      Contact cont = new Contact();
      cont.FirstName = 'FirstName';
      cont.LastName = 'LastName';
      cont.Email='email@email.com';
      cont.Mobilephone='12345678';
      cont.Phone='12345679';
      cont.AccountId=testAccount.Id;
      insert cont;
      
      PageReference testPage1 = new pagereference('/apex/ContactUpdatePage');
      ApexPages.currentPage().getParameters().put( 'id', cont.id );

      ContactUpdateController MyControllerObj1 = new ContactUpdateController();
      PageReference pageref1 = MyControllerObj1.cancel();
      MyControllerObj1.getContact();

      Test.StopTest();
      }
}