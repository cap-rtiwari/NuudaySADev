/**********************************************************************************************************************
* @author Pradnya Sabnis
* @date 22-Sept-2015
* @description - This class includes all the generic test methods written for Tilbudmodul(TM)
* <B>Sprint:</B>Wave 1</BR>
* <B>History</B><BR/>
* <TABLE border="1" cellpadding="4">
* <TR><TD>VERSION</TD><TD>AUTHOR</TD><TD>DATE</TD><TD>RELEASE/REQUIREMENT</TD></TR>
* <TR><TD>1.0</TD><TD>Pradnya Sabnis</TD><TD>22-Sept-2015</TD><TD></TD></TR>
* </TABLE>
* Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Lars Østergaard           11-06-2021          SFT-5182: Changed to use UserService instead of UserUtil
**********************************************************************************************************************/
@isTest
public class TestDataUtil {

    /***********************************************************************************************************************
* @author :  Pradnya Sabnis
* @date 22-Sept-2015
* @param : integer num = Number of account records to be created
* @return : list<Account>
* @description : This test method creates Account test data to test the class Tilbudmodul(TM)
* <B>Sprint:</B>Wave 1</BR>  
* <B>High Level Process:</B>  <BR/>
* <B>Requirement :</B><BR/>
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

    /***********************************************************************************************************************
* @author :  Uday Kumar Karekallu
* @date 04-Apr-2019
* @param : integer num = Number of Contract records to be created
* @return : List<Contract>
* @description : This method creates Contract Test Data
**********************************************************************************************************************/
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


    /***********************************************************************************************************************
* @author :  Accenture
* @date 01-June-2023
* @param : integer num = Number of Enterprise sales opportunity records to be created
* @return : list<Opportunity>
* @description : This method creates  Enterprise sales Opportunity Test Data for TilbudmodulTest
* 
**********************************************************************************************************************/

    public static list<Opportunity> createNewEnterpriseSalesOpportunity(integer num) {
        List<Opportunity> opportunities = new List<Opportunity>();
        RecordType oppEnterpriseRecordType = [SELECT Id FROM RecordType WHERE SobjectType = 'Opportunity' AND DeveloperName = 'Enterprise_Sales' LIMIT 1];
        for (integer n = 0; n < num; n++) {
            Opportunity opportunity = new Opportunity();
            opportunity.name = 'TDCtest';
            opportunity.stagename = 'Prospecting';
            opportunity.RecordTypeId = oppEnterpriseRecordType.Id;
            opportunity.closedate = system.today().addMonths(3);
            opportunity.Duration__c = 12;
            opportunity.Manager_approval__c = true;

            opportunities.add(opportunity);
        }
        return opportunities;
    }


    /***********************************************************************************************************************
* @author :  Pradnya Sabnis
* @date 22-Sept-2015
* @param : String productid = Unique Product Id,String PricebookId = Unique Pricebook Id
* @return : list<PricebookEntry>
* @description : This method creates PriceBookEntry Test Data for TilbudmodulAPITest
* <B>Sprint:</B>Wave 1</BR>  
* <B>High Level Process:</B>  <BR/>
* <B>Requirement :</B><BR/>
**********************************************************************************************************************/
    public static List<PricebookEntry> preparePricebookEntry(String productid, String PricebookId) {
        return preparePricebookEntry(productid, PricebookId, 100);
    }

    public static List<PricebookEntry> preparePricebookEntry(String productId, String PricebookId, Decimal unitPrice) {
        List<PricebookEntry> lpricebookEntry = new List<PricebookEntry>();
        PricebookEntry pricebookEntry = new PricebookEntry();
        pricebookEntry.Product2Id = productId;
        pricebookEntry.Pricebook2Id = PricebookId;
        pricebookEntry.UnitPrice = unitPrice;
        pricebookEntry.IsActive = true;
        lpricebookEntry.add(pricebookEntry);
        return lpricebookEntry;
    }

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
        List <Product2> lProducts = new List <Product2>();
        for (integer n = 0; n < num; n++) {
            Product2 product = new Product2();
            product.name = 'testTDC1';
            product.Product_Number__c = generateRandomString(4);
            lProducts.add(product);
        }

        return lProducts;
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

    /**
     * Author: David Wiklund
     * Date: 28/09/2023
     * @param doInsert - Boolean - Insert records
     * @param accountId - Id - Id of Account to connect to subsidy
     * @param oppId - Id - Id of Opportunity to connect to subsidy
     * @param recTypeDevName - String - Developername of record type to set on record(s)
     * @param duration - String - Duration of Subsidy
     * @param numRecords - Integer - Amount of subsidies to create
     *
     * @return List<Subsidy__c>
     */

    public static List<Subsidy__c> createSubsidy(Boolean doInsert, Id accountId, Id oppId, String recTypeDevName, String duration, Integer numRecords) {
        List<Subsidy__c> subList = new List<Subsidy__c>();
        Id SMBRecTypeId = recTypeDevName == null ? null : RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Subsidy__c', recTypeDevName);
        for(Integer i = 0; i < numRecords; i++) {
            Subsidy__c subs = new Subsidy__c();
            subs.Account_Name__c = accountId;
            subs.Opportunity__c = oppId;
            subs.Contract_Start_Date__c = Date.today();
            subs.Contract_duration__c = duration == null ? '3' : duration;
            subs.RecordTypeId = SMBRecTypeId;
            subList.add(subs);
        }

        if(doInsert) insert subList;

        return subList;
    }

    /**************************************************************
Author: Bhushan Puri
Date: 19 May 2016
Release: Production Hotfix
Param: Integer
Return: List<User>
Description: This method updates the executes the Batch: UserUpdateBatch
**************************************************************/
    public static List<User> createUsers(Integer count) {
        List<String> MIDList = new List<String>();
        //Generate MIDs for User
        Blob b = Crypto.GenerateAESKey(128);
        String h = EncodingUtil.ConvertTohex(b);
        String uid = h.SubString(0, 7);


        for (Integer i = 0; i < count; i++) {
            MIDList.add('M' + uid);
        }
        Profile profile = [SELECT ID FROM Profile WHERE Name = 'Project  - Administrator'];
        List<User> userList = new List<User>();
        //Create User with above MID
        for (Integer i = 0; i < count; i++) {
            User user = new User
                    (
                            Alias = MIDList.get(i),
                            Email = 'test.test@test1c1l1assuser.com',
                            EmailEncodingKey = 'UTF-8',
                            LastName = '#Test',
                            LanguageLocaleKey = 'en_US',
                            LocaleSidKey = 'en_US',
                            ProfileId = profile.Id,
                            TimeZoneSidKey = 'America/Los_Angeles',
                            UserName = MIDList.get(i) + '.test@testclassuser.com',
                            MID__c = MIDList.get(i),
                            ManagerID = null
                    );
            userList.add(user);
        }
        return userList;
    }

    /**************************************************************
    Author: uday Kumar karekallu
    Date: 07 Sep 2020
    Return: List<User>
    Description: This method returns list of Users required in test class with specific role, profile and permission set associdated to
    **************************************************************/
    public static List<User> getUsers(Integer RecordsLimit, String Role, String Profile, String PermissionSets) {

        List<User> UsersList = new List<User>();
        Map<Id, PermissionSetAssignment> UseridsMAP = new Map<Id, PermissionSetAssignment>();
        Map<Id, SObject> usersMap = new Map<Id, SObject>();
        List<Id> users = new List<Id>();

        if (String.IsBlank(PermissionSets)) {
            //Permission sets should not be included
            List<String> permissionSetNames = new List<String>{
                    'Circumvent_Validation_Rules', 'Circumvent_Process_Builder', 'Circumvent_Triggers'
            };

            for (PermissionSetAssignment psa : [
                    SELECT Id, AssigneeId
                    FROM PermissionSetAssignment
                    WHERE PermissionSet.Name NOT IN :permissionSetNames AND Assignee.IsActive = TRUE
            ]) {
                UseridsMAP.put(psa.AssigneeId, psa);
            }
        }

        //if Permission sets should be included 
        if (String.isNotBlank(PermissionSets)) {
            List<String> PermissionSetList = PermissionSets.split(',');
            for (PermissionSetAssignment psa : [
                    SELECT Id, AssigneeId
                    FROM PermissionSetAssignment
                    WHERE PermissionSet.Name IN :PermissionSetList AND Assignee.IsActive = TRUE
            ]) {
                UseridsMAP.put(psa.AssigneeId, psa);
            }

        }

        //Converting to List as Map.keyset is not supported in Dynamic SOQL query
        users.addAll(UseridsMAP.keySet());

        try {

            String query = 'SELECT Id, ManagerId FROM User WHERE IsActive = true AND Manager.IsActive = true';

            //Adding filters
            if (String.isNotBlank(Role)) {
                query += ' AND UserRole.DeveloperName  = \'' + Role + '\'';
            }

            if (String.isNotBlank(Profile)) {
                query += ' AND Profile.Name = \'' + Profile + '\'';
            }

            if (!users.isEmpty()) {
                query += ' AND ID IN :users';
            }

            if (RecordsLimit != 0) {
                query += ' LIMIT ' + RecordsLimit;
            }

            try {
                usersMap = new Map<Id, SObject>(Database.query(query));
            } catch (exception ex) {
                system.debug('e' + ex.getMessage());
                UtilityController.createProcessTransactionRecord('Featching User Issue', ex.getMessage(), String.valueOf(ex.getLineNumber()), null);
            }

            return usersMap.values();
        } catch (Exception ex) {
            UtilityController.createProcessTransactionRecord('Featching User Issue', ex.getMessage(), String.valueOf(ex.getLineNumber()), null);
            system.debug('Error => ' + ex.getMessage());
            throw new AuraHandledException(ex.getMessage());
        }

    }
    /**
     * @param accountId
     * @param OppyNumber
     * @param prodGroup
     *
     * @return List<Contract>
     */
    public static List<Contract> createActiveContract(Id accountId, String OppyNumber, String prodGroup) {
        return createActiveContract(accountId, OppyNumber, prodGroup, 6);
    }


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

    /*
* Author: Nicky Torstensson
* Date: 22-08-2019
*/
    public static Lead createLead(Boolean doInsert) {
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
        ld.Product_of_Interest__c = 'Access generelt';

        if (doInsert) {
            insert ld;
        }

        return ld;
    }

    public static List<Lead> createLeads(Boolean doInsert, Integer numOfRecords) {
        List<Lead> leads = new List<Lead>();

        for (Integer i = 0; i < numOfRecords; i++) {
            Lead ld = createLead(false);
            leads.add(ld);
        }

        if (doInsert) {
            insert leads;
        }

        return leads;
    }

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

    // To create an account with Credit warning 'Green', assigned value to Permanent_Credit_Limit_Amount__c
    public static Account createCreditAccount(Boolean doInsert) {
        Account acc = new Account();
        acc.Name = 'TDC';
        acc.Inactive__c = false;
        acc.Status__c = Dictionary.ACCOUNT_STATUS_STRING_AKTIV;
        acc.RecordTypeId = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Account').get(Dictionary.ACCOUNT_RECORDTYPE_DEVNAME_SMALL);
        acc.Company_Do_Not_Call__c = 'False';
        acc.Company_Email_Opt_Out__c = 'False';
        acc.Segment_Level2__c = Dictionary.ACCOUNT_SEGMENT_LEVEL2_SOHO;
        acc.IsMasterDeleted__c = false;
        acc.Permanent_Credit_Limit_Amount__c = 25000;

        if (doInsert) {
            insert acc;
        }

        return acc;
    }

    public static List<Account> createAccounts(Boolean doInsert, Integer numOfRecords) {
        List<Account> accs = new List<Account>();

        for (Integer i = 0; i < numOfRecords; i++) {
            Account acc = createAccount(false);
            accs.add(acc);
        }

        if (doInsert) {
            insert accs;
        }

        return accs;
    }

    public static Contact createContact(Boolean doInsert) {
        Account acc = createAccount(true);

        Contact con = new Contact();
        con.FirstName = 'John';
        con.LastName = 'Johnsen';
        con.AccountId = acc.Id;
        con.Email = 'test@tdc.dk';
        con.Phone = '12345678';
        con.MobilePhone = '12345678';
        con.Inactive__c = false;

        if (doInsert) {
            insert con;
        }

        return con;
    }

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

    public static Opportunity createOpportunity(Boolean doInsert) {
        Account acc = createAccount(true);

        Opportunity opp = createOpportunity(false, acc.Id);

        if (doInsert) {
            insert opp;
        }

        return opp;
    }

    public static Opportunity createOpportunity(Boolean doInsert, Id accountId) {
        Opportunity opp = createOpportunity(false, accountId, Dictionary.OPPORTUNITY_RECORDTYPE_DEVNAME_ACTIMIZER);

        if (doInsert) {
            insert opp;
        }

        return opp;
    }

    public static Opportunity createOpportunity(Boolean doInsert, Id accountId, String recordTypeDeveloperName) {
        Map<String, Id> mapOfRecordTypeIdByDeveloperName = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Opportunity');
        Opportunity opp = new Opportunity();

        opp.AccountId = accountId;
        opp.Name = 'SIM Card Sale';
        opp.StageName = Dictionary.OPPORTUNITY_STAGENAME_NEW;
        opp.CloseDate = System.today().addMonths(3);
        opp.Amount = 7500;
        opp.Duration__c = 12;
        opp.Total_Contract_Value_TCV__c = 10000;
        opp.RecordTypeId = mapOfRecordTypeIdByDeveloperName.get(recordTypeDeveloperName);

        if (doInsert) {
            insert opp;
        }

        return opp;
    }

    public static void createAccountOpportunityAndContract() {
        List<Account> existingAccounts = TestDataUtil.createNewAccount(1);
        for (Account acc : existingAccounts) {
            acc.UltimateMotherKIS__c = '1234';
            acc.Inactive__c = false;
        }
        insert existingAccounts;

        List<Opportunity> existingOpps = TestDataUtil.createNewOpportunity(1);
        for (Opportunity opp : existingOpps) {
            opp.AccountId = existingAccounts[0].Id;
            opp.Duration__c = 12;
            opp.Total_Contract_Value_TCV__c = 2;
        }
        insert existingOpps;

        Test.startTest();
        TestDataUtil.createActiveContract(existingAccounts[0].Id, '', 'IoT');
        Test.stopTest();
    }

    public static User createUser(Boolean doInsert, String profileName, String roleName, String departmentName) {

        Blob b = Crypto.GenerateAESKey(128);
        String h = EncodingUtil.ConvertTohex(b);
        String uid = h.SubString(0, 4);

        String mId = 'TEST' + uid;
        String userNameAndEmail = mId + 'test.test@test1c1l1assuser.com';
        User usr = new User();

        usr.Alias = mId;
        usr.Department = departmentName;
        usr.Email = userNameAndEmail;
        usr.EmailEncodingKey = 'UTF-8';
        usr.FirstName = 'John';
        usr.LastName = 'Johnsen';
        usr.LanguageLocaleKey = 'da';
        usr.LocaleSidKey = 'da_DK';
        usr.ProfileId = UserService.getMapOfProfileIdsByName().get(profileName);
        usr.UserRoleId = UserService.getMapOfUserRoleIdsByDeveloperName().get(roleName);
        usr.TimeZoneSidKey = 'Europe/Berlin';
        usr.UserName = userNameAndEmail;
        usr.MID__c = mId;
        usr.ManagerID = null;

        if (doInsert) {
            insert usr;
        }

        return usr;
    }

    public static Event createEvent(Boolean doInsert) {
        Event evt = new Event();

        evt.Subject = 'Call with a prospect';
        evt.StartDateTime = System.now().addDays(1);
        evt.EndDateTime = System.now().addDays(1).addHours(1);
        evt.Status__c = Dictionary.ACTIVITY_STATUS_BOOKED;
        evt.Type = Dictionary.EVENT_TYPE_CLIENT_VISITS;

        if (doInsert) {
            insert evt;
        }

        return evt;
    }

    public static Campaign createCampaign(Boolean doInsert) {
        Campaign camp = new Campaign();

        camp.Name = 'Awesome Campaign 2019';

        if (doInsert) {
            insert camp;
        }

        return camp;
    }

    public static Campaign createCampaign(Boolean doInsert, Id accountId) {
        Campaign camp = createCampaign(false);
        camp.Account__c = accountId;

        if (doInsert) {
            insert camp;
        }

        return camp;
    }

    public static Account_Campaign_Member__c createAccountCampaignMember(Boolean doInsert) {
        Account acc = createAccount(true);
        Account_Campaign_Member__c acm = createAccountCampaignMember(false, acc.Id);

        if (doInsert) {
            insert acm;
        }

        return acm;
    }

    public static Account_Campaign_Member__c createAccountCampaignMember(Boolean doInsert, Id accountId) {
        Account_Campaign_Member__c acm = new Account_Campaign_Member__c();
        Campaign camp = createCampaign(true, accountId);

        acm.Account__c = accountId;
        acm.Campaign__c = camp.Id;
        acm.Name = camp.Name;
        acm.Status__c = Dictionary.ACM_STATUS_NEW;
        acm.Priority__c = Dictionary.ACM_PRIORITY_MEDIUM;

        if (doInsert) {
            insert acm;
        }

        return acm;
    }

    public static List<Account_Campaign_Member__c> createAccountCampaignMembers(Boolean doInsert, Integer numOfRecords, Id accountId, Id campaignId, String recordTypeDeveloperName) {
        Map<String, Id> mapOfRecordTypeIdByDeveloperName = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Account_Campaign_Member__c');
        List<Account_Campaign_Member__c> acms = new List<Account_Campaign_Member__c>();

        for (Integer i = 0; i < numOfRecords; i++) {
            Account_Campaign_Member__c acm = new Account_Campaign_Member__c();

            acm.Account__c = accountId;
            acm.Campaign__c = campaignId;
            acm.Name = 'BH Konkurrent bindingsudløb';
            acm.Status__c = Dictionary.ACM_STATUS_NEW;
            acm.Priority__c = Dictionary.ACM_PRIORITY_MEDIUM;
            acm.RecordTypeId = mapOfRecordTypeIdByDeveloperName.get(recordTypeDeveloperName);

            acms.add(acm);
        }


        if (doInsert) {
            insert acms;
        }

        return acms;
    }

    public static Case createCase(Boolean doInsert) {
        Account acc = createAccount(true);
        Contact contact = createContact(true, acc.Id);
        Opportunity oppty = createOpportunity(true, acc.Id);
        Case cs = new Case();
        cs.Subject = 'New Case';
        cs.Description = 'Awesome description';
        cs.AccountId = acc.Id;
        cs.Opportunity__c = oppty.Id;
        cs.ContactId = contact.Id;

        if (doInsert) {
            insert cs;
        }

        return cs;
    }

    public static Case createCase(Boolean doInsert, String developerName) {
        Account acc = createAccount(true);
        Contact contact = createContact(true, acc.Id);
        Opportunity oppty = createOpportunity(true, acc.Id);
        Case cs = new Case();
        cs.Subject = 'New Case';
        cs.Description = 'Awesome description';
        cs.AccountId = acc.Id;
        cs.Opportunity__c = oppty.Id;
        cs.ContactId = contact.Id;
        cs.RecordTypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Case', developerName);

        if (doInsert) {
            insert cs;
        }

        return cs;
    }

    public static Case createCase(Boolean doInsert, Id accountId, Id opptyId) {
        Case cs = new Case();
        cs.Subject = 'New Case';
        cs.Description = 'Awesome description';
        cs.AccountId = accountId;
        cs.Opportunity__c = opptyId;

        if (doInsert) {
            insert cs;
        }

        return cs;
    }

    public static Case createCase(Boolean doInsert, String developerName, Id accountId, Id opptyId) {
        Case cs = new Case();
        cs.Subject = 'New Case';
        cs.Description = 'Awesome description';
        cs.AccountId = accountId;
        cs.Opportunity__c = opptyId;
        cs.RecordTypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Case', developerName);


        if (doInsert) {
            insert cs;
        }

        return cs;
    }

    public static Task createTask(Boolean doInsert, Id whatId, Id whoId) {
        Task t = new Task();

        t.Subject = 'Task subject';
        t.WhatId = whatId;
        t.WhoId = whoId;

        if (doInsert) {
            insert t;
        }

        return t;
    }

    public static Task createTask(Boolean doInsert, Id whatId, Id whoId, String developerName) {
        Task t = new Task();

        t.Subject = 'Task subject';
        t.WhatId = whatId;
        t.WhoId = whoId;
        t.RecordTypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Task', developerName);


        if (doInsert) {
            insert t;
        }

        return t;
    }

    public static ContentVersion createContentVersion(Boolean doInsert, String typeOfFile) {
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Document_Completed';
        cv.PathOnClient = cv.Title + '.' + typeOfFile;
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;

        if (doInsert) {
            insert cv;
        }

        return cv;
    }

    /*
@author :Srinath Vallab - Accenture
Date    :19/11/2019
*/
    public static Finance_Sign_off__c createFinanceSignOff(Boolean doInsert, Id accountId, Id opptyId, String prodGroup) {
        Finance_Sign_off__c finRec = new Finance_Sign_off__c();
        finRec.Account__c = accountId;
        finRec.Opportunity__c = opptyId;
        finRec.Product_Group__c = prodGroup;
        if (doInsert) {
            insert finRec;
        }
        return finRec;
    }

    public static List<ContentVersion> createContentVersions(Boolean doInsert, Integer numOfRecords, String typeOfFile) {
        List<ContentVersion> cvs = new List<ContentVersion>();

        for (Integer i = 0; i < numOfRecords; i++) {
            ContentVersion cv = createContentVersion(false, typeOfFile);
            cv.Title = cv.Title + ' ' + i;
            cvs.add(cv);
        }

        if (doInsert) {
            insert cvs;
        }

        return cvs;
    }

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

    public static Contract createContract(Boolean doInsert) {
        Account acc = createAccount(true);

        Contract cntrct = createContract(false, acc.Id);

        if (doInsert) {
            insert cntrct;
        }

        return cntrct;
    }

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

    public static Product2 createProduct(Boolean doInsert) {
        Product2 product = new Product2();
        product.Name = 'testTDC1';
        product.Product_Number__c = generateRandomString(4);

        if (doInsert) {
            insert product;
        }

        return product;
    }

    public static List<Product2> createProducts(Boolean doInsert, Integer numOfRecords) {
        List<Product2> products = new List<Product2>();

        for (Integer i = 0; i < numOfRecords; i++) {
            Product2 product = createProduct(false);
            product.Name = product.Name + ' ' + i;
            product.IsActive = true;
            products.add(product);
        }

        if (doInsert) {
            insert products;
        }

        return products;
    }

    //Create a Price Log Access Average record
    public static List<Price_Log__c> createPriceLog(Boolean doInsert, Integer num, ID OppId, Id AccessRecordTypeId, Id DataConsultant, Id CaseId) {

        List<Price_Log__c> PriceLogs = new List<Price_Log__c>();

        for (Integer i = 0; i < num; i++) {
            Price_Log__c pl = new Price_Log__c();
            pl.RecordTypeId = AccessRecordTypeId;
            pl.Opportunity__c = OppId;
            pl.Customer_Type__c = 'Existing Costumer';
            pl.Platform__c = 'Internet';
            pl.Case__c = CaseId;
            pl.Competitors__c = 'Global Connect';
            pl.Total_Average_Price__c = 200;
            pl.Number_of_Fiber__c = 30;
            pl.Contract_length_in_months__c = 2;
            pl.Contract_Year__c = '2020';
            pl.Data_Consultant__c = DataConsultant;
            pl.Regulatory_or_Operator__c = 'Regulatory';
            pl.ACV_MV_After__c = 1000;
            pl.ACV_MV_Before__c = 2000;
            pl.FAC_Margin_Regulatory_Accountancy__c = 10;
            pl.VAC_Margin_Regulatory_Accountancy__c = 10;
            PriceLogs.add(pl);
        }

        if (doInsert && !PriceLogs.IsEmpty()) {
            Insert PriceLogs;
        }

        return PriceLogs;
    }

    //Create a Billing Account record
    public static List<Billing_Account__c> createBillingAccount(Integer noOfBillingAccount, Id accid) {
        List<Billing_Account__c> baList = new List<Billing_Account__c>();
        for (Integer i = 1; i <= noOfBillingAccount; i++) {
            Billing_Account__c ba = new Billing_Account__c();
            ba.BAN_Name__c = 'BAN00' + i;
            ba.BAN_id__c = 'test' + i;
            ba.Salesforce_Account__c = accid;
            baList.add(ba);
        }
        insert baList;
        return baList;
    }

    //Create an Account Team Member for SFT-6269
    public static AccountTeamMember createAccountTeamMember(Boolean doInsert) {

        Account acc = createAccount(true);

        AccountTeamMember newAccTeamRec = new AccountTeamMember();
        newAccTeamRec.AccountId = acc.Id;
        newAccTeamRec.AccountAccessLevel = 'Read';
        newAccTeamRec.CaseAccessLevel = 'Read';
        newAccTeamRec.ContactAccessLevel = 'Read';
        newAccTeamRec.OpportunityAccessLevel = 'Read';
        newAccTeamRec.TeamMemberRole = 'Cloud Specialist';
        newAccTeamRec.UserId = UserInfo.getUserId();

        if (doInsert) {
            insert newAccTeamRec;
        }

        return newAccTeamRec;

    }
    public static List<Pricebook2> createNewSimpleSalesPricebook() {
        List<Pricebook2> pricebookList = new List<Pricebook2>();
        Pricebook2 simpleSalesPriceBook = new Pricebook2();
        simpleSalesPriceBook.Name = 'Simple Sales Price Book';
        simpleSalesPriceBook.IsActive = true;
        pricebookList.add(simpleSalesPriceBook);
        return pricebookList;
    }
// Quote Creation
    /**
     * Creates Quotes can use any amount of variables it will create required records
     * @param doInsert - Boolean
     * @param numRecords - Integer
     * @param accountId - Id
     * @param oppId - Id
     * @param conId - Id
     *
     * @return List<SBQQ__Quote__c>
     */
    public static List<SBQQ__Quote__c> createQuote() {
        return createQuote(false);
    }
    /**
         * Creates Quotes can use any amount of variables it will create required records
         * @param doInsert - Boolean
         * @param numRecords - Integer
         * @param accountId - Id
         * @param oppId - Id
         * @param conId - Id
         *
         * @return List<SBQQ__Quote__c>
         */
    public static List<SBQQ__Quote__c> createQuote(Boolean doInsert) {
        return createQuote(doInsert, 1);
    }
    /**
         * Creates Quotes can use any amount of variables it will create required records
         * @param doInsert - Boolean
         * @param numRecords - Integer
         * @param accountId - Id
         * @param oppId - Id
         * @param conId - Id
         *
         * @return List<SBQQ__Quote__c>
         */
    public static List<SBQQ__Quote__c> createQuote(Boolean doInsert, Integer numRecords) {
        Account acc = TestDataUtil.createAccount(true);
        return createQuote(doInsert, numRecords, acc.Id);
    }
    /**
         * Creates Quotes can use any amount of variables it will create required records
         * @param doInsert - Boolean
         * @param numRecords - Integer
         * @param accountId - Id
         * @param oppId - Id
         * @param conId - Id
         *
         * @return List<SBQQ__Quote__c>
         */
    public static List<SBQQ__Quote__c> createQuote(Boolean doInsert, Integer numRecords, Id accountId) {
        Opportunity opp = TestDataUtil.createOpportunity(true, accountId);
        return createQuote(doInsert, numRecords, accountId, opp.Id);
    }
    /**
         * Creates Quotes can use any amount of variables it will create required records
         * @param doInsert - Boolean
         * @param numRecords - Integer
         * @param accountId - Id
         * @param oppId - Id
         * @param conId - Id
         *
         * @return List<SBQQ__Quote__c>
         */
    public static List<SBQQ__Quote__c> createQuote(Boolean doInsert, Integer numRecords, Id accountId, Id oppId) {
        Contact con = TestDataUtil.createContact(true, accountId);
        return createQuote(doInsert, numRecords, accountId, oppId, con.Id);
    }
    /**
     * Creates Quotes can use any amount of variables it will create required records
     * @param doInsert - Boolean
     * @param numRecords - Integer
     * @param accountId - Id
     * @param oppId - Id
     * @param conId - Id
     *
     * @return List<SBQQ__Quote__c>
     */
    public static List<SBQQ__Quote__c> createQuote(Boolean doInsert, Integer numRecords, Id accountId, Id oppId, Id conId) {
        List<SBQQ__Quote__c> quoteList = new List<SBQQ__Quote__c>();
        for(Integer i=0; i < numRecords; i++) {
            SBQQ__Quote__c q = new SBQQ__Quote__c();
            q.SBQQ__Primary__c = i == 0 ? true : false;
            q.SBQQ__Account__c = accountId;
            q.SBQQ__Opportunity2__c = oppId;
            q.Customer_Signer__c = conId;
            q.SBQQ__SubscriptionTerm__c = 24;
            q.Contract_Startdate__c = System.today() + 1;
            q.Proposed_Contract_Name__c = 'Contract Name';
            q.Product_Groups__c = 'Employee Concepts - Mobile;IoT';
            q.SBQQ__SalesRep__c = UserInfo.getUserId();
            quoteList.add(q);
        }
        if(doInsert) insert quoteList;
        return quoteList;
    }

}