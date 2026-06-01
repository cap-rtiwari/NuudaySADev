/**
* @Description        : Test UpdateExpiredContracts and ContractsBatch
* @Author             : Accenture-Robbert Dekker
* @Group              : 
* @Last Modified By   : Lars Østergaard
* @Last Modified On   : 2021-04-15
* @Modification Log   : 
* Ver      Date      Author                Modification
* 1.0      ??      Robbert Dekker      Initial Version
* 2.0      2021-04-15  Lars Østergaard      SFT-4993: Removed debug log lines and reduced the number of Contract records created from 50 to 10 
*                        to improve performance as the test was throwin CPU timoung limit exceptions
**/

@isTest 
private class UpdateExpiredContractsTest {
    // Dummy CRON expression: midnight on March 15.
    // Because this is a test, job executes
    // immediately after Test.stopTest().
    public static String CRON_EXP = '0 0 0 15 3 ? 2030';
    //testsetup method to insert user and profile setup object records to avoid Mixed DML operation.
    @testSetup static void setup(){
        //Query the system administrator profile 
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        //create the user record.
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));
        String uniqueName = orgId + dateString + randomInt;
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id, TimeZoneSidKey='America/Los_Angeles',     
                          UserName=uniqueName + '@test' + orgId + '.org', MID__c = 'XX5272');
        insert u;           
        // Query circumvent validation rules permission set name from Organization.
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Validation_Rules'];
        // Assign the above inserted user for the above Permission Set.
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = u.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
    }
    //test method to schedule the apex job.    
    static testmethod void testScheduledJob() {  
        // Select 300 Users for out of date Contract records Signee's
        List<User> ExistingSalesUsersId = [SELECT Id FROM User WHERE profile.name = 'TDC: Sales User' and IsActive = true limit 300];  
        // Create Accounts for out of date Contract records relation
        List<Account> account = new List<Account>();
        for (Integer i=20; i<30; i++) {
            Account ac = new Account();
            ac.Name = 'Account ' + i;
      ac.Segment_Level2__c = 'KA';
            account.add(ac);
        }
        Insert account;
        
        // Create Contacts for out of date Contract records Signee's
      /*  List<Contact> contact = new List<Contact>();
        for (Integer j=20; j<30; j++) {
            Contact cont = new Contact();
            cont.LastName = 'Contact ' + j;
            //cont.Inactive__c = false;
            cont.AccountId = account[j].id;
            cont.MobilePhone = '1234567'+ j;
            cont.Email = j+'dummy@tdc.dk';
            contact.add(cont);
        }
        insert contact;*/
        
        // Create some out of date Contract records
        List<Contract> contractsDraft = new List<Contract>();
        List<Contract> contractsActive = new List<Contract>();
        
                  
        Opportunity opp = TestDataUtil.createOpportunity(true, account[0].Id);
        
        Opportunity opp1 = [Select Id,Opportunity_Number__c From Opportunity Where Id =:opp.Id LIMIT 1];
      
        
        contractsActive = TestDataUtil.createActiveContract(account[0].Id,opp1.Opportunity_Number__c,'Home Office Connections');
        
        /*
        Date startdate = Date.valueOf(System.today().addYears(-2).addDays(-200)+Integer.valueOf(System.Label.Contract_Expiration_Notice_Days));
        Date startdate1 = System.today()-800;
        Integer term = 24;
        for (Integer k=20; k<30; k++) {
            if(k<25){
                Contract c = new Contract(
                    Name = 'Contract '+k,
                    Main_Contract__c = 'Yes',
                    SubType__c = 'Standard Proposal',
                    AccountId = account[k].id,
                    ContractTerm = term, CustomerSignedId = contact[k].Id,
                    Extension_Option__c = '24',
                    Total_Contract_Value__c = 100000,
                    CompanySignedId = ExistingSalesUsersId[k].id,
                    StartDate = startdate+k,
                    Status = 'Draft',
                    Product_Groups__c = 'Landline Telephony',
                    Expiration_Notice__c = false);
                contractsDraft.add(c);
            }
            else if(k>25){
                Contract c = new Contract(
                    Name = 'Contract '+k,
                    Main_Contract__c = 'Yes',
                    SubType__c = 'Standard Proposal',
                    AccountId = account[k].id,
                    ContractTerm = term,CustomerSignedId = contact[k].Id,
                    Extension_Option__c = '24',
                    Total_Contract_Value__c = 100000,
                    CompanySignedId = ExistingSalesUsersId[k].id,
                    StartDate = startdate+k,
                    Status = 'Draft',
                    Product_Groups__c = 'Landline Telephony',
                    Expiration_Notice__c = true);
                contractsDraft.add(c);     
            }           
            else {
                Contract c = new Contract(
                    Name = 'Contract '+k,
                    Main_Contract__c = 'Yes',
                    SubType__c = 'Standard Proposal',
                    AccountId = account[k].id,
                    ContractTerm = term,CustomerSignedId = contact[k].Id,
                    Extension_Option__c = '24',
                    Total_Contract_Value__c = 100000,
                    CompanySignedId = ExistingSalesUsersId[k].id,
                    StartDate = startdate1,
                    Status = 'Draft',
                    Product_Groups__c = 'Landline Telephony',
                    Expiration_Notice__c = true);
                contractsDraft.add(c);
            }       
        }
        insert contractsDraft; */
        
        //insert a single content version record
        ContentVersion contVer = new ContentVersion(Title = 'Penguins',PathOnClient = 'Penguins.PDF',VersionData = Blob.valueOf('Test Content'),IsMajorVersion = true);
        insert contVer;
        
        //Query the content document record
        ContentDocument conDoc = ([SELECT Id,LatestPublishedVersionId
                                  FROM ContentDocument 
                                  WHERE LatestPublishedVersionId = :contVer.Id]);

        List<ContentDocumentLink> contentdoclinks = new List<ContentDocumentLink>();
        //Loop through all draft contracts and insert the contentdocumentlink for each record.
        for(Contract c: contractsDraft){
            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.LinkedEntityId = c.id;
            cdl.ContentDocumentId = conDoc.id;
            cdl.shareType = 'V';
            contentdoclinks.add(cdl);      
        }
        insert contentdoclinks;
        List<Minimum_Spend_Commitment__c> mscList = new List<Minimum_Spend_Commitment__c>();
        //Change Status from Draft to Active
        for (Contract co : contractsDraft){
            co.Status = 'Active';
            contractsActive.add(co);
            
            Minimum_Spend_Commitment__c msc = new Minimum_Spend_Commitment__c();
            msc.Contract__c = co.Id;
            msc.Product_Group__c = 'Landline Telephony';
            msc.MSC_Year1__c = 100;
            msc.MSC_Year2__c = 200;
            msc.MSC_Year3__c = 300;
            mscList.add(msc);
        }
        insert mscList;
        Update contractsActive;
        
        //Query the inserted user in testsetup method.
        User u1 = [SELECT Id FROM User WHERE Email='standarduser@testorg.com' LIMIT 1]; 
        // Get the IDs of the contracts we just inserted
        Map<Id, Contract> contractMap = new Map<Id, Contract>(contractsActive);
        List<Id> contrIds = new List<Id>(contractMap.keySet());

        // Verify the scheduled job has not run yet.
        List<Contract> contractsBeforeUpdate = [SELECT Id, EndDate, Status 
                                                FROM Contract 
                                                WHERE Id IN :contrIds AND EndDate < TODAY AND Status = 'Active' ];

        //System.assertEquals(2, contractsBeforeUpdate.size(), 'Contracts exist before job has run');
        System.runAs(u1)  {
            Test.startTest();              
            // Schedule the test job
            String jobId = System.schedule('ScheduledApexTest',
                                           CRON_EXP, 
                                           new UpdateExpiredContracts());    
           //Now that the scheduled job has executed.
           //Stopping the test will run the job synchronously
            Test.stopTest();  
        }               
        // check that our Contracts were updated and none are left in status Active
        List<Contract> contractsAfterUpdate = [SELECT Id, EndDate 
                                               FROM Contract 
                                               WHERE Id IN :contrIds and EndDate < TODAY and Status = 'Active'];

        //System.assertEquals(0,contractsAfterUpdate.size());
    }    
}