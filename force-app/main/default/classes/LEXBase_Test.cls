@isTest
private class LEXBase_Test{
  
    // Positive Test setup -fetchRecordTypeValues   
       @isTest static void PositivefetchRecordTypeValues() {
      test.startTest();
      string objectName = 'Account';
      Map<Id,String> RecordType = LEXBase.fetchRecordTypeValues(objectName);
      system.assert(!RecordType.isEmpty());
      system.debug('end of Postive Test' );   
      test.stopTest();
    }          
    
    // Negative Test setup -fetchRecordTypeValues
    @isTest static void NegativefetchRecordTypeValues() {
      test.startTest();
      string objectName = 'Account_Negative';
      try {
           Map<Id,String> RecordType = LEXBase.fetchRecordTypeValues(objectName);
          system.assert(RecordType==null);
      }
      catch(Exception e){     
           system.debug('end of Negative Test -'+e.getMessage() );   
      }
      test.stopTest();
    } 
    
     // Null Test setup -fetchRecordTypeValues
    @isTest static void NullfetchRecordTypeValues() {
      test.startTest();
      string objectName = '';
      try {
           Map<Id,String> RecordType = LEXBase.fetchRecordTypeValues(objectName);
          system.assert(RecordType==null);
      }
      catch(Exception e){     
           system.debug('End of Null Test -'+e.getMessage() );   
      }
      test.stopTest();
    } 
        
    // Positive Test setup -fetchRecordID   
       @isTest static void PositivefetchRecordID() {
      test.startTest();
      String objectName='Case';
      String RecordName= 'Order_Request';
      String RecordID = LEXBase.fetchRecordID (objectName,RecordName);
      system.assert(RecordID!=null);
      system.debug('end of Postive Test' );   
      test.stopTest();
    }          
    
    // Negative Test setup -fetchRecordID
    @isTest static void NegativefetchRecordID() {
      test.startTest();
      String objectName='Case';
      String RecordName= 'Order_Request_Negative';
      try {
          String RecordID = LEXBase.fetchRecordID (objectName,RecordName);
          system.assert(RecordID==null);
      }
      catch(Exception e){     
           system.debug('end of Negative Test - '+e.getMessage() );   
      }
      test.stopTest();
    } 
    
    // Null Test setup -fetchRecordID
    @isTest static void NullfetchRecordID() {
      test.startTest();
      String objectName='Case';
      String RecordName= '';
      try {
           String RecordID = LEXBase.fetchRecordID (objectName,RecordName);
           system.assert(RecordID==null);
      }
      catch(Exception e){     
           system.debug('End of Null Test - '+e.getMessage() );   
      }
      test.stopTest();
    } 

}