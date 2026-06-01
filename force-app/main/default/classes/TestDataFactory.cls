/*****************************************************************************************************
*   Name        : TestDataFactory
*   Date        : 09-April-2019
*   Function    : 1. This Class is a data factory class used for All frequently used objects in TDC
2. Contains 2 methods for each object. One which uses a CSV and the other which creates data inside the test class itself.
3. Developers can choose to use which ever method they want in their setup methods

Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Shakti Prasanna Mohanty   09/April/2019       Original Version
* Lars Østergaard           12/December/2019    SFT-1271: Added method: createEmailMessagesForCase

****************************************************************************************************/
@isTest
public class TestDataFactory
{

    /**********CREATE USER**************/
    //Objective of the method: Creates desired number of user records which can be used in testclasses going forward
    //@numUsers: Number of user records to be inserted
    //@profileId: Profile of the user to be created
    public static List<User> createUserRecords(Integer numUsers, String profileId)
    {
        List<User>userlist = new list<user>();
        for(integer i=0;i<numusers;i++)
        {
            User u = new User(Alias = 'standt', Email='standarduser@tdc.dk.erhverv'+i, MID__c = 'XXX000'+i,
                    EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                    LocaleSidKey='en_US', ProfileId = profileid,
                    TimeZoneSidKey='America/Los_Angeles', UserName='standarduser@tdc.dk.erhverv'+i+Datetime.now().format('yyMMddHHmmsS'));
            userlist.add(u);
        }
        return userlist;
    }

    /*****************Create User with Circumvent Validation Rules permission set *******************/
    public static User createUserWithCircumventValidationRulesRecords()
    {
        Profile p = [SELECT Id FROM Profile WHERE Name='TDC: Standard User' LIMIT 1];
        
        User u = new User(Alias = 'standt', Email='standarHESTduser@tdc.dk.erhverv', MID__c = 'XXXHEST000',
            EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
            LocaleSidKey='en_US', ProfileId = p.Id,
            TimeZoneSidKey='America/Los_Angeles', UserName='standarduser@tdc.dk.erhverv'+Datetime.now().format('yyMMddHHmmsS'));
        
        insert u;

        PermissionSet permissionSet = [SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Validation_Rules' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment(
            AssigneeId = u.Id,
            PermissionSetId = permissionSet.Id
        );
        insert psa;

        PermissionSet permissionSet1 = [SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Triggers' LIMIT 1];
        PermissionSetAssignment psaTrigger = new PermissionSetAssignment(
            AssigneeId = u.Id,
            PermissionSetId = permissionSet1.Id
        );
        insert psaTrigger;

        return u;
    }
    /**
    **********************************************************************************************************************************
        * @description create user with Call Center
        * @param numUsers
        * @param profileId
        * @return userlist
        * @comment List of Genesys users
    ************************************************************************************************************************************
    */
    public static List<User> createUserWithCallCenter(Integer numUsers, String profileId)
    {
        Id callCenterId = [Select id from CallCenter where InternalName = 'PureCloudForSalesforceLightning'LIMIT 1][0]?.Id;
        List<User>userlist = new list<user>();
        for(integer i=0;i<numusers;i++)
        {
            User u = new User(Alias = 'standt', Email='standarduser@tdc.dk.erhverv'+i,
                    EmailEncodingKey='UTF-8', LastName='TestingGen', LanguageLocaleKey='en_US',
                    LocaleSidKey='en_US', ProfileId = profileid,
                    TimeZoneSidKey='America/Los_Angeles', UserName='standarduser@tdc.dk.erhverv'+i+Datetime.now().format('yyMMddHHmmsS'),CallCenterId = callCenterId, MID__c = 'XYX00'+i);
            userlist.add(u);
        }
        return userlist;
    }
    /**
    **********************************************************************************************************************************
        * @description assign Genesys_User Permissionset
        * @param genUser
        * @comment permissionset assignment
    ************************************************************************************************************************************
    */
    @future
    public static void assignGenesysPermission(Id genUser)
    {
        PermissionSet ps = [SELECT Id
        FROM PermissionSet
        WHERE Name = 'Genesys_Integration'];
        insert new PermissionSetAssignment(AssigneeId = genUser, PermissionSetId = ps.Id);
    }

    //@This method can be used and enhanced to insert records from a static resource in future.(A placeholder for advanced functionalities)
    //Static resource Name: TestUsers
    // Profile Used: TDC Standard user. Please modify profile as per your needs.
    public static List<User> createUserRecordsfromstaticresource()
    {
        List<sObject>userlist = Test.loadData(User.sObjectType, 'testUsers');
        return userlist;
    }

    /**
     * @param doInsert - If true then records will be inserted
     * @param startMID - If calling method several times in testclass use this to modulate mid-number
     * @param numUsers - Amount of users to create
     * @param profileId - Id of profile for users. If null then TDC: Standard User will be attached
     * @param permissionSetIdList - Id for attached permissionSet. If null then no permission set attached
     *
     * @return createUsersList - List of users created
     * @description Used to complement the createUserRecords method in this TestDataFactory.
     * Makes it possible to add permissionSet to the user-records and adding standard profile if not included
     *
     */

    public static List<User> createUserRecordsNamedProfile(Boolean doInsert, Integer startMID, Integer numUsers, Id profileId, List<Id> permissionSetIdList) {
        List<User> createdUsersList = new List<User>();

        profileId = profileId != null ? profileId : [SELECT Id FROM Profile WHERE Name = 'TDC: Standard User'].Id;
        createdUsersList = createUserRecords(numUsers, profileId);
        for(Integer i = 0; i < numUsers; i++) {
            Integer midnum = i+startMID;
            createdUsersList[i].MID__c = 'TEST000'+midnum;
        }
        if (doInsert) insert createdUsersList;

        if (permissionSetIdList != null && !permissionSetIdList.isEmpty() && doInsert) { // Need UserId to du permissionSetAssignment so needs to be inserted
            List<PermissionSetAssignment> PSAList = new List<PermissionSetAssignment>();
            for (User u : createdUsersList) {
                PSAList.addAll(createPermissionSetAssignments(permissionSetIdList, u.Id));
            }
            insert PSAList;
        }
        return createdUsersList;
    }

    // Creates permissionSetAssignments.. Doesn't insert
    public static List<PermissionSetAssignment> createPermissionSetAssignments(List<Id> permissionSetIdList, Id userId) {
        List<PermissionSetAssignment> permissionSetAssignments = new List<PermissionSetAssignment>();
        for(Id psa : permissionSetIdList) {
            PermissionSetAssignment createdPsa = new PermissionSetAssignment(PermissionSetId = psa, AssigneeId = userId);
            permissionSetAssignments.add(createdPsa);
        }
        return permissionSetAssignments;
    }

    /**********CREATE ONE USER ASYNC**************/
    //Objective of the method: Insert new user @future async to avoid MIXED_DML_OPERATION error
    //@profileId: Profile of the user to be created
    @future
    public static void createUserAtFuture(String profileId)
    {
        List<User> oneNewUser = TestDataFactory.createUserRecords(1,profileId);
        oneNewUser[0].MID__c='x99999888000';
        insert oneNewUser;
    }

    /***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 22-Sept-2015
    * @param : integer num = Number of account records to be created
    * @return : list<Account>
    * @description : This test method creates Account test data to test the class Tilbudmodul(TM)
    **********************************************************************************************************************/
    public static list<Account> createNewAccount(integer num) {
        List<Account> accounts = new List<Account>();
        for (integer n = 0; n < num; n++) {
            Account account = new Account();
            account.name = 'TDCtest';
            account.Segment_Level2__c = 'KA';
            accounts.add(account);
        }
        return accounts;
    }

    /**********CREATE ACCOUNTS**************/
    //Objective of the method: Creates desired number of Account records which can be used in testclasses going forward
    //@NumAccts: Number of user records to be inserted
    //@AccRecordtypeId: Profile of the user to be created
    public static List<Account> createAccountRecords(Integer numAccts,id accRecordtypeId,String segmentLevel2)
    {
        List<Account> accts = new List<Account>();
        for(Integer i=0;i<numAccts;i++)
        {
            Account a = new Account(Name='TestAccount' + i, RecordTypeId = accRecordtypeId, Segment_Level2__c = segmentLevel2);
            accts.add(a);
        }
        
        System.debug('Account: ' + accts);
        return accts;
    }

    /***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 22-Sept-2015
    * @param : integer num = Number of opportunity records to be created
    * @return : list<Opportunity>
    * @description : This method creates Opportunity Test Data for TilbudmodulTest
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
    public static list<Opportunity> createNewOpportunity(integer num) {
        List<Opportunity> opportunities = new List<Opportunity>();
        for (integer n = 0; n < num; n++) {
            Opportunity opportunity = new Opportunity();
            opportunity.name = 'TDCtest';
            opportunity.stagename = 'Prospecting';
            opportunity.closedate = system.today().addMonths(3);
            opportunity.Duration__c = 12;
            opportunity.Manager_approval__c = true;
            opportunity.Access_Signer__c = 'Cisco';

            opportunities.add(opportunity);
        }
        return opportunities;
    }

    //**************CREATE OPPORTUNIY***************************//
    public static list<Opportunity> createOpportunityRecords(integer num, Id accountId) {
        List<Opportunity> opportunities = new List<Opportunity>();
        for (integer n = 0; n < num; n++) {
            Opportunity opportunity = new Opportunity();
            opportunity.name = 'TDCtest';
            opportunity.stagename = 'Prospecting';
            opportunity.closedate = system.today().addMonths(3);
            opportunity.Duration__c = 12;
            opportunity.Manager_approval__c = true;
            opportunity.Access_Signer__c = 'Cisco';
            opportunity.AccountId = accountId;
            opportunity.Old_ACV_value__c = 1234;

            opportunities.add(opportunity);
        }
        return opportunities;
    }


    //@This method can be used and enhanced to insert records from a static resource in future.(A placeholder for advanced functionalities)
    //Static resource Name: TestAccounts
    public static List<Account> createAccountRecordsfromStaticResource(Integer numAccts,id accRecordtypeId)
    {
        List<sObject> accts = Test.loadData(Account.sObjectType, 'testAccounts');
        return accts;
    }

    /**********CREATE CONTACTS**************/
    //Objective of the method: Creates desired number of Contact records per account which can be used in testclasses going forward
    //@accts: Number of Contact records to be inserted
    //@contactRecordtypeId: Recordtypeid of the contact to be created
    //@numContactsPerAcct: Parameter to insert the number of contacts per account
    public static List<Contact> createContactRecords(list<Account> accts,Id contactRecordtypeId, Integer numContactsPerAcct)
    {
        List<Contact> cons = new List<Contact>();
        for (Integer j=0;j<accts.size();j++)
        {
            Account acct = accts[j];
            // For each account just inserted, add contacts
            for (Integer k=numContactsPerAcct*j;k<numContactsPerAcct*(j+1);k++)
            {
                cons.add(new Contact(firstname='Test',
                        lastname='Test',
                        AccountId=acct.Id,
                        Email='email@email.com'+k,
                        Mobilephone='12345678'+k,
                        phone='123123123'+k,
                        recordtypeid = ContactrecordtypeId));
            }
        }
        return cons;
    }

    // Create the Contact record from the Account Id provided with Last name and email id as input
    public static Contact createContact(Boolean doInsert, String accountId,String lastName, String emailId){
        Contact con = new Contact();

        con.LastName = lastName;
        con.Email = emailId;
        con.Phone = '12345678';
        con.MobilePhone = '12345678';
        con.AccountId = accountId;

        if (doInsert){
            insert con;
        }

        return con;
    }


    /************CREATE Collaboration groups**********************/
    
    public static CollaborationGroup createCollaborationGroup(String groupName){
        CollaborationGroup collabGroup = new CollaborationGroup();  
        collabGroup.Name = groupName;
        collabGroup.CollaborationType = 'Public';
        return collabGroup;
    }

    /************CREATE ENITLEMENTS***************/
    //Objective of the method: Creates desired number of Entitlement records which can be used in testclasses going forward.
    //@accts: Number of Entitlement records to be inserted.
    //@entitlementProcessName: Name of the Entitlment process that the developer wants to create.
    //@type: Parameter to insert the type of Entitlment process
    //@subType: Parameter to insert the subtype of Entitlment process
    //@businessHours:Parameter to insert the business hours intended for the Entitlment process
    public static List<Entitlement> createEntitlementRecords(list<Account> accts,
            String entitlementProcessName,
            String type,
            String subType,
            String businessHours)
    {
        Slaprocess sla = [SELECT Id, NAME,versionnumber FROM Slaprocess WHERE IsActive = true
        AND Name = :EntitlementProcessName order by versionnumber desc limit 1];
        BusinessHours bhrs =[SELECT id from BusinessHours where Name =:businessHours];

        List<Entitlement> defaultEntitlement = new List<Entitlement>();
        for(Integer i=0;i<accts.size();i++)
        {
            Account acct = accts[i];
            defaultEntitlement.add(new Entitlement(SlaProcessId  = sla.id,
                    AccountId = acct.id,
                    Name = label.Care_Default_Entitlement_name,
                    Type__c=Type,
                    SubType__c=SubType,
                    BusinessHoursId=bhrs.id,                          
                    StartDate= Date.today().addDays(-30)
            ));
        }
        return defaultEntitlement;
    }

    /**********CREATE CASES**************/
    //Objective of the method: Creates desired number of Case records which can be used in testclasses going forward
    //@numCases: Number of case records to be inserted
    //@caserecordtypeid: Recordtypeid of the case to be created

    public static List<Case> createServiceCaseRecords(Integer numCases, Id caseRecordtypeId, Id myAccount, Id myContact, Id myOwner) {
        List<Case> cases = new List<Case>();
        for(Integer i=0;i<numCases;i++)
        {
            Case c = new Case(Origin='Manual',
                    Recordtypeid= caserecordtypeid,
                    Subject='My Test Service Case',
                    Description='The test message from pre-prod'+i,
                    status='New',
                    Priority='Normal (Follow SVL)',
                    Type__c='Complaint',
                    Sub_type__c='Standard Complaint',
                    AccountId = myAccount,
                    ContactId  = myContact,
                    OwnerId = myOwner,
                    Tech_contact_same_as_contact__c = true

            );
            cases.add(c);
        }
        System.debug('MyCases: ' + cases);
        return cases;

    }

    public static List<Case> createCaseContactRecords(Integer numCases, Id caseRecordtypeId, Id contactAccountId)
    {
        List<Case> cases = new List<Case>();
        for(Integer i=0;i<numCases;i++)
        {
            Case c = new Case(Origin='Manual',
                    Recordtypeid= caserecordtypeid,
                    ContactId  = contactAccountId,
                    Description='The test message from pre-prod'+i,
                    Subject='Random text',
                    status='New',
                    Priority='Normal (Follow SVL)',
                    SuppliedPhone='12121212'+i,
                    SuppliedEmail='test321@testtest.com'+i
            );
            cases.add(c);
        }
        return cases;
    }

    public static List<Case> createCaseRecords(Integer numCases, Id caseRecordtypeId)
    {
        List<Case> cases = new List<Case>();
        for(Integer i=0;i<numCases;i++)
        {
            Case c = new Case(Origin='Manual',
                    Recordtypeid= caserecordtypeid,
                    Description='The test message from pre-prod'+i,
                    Subject='Random text',
                    status='New',
                    Priority='Normal (Follow SVL)',
                    SuppliedPhone='12121212'+i,
                    SuppliedEmail='test321@testtest.com'+i
            );
            cases.add(c);
        }
        return cases;
    }

    /**********CREATE EMAILMESSAGES FOR CASES**********/
    //Objective of the method: Creates desired number of EmailMessage records related to a Case which can be used in testclasses going forward
    //@numEmailMessages: Number of EmailMessage records to be inserted
    //@toAddress: The address to be populated in the ToAddress field
    //@caseId: The Case which the EmailMessage records will be related to
    public static List<EmailMessage> createEmailMessageRecordsForCase(Integer numEmailMessages, String toAddress, Id caseId){
        List<EmailMessage> emailMessages = new List<EmailMessage>();
        for(Integer i=0;i<numEmailMessages;i++){
            EmailMessage emailMsg = new EmailMessage();
            emailMsg.ToAddress = toAddress;
            emailMsg.ParentId = caseId;
            emailMsg.Status = '0';
            emailMsg.Incoming = true;
            emailMessages.add(emailMsg);
        }
        return emailMessages;
    }

    // used for creating a dummy account
    public static List<Account> insertDummyAccounts(){
        Account dummyAcc=new Account();
        dummyAcc.Name=Label.Dummy_Account_Name;
        dummyAcc.Segment_Level2__c = 'KA';
        insert dummyAcc;
        List<Account> dummyAccList = New List<Account>();
        dummyAccList.add(dummyAcc);
        return dummyAccList;
    }


    //@This method can be used and enhanced to insert records from a static resource in future.(A placeholder for advanced functionalities)
    //Static resource Name: TestCases
    public static List<Case> createCaseRecordsfromStaticResource()
    {
        List<sObject> cases= Test.loadData(Account.sObjectType, 'testCases');
        return cases;
    }

    //Objective: for returning DateTime x days back in time - relevant when testing time-dependant features
    //@numberOfDays: the number of days back in time to return
    public static DateTime daysBackInTime(Integer numberOfDays){
        Return DateTime.now().addDays(-numberOfDays);
    }

    // used for creating a lead
    public static Lead createLead(Boolean doInsert){
        Lead ld = new Lead();
        ld.FirstName = 'John';
        ld.LastName = 'Johnsen';
        ld.Company = 'TDC';
        ld.Email = 'test@tdc.dk';
        ld.Phone = '12345678';
        ld.MobilePhone = '12345678';
        ld.Status = Dictionary.LEAD_STATUS_NEW;
        ld.LeadSource = Dictionary.LEAD_SOURCE_WEB;
        ld.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        if (doInsert){
            insert ld;
        }
        return ld;
    }

    /*
    *   Method  : assertCheckforEmailAlerts
    *   Purpose : Used for assert check for email alerts/autoresponse rules
    */
    public static void assertCheckforEmailAlerts(Id parentId, string emailStatus, String expectedFromAddress, String expectedToAddress){

        if(UtilityController.isEmailDeliverabilityEnabled()){
            EmailMessage insertedEmailMessage = [SELECT id, parentid, Status,FromAddress,ToAddress FROM emailmessage where parentid = : parentId limit 1];
            System.assertEquals(emailStatus,insertedEmailMessage.Status);  // Validates if the email was sent.
            System.assertEquals(expectedFromAddress, insertedEmailMessage.FromAddress); // Validates the from Address
            System.assertEquals(expectedToAddress, insertedEmailMessage.ToAddress); // Validates the to Address
        }
    }

    /*
    *   Method  : getCasesWithAccountContact
    *   Purpose : Get cases with account and contact associated
    */
    public static List<Case> getCasesWithAccountContact(Integer numberOfRecords, String recordTypeName, boolean isSecretAccount){
        String caseRecordTypeId = UtilityController.getCaseRecordTypeId(recordTypeName);
        List<Case> caseList = createCaseRecords(numberOfRecords, caseRecordTypeId);
        Account account = [SELECT Id FROM Account WHERE Secret_Account__c =: isSecretAccount AND Name !=:Label.Dummy_Account_Name Limit 1];
        Contact contact = [SELECT Id,email,Is_Account_Secret__c FROM Contact  WHERE email != null AND (NOT email like 'dummy%') AND Is_Account_Secret__c =: isSecretAccount Limit 1];
        for(Case caseObj : caseList){
            caseObj.Account = account;
            caseObj.contact = contact;
            caseObj.contactId = contact.Id;
            caseObj.accountId = account.Id;
        }
        return caseList;
    }

    /************************ */

    public static Contract createContract(Boolean doInsert) {
        Account acc = createAccount(true);

        Contract cntrct = createContract(false, acc.Id);

        if (doInsert) {
            insert cntrct;
        }

        return cntrct;
    }

    /************************ */

    public static Account createAccount(Boolean doInsert) {
        Account acc = new Account();
        acc.Name = 'TDC';
        acc.Inactive__c = false;
        acc.Status__c = Dictionary.ACCOUNT_STATUS_STRING_AKTIV;
        acc.RecordTypeId = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Account').get(Dictionary.ACCOUNT_RECORDTYPE_DEVNAME_SMALL);
        acc.Company_Do_Not_Call__c = 'False';
        acc.Company_Email_Opt_Out__c = 'False';
        acc.Segment_Level2__c = Dictionary.ACCOUNT_SEGMENT_LEVEL2_SOHO;
        acc.IsMasterDeleted__c = false;

        if (doInsert) {
            insert acc;
        }

        return acc;
    }

    /********** */
    public static Contact createContact(Boolean doInsert, String accountId) {
        Contact con = new Contact();

        List<Contact> contacts = [SELECT Id From Contact WHERE Email = 'test@tdc.dk'];
        if (contacts.size () == 0) {
            con.FirstName = 'John';
            con.LastName = 'Johnsen';
            con.Email = 'test@tdc.dk';
            con.Phone = '12345678';
            con.MobilePhone = '12345678';
            con.AccountId = accountId;

            if (doInsert) {
                insert con;
            }
        }
        else {
            return contacts[0];
        }

        return con;
    }

    /********** */
       public static Contract createContract(Boolean doInsert, Id accountId) {
        Contract cntrct = new Contract();
        Contact contact = createContact(true, accountId);

        cntrct.Name = 'TDC Test Contract';
        cntrct.Status = Dictionary.CONTRACT_STATUS_DRAFT;
        cntrct.StartDate = System.today();
        cntrct.ContractTerm = 12;
        cntrct.AccountId = accountId;
        cntrct.OwnerExpirationNotice = '60';
        cntrct.ContractTerm = 36;
        cntrct.SubType__c = Dictionary.CONTRACT_SUBTYPE_STANDARD_PROPOSAL;
        cntrct.Main_Contract__c = Dictionary.CONTRACT_MAIN_CONTRACT_YES;
        cntrct.Extension_Option__c = Dictionary.CONTRACT_EXTENSION_OPTION_0;
        cntrct.Total_Contract_Value__c = 200000;
        cntrct.Product_Groups__c = Dictionary.CONTRACT_PRODUCT_GROUPS_MOBILE_TELEPHONY;
        cntrct.CompanySignedId = userinfo.getUserId();
        cntrct.CustomerSignedId = contact.Id;

        if (doInsert) {
            insert cntrct;
        }

        return cntrct;
    }

    /********** */

    public static List<Contract> createActiveContract(Id accountId, String OppyNumber, String prodGroup, Integer amountOfCVRecords) {

        List<ContentVersion> contentVersionValid = new List<ContentVersion>();
        List<Contract> Contracts = new List<Contract>(createContract(1, accountId));
        //insert Contracts;

        Contracts[0].AccountId = accountId;
        Contracts[0].SourceOpportunity__c = OppyNumber;
        Contracts[0].Product_Groups__c = prodGroup;
        Contracts[0].ContractTerm = 12;
        Contracts[0].Total_Contract_Value__c = 10000;
        insert Contracts;


        List<ContentVersion> contentVersioninValid = new List<ContentVersion>();

        for (Integer i = 0; i <= amountOfCVRecords; i++) {
            if (i <= (amountOfCVRecords/2)) {
                ContentVersion contVerValid = new ContentVersion(Title = 'Penguins' + i, PathOnClient = 'Penguins.PDF', VersionData = Blob.valueOf('Test Content'), IsMajorVersion = true);
                contentVersionValid.add(contVerValid);
            } else {
                ContentVersion contVerInvalid = new ContentVersion(Title = 'Penguins' + i, PathOnClient = 'Penguins.JPEG', VersionData = Blob.valueOf('Test Content'), IsMajorVersion = true);
                contentVersioninValid.add(contVerInvalid);
            }
        }
        insert contentVersionValid;
        insert contentVersioninValid;

        Map<Id, ContentDocument> validDocIds = new Map<Id, ContentDocument>([
                SELECT Id, LatestPublishedVersionId
                FROM ContentDocument
                WHERE LatestPublishedVersionId IN :contentVersionValid
        ]);

        Map<Id, ContentDocument> invalidDocIds = new Map<Id, ContentDocument>([
                SELECT Id, LatestPublishedVersionId
                FROM ContentDocument
                WHERE LatestPublishedVersionId IN :contentVersioninValid
        ]);
        Set<Id> ConDocValidIds = validDocIds.keySet();
        Set<Id> ConDocInvalidIds = invalidDocIds.keySet();
        List<ContentDocumentLink> contentDocValidList = new List<ContentDocumentLink>();
        for (Id c : ConDocValidIds) {
            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.LinkedEntityId = Contracts[0].Id;
            cdl.ContentDocumentId = c;
            cdl.ShareType = 'V';
            contentDocValidList.add(cdl);
        }
        insert contentDocValidList;

        List<ContentDocumentLink> contentDocinValidList = new List<ContentDocumentLink>();

        for (Id c : ConDocInvalidIds) {
            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.LinkedEntityId = Contracts[0].Id;
            cdl.ContentDocumentId = c;
            cdl.ShareType = 'V';
            contentDocinValidList.add(cdl);
        }

        insert contentDocinValidList;

        // Create Minimum spend commitment record.
        Minimum_Spend_Commitment__c msc = new Minimum_Spend_Commitment__c();
        msc.Contract__c = Contracts[0].Id;
        msc.Product_Group__c = prodGroup;
        msc.MSC_Year1__c = 100;
        msc.MSC_Year2__c = 200;
        msc.MSC_Year3__c = 300;
        insert msc;

        Contracts[0].Status = 'Active';
        update Contracts;

        return Contracts;
    }

    /****************Contract************************************ */
    public static List<Contract> createActiveContract(Id accountId, String OppyNumber, String prodGroup) {
        return createActiveContract(accountId, OppyNumber, prodGroup, 6);
    }

    public static List<Contract> createContract(Integer num) {

        List<Account> Accounts = createNewAccount(1);
        Insert Accounts;

        Contact contact = TestDataUtil.createContact(true, Accounts[0].Id);

        // Create contract
        List<Contract> contracts = new List<Contract>();

        for (Integer n = 0; n < num; n++) {
            Contract Con = new Contract();
            Con.Name = 'TDCContracttest';
            Con.Main_Contract__c = 'Yes';
            Con.Status = 'Draft';
            Con.AccountId = Accounts[0].Id;
            Con.SubType__c = 'MCD';
            Con.StartDate = System.today();
            Con.ContractTerm = 12;
            Con.Extension_Option__c = '36';
            Con.Total_Contract_Value__c = 200000;
            Con.CompanySignedId = userinfo.getUserId();
            Con.CustomerSignedId = contact.Id;

            contracts.add(Con);
        }
        return contracts;
    }

    public static List<Contract> createContract(Integer num, Id accountId) {
        Contact contact = TestDataUtil.createContact(true, accountId);

        List<Contract> contracts = createContract(num);
        for (Contract con : contracts) {
            con.AccountId = accountId;
            con.CompanySignedId = userinfo.getUserId();
            con.CustomerSignedId = contact.Id;
        }
        return contracts;
    }

    public static Contract createContract(Boolean doInsert, Id accountId, Id contactId) {
        Contract cntrct = new Contract();

        cntrct.Name = 'TDC Test Contract';
        cntrct.Status = Dictionary.CONTRACT_STATUS_DRAFT;
        cntrct.StartDate = System.today();
        cntrct.ContractTerm = 12;
        cntrct.AccountId = accountId;
        cntrct.OwnerExpirationNotice = '60';
        cntrct.ContractTerm = 36;
        cntrct.SubType__c = Dictionary.CONTRACT_SUBTYPE_STANDARD_PROPOSAL;
        cntrct.Main_Contract__c = Dictionary.CONTRACT_MAIN_CONTRACT_YES;
        cntrct.Extension_Option__c = Dictionary.CONTRACT_EXTENSION_OPTION_0;
        cntrct.Total_Contract_Value__c = 200000;
        cntrct.Product_Groups__c = Dictionary.CONTRACT_PRODUCT_GROUPS_MOBILE_TELEPHONY;
        cntrct.CompanySignedId = userinfo.getUserId();
        cntrct.CustomerSignedId = contactId;

        if (doInsert) {
            insert cntrct;
        }

        return cntrct;
    }


    /****************************** Product  */
        /***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 22-Sept-2015
    * @param : integer num = Number of product records to be created
    * @return : list<Product2>
    * @description : This method creates Product Records In Salesforce
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
    public static list<Product2> createProduct(integer num) {
        List <Product2> Products = new List <Product2>();
        for (integer n = 0; n < num; n++) {
            Product2 product = new Product2();
            product.name = 'testTDC1';
            product.Product_Number__c = generateRandomString(4);
            Products.add(product);
        }

        return Products;
    }

    /******************** Create Quote ***********************************/
    /*********************************************************************/ 
    public static SBQQ__Quote__c createQuote(Boolean doInsert, Id myTestAccountId, Id myTestOpportunityId, Id myTestContactId){

        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.SBQQ__Primary__c =true;
        q.SBQQ__Account__c = myTestAccountId;
        q.SBQQ__ExpirationDate__c = System.today() + 30;
        q.SBQQ__Status__c = 'Draft';
        q.SBQQ__Opportunity2__c = myTestOpportunityId;
        q.Customer_Signer__c = myTestContactId;
        q.SBQQ__SubscriptionTerm__c = 24;
        q.Contract_Startdate__c = System.today() + 1;
        q.Proposed_Contract_Name__c = 'Contract Name';
        q.Product_Groups__c = 'Employee Concepts - Mobile;IoT';
        q.SBQQ__SalesRep__c = UserInfo.getUserId();
        q.Parent_Products__c = 'A';
        
        if(doInsert){
            insert q; 
        }

        return q;
    }

    /*****************ContentDocumentlink ***************/
    public static ContentDocumentLink createContentDocumentLink(Boolean doInsert, String shareType, Id linkedRecordId, Id contentDocId) {
        ContentDocumentLink cdl = new ContentDocumentLink();

        cdl.LinkedEntityId = linkedRecordId;
        cdl.ShareType = shareType;
        cdl.ContentDocumentId = contentDocId;

        if (doInsert) {
            insert cdl;
        }

        return cdl;
    }

    /**********CREATE IPT_userdata__c**************/
    //Objective of the method: Creates desired number of IPT_userdata__c records which can be used in testclasses going forward
    //@numberOfRecords: Number of IPT_userdata__c records to be inserted
    public static  List<IPT_userdata__c> createIPTUserData(Integer numberOfRecords)
    {
        List<IPT_userdata__c>iptDataList = new list<IPT_userdata__c>();
        for(integer i=0;i<numberOfRecords;i++)
        {
            IPT_userdata__c iptData = new IPT_userdata__c(First_Name__c='test'+i);
            iptDataList.add(iptData);
        }
        return iptDataList;
    }

    /**********CREATE DealToolData__c**************/
    //Objective of the method: Creates desired number of DealToolData records which can be used in testclasses going forward
    //@numberOfRecords: Number of DealToolData__c records to be inserted
    public static  List<DealToolData__c> createDealToolData(Integer numberOfRecords)
    {
        List<DealToolData__c> dealtoolDataList = new list<DealToolData__c>();
        for(integer i=0;i<numberOfRecords;i++)
        {
            DealToolData__c dealtoolData = new DealToolData__c(LID__c='12345'+i);
            dealtoolDataList.add(dealtoolData);
        }
        return dealtoolDataList;
    }

    /**********CREATE Landline data**************/
    //Objective of the method: Creates desired number of Landline records which can be used in testclasses going forward
    //@numberOfRecords: Number of Landline records to be inserted
    public static  List<Landline_data__c> createLandlineData(Integer numberOfRecords)
    {
        List<Landline_data__c> landlineDataList = new list<Landline_data__c>();
        for(integer i=0;i<numberOfRecords;i++)
        {
            Landline_data__c landlineData = new Landline_data__c(LID__c='12345'+i);
            landlineDataList.add(landlineData);
        }
        return landlineDataList;
    }

    /**********CREATE Datasharing data**************/
    //Objective of the method: Creates desired number of Datasharing records which can be used in testclasses going forward
    //@numberOfRecords: Number of Landline records to be inserted
    public static  List<Datasharing__c> createDatasharingData(Integer numberOfRecords)
    {
        List<Datasharing__c> dataSharingDataList = new list<Datasharing__c>();
        for(integer i=0;i<numberOfRecords;i++)
        {
            Datasharing__c dataSharingData = new Datasharing__c();
            dataSharingData.LID__c = '12345'+i;
            dataSharingData.DDkort1Spec__c = 'Datadeling - Inaktiv - 23702097';
            dataSharingData.DDkort2Spec__c = 'Datadeling - Inaktiv - 23702263';
            dataSharingData.DDkort3Spec__c = 'Datadeling - Aktiv - 20420238';
            dataSharingDataList.add(dataSharingData);
        }
        return dataSharingDataList;
    }

    /**********CREATE Price Agreement data**************/
    //Objective of the method: Create price agreement data for testing
    //@numberOfRecords: Number of price agreement records to be inserted
    // SFT-7229
    public static  List<Price_Agreement__c> createPriceAgreementData(Integer numberOfRecords)
    {
        List<Price_Agreement__c> priceAgreementDataList = new list<Price_Agreement__c>();
        for(integer i=0;i<numberOfRecords;i++)
        {
            Price_Agreement__c priceagreementData = new Price_Agreement__c();
            priceagreementData.Name = 'Hest' + i;
            priceagreementData.Price_Agreement_Number__c = '99999';
            priceagreementData.Status__c = 'inactive';
            priceagreementData.ToBeDeleted__c = true;
            priceagreementData.Deactivated_Date__c = Date.newInstance(2022, 06, 09);
            priceAgreementDataList.add(priceagreementData);
        }

        return priceAgreementDataList;
    }


    /***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 22-Sept-2015
    * @param : Integer len = Length of random string to be generated
    * @return : String
    * @description : This method generates will be used to generate unique key to assign to unique field vlaue.
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
    public static String generateRandomString(Integer len) {
        final String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
        String randStr = '';
        while (randStr.length() < len) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            randStr += chars.substring(idx, idx + 1);
        }
        return randStr;
    }

}