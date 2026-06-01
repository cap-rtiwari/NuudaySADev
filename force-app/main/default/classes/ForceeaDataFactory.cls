public class ForceeaDataFactory {

    // returns definitions for: Cases
    public static Map<String, FObject> getContracts(Integer contractCount, Map<String, FObject> templateObj) {
        templateObj.put('Contract', new FObject('Contract')
                .setNumberOfRecords(contractCount)
                .setDefinition('Name', 'static value(Contract-)')
                .setDefinition('Name', 'random type(string) minLength(5) maxLength(5) startWith(upper) include(digit)')
                .setDefinition('Main_Contract__c', 'random type(picklist)')
                .setDefinition('Status', 'static value(Status)')
                .setDefinition('AccountId', 'random lookup(Account) source(forceea)')
                .setDefinition('StartDate', 'random type(date) from(2020-07-07) to(2020-07-31)')
                .setDefinition('ContractTerm', 'random type(number) from(3) to(72) scale(0)')
                .setDefinition('Extension_Option__c', 'random type(picklist)')
                .setDefinition('SubType__c', 'random type(list) value(MCD, Standard Proposal, Tender)')
                .setDefinition('Total_Contract_Value__c', 'random type(number) from(10000) to(20000) scale(0)')
        );
        return templateObj;
    }

    // returns definitions for: Cases
    public static Map<String, FObject> getCases(Integer caseCount, Map<String, FObject> templateCase) {
        templateCase.put('Case', new FObject('Case')
                .setNumberOfRecords(caseCount)
                .setDefinition('RecordTypeId', 'static value(Customer_Care_Service)')
                .setDefinition('Description', 'random type(string) minLength(5) maxLength(255) startWith(upper) include(digit)')
                .setDefinition('Subject', 'random type(string) minLength(5) maxLength(255) startWith(upper) include(digit)')
                .setDefinition('Origin', 'random type(picklist)')
                .setDefinition('Status', 'static value(New)')
                .setDefinition('Type__c', 'static value(Complaint)')
                .setDefinition('Sub_Type__c', 'static value(Standard Complaint)')
                .setDefinition('SuppliedPhone', 'random type(phone) format("(30) DDD dD-00-DD")')
                .setDefinition('Reason_for_missing_Account_Contact__c', 'static value(None)')
                .setDefinition('SuppliedEmail', 'random type(email)')
                .setDefinition('AccountId', 'random lookup(Account) source(forceea)')
                .setDefinition('ContactId', 'random lookup(Contact) source(forceea)')
        );
        return templateCase;
    }

    // returns definitions for: Contacts
    public static Map<String, FObject> getContacts(Integer contactCount, Map<String, FObject> templateContacts) {
        templateContacts.put('Contact', new FObject('Contact')
                .setNumberOfRecords(contactCount)
                .setDefinition('FirstName', 'random type(firstname) group(name)')
                .setDefinition('LastName', 'random type(lastname) group(name)')
                .setDefinition('AccountId', 'random lookup(Account) source(forceea)')
                .setDefinition('Title', 'random type(list) value(Developer, CFO, Account Manager, CEO, Logistics Manager)')
                .setDefinition('Email', 'random type(email)')
                .setDefinition('RecordTypeId', 'static value(Default_Contact_Record_Type)')
                .setDefinition('MobilePhone', 'random type(phone) format("(30) DDD dD-00-DD")')
        );
        return templateContacts ;
    }

    // returns definitions for: Accounts
    public static Map<String, FObject> getSMBSmallMediumAccounts(Integer accountCount, Map<String, FObject> templateAccounts) {
        templateAccounts.put('Account', new FObject('Account')
                .setNumberOfRecords(accountCount)
                .setDefinition('Name', 'static value(SMBSmallMedium-) ')
                .setDefinition('Name', 'random type(string) minLength(5) maxLength(5) startWith(upper) include(digit)')
                .setDefinition('Phone', 'random type(phone) format("(30) DDD dD-00-DD")')
                .setDefinition('Industry', 'random type(picklist)')
                .setDefinition('IsMasterDeleted__c', 'static value(true)')
                .setDefinition('Rating', 'static value(Hot)')
                .setDefinition('Site', 'random type(url)')
                .setDefinition('Head_Segment__c', 'static value(SMB - Small Medium Business)')
                .setDefinition('Segment_Level1__c', 'static value(E)')
                .setDefinition('Segment_Level2__c', 'static value(B)')
                .setDefinition('Segment_Level3__c', 'static value(SA)')
                .setDefinition('Segment_Level4__c', 'static value(SA14)')
                .setDefinition('Segment_Type__c', 'static value(SA14)')
                .setDefinition('RecordTypeId', 'static value(Medium_Accounts)')
                .setDefinition('KIS_Number__c', 'random type(number) from(1000) to(9999) scale(-3)')
                .setDefinition('KIS_Number__c', 'static value(-)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(-)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(-)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(.)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(.)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(.)')
                .setDefinition('KIS_Number__c', 'random type(number) from(100000) to(999999) scale(-5)')
        );

        // templateAccounts = getKisNumber(templateAccounts);
        return templateAccounts ;
    }

    // returns definitions for: Accounts
    public static FObject insertAccount(Integer numOfAccounts) {
        FObject newAccount = new FObject('Account')
                .setNumberOfRecords(numOfAccounts)
                .setDefinition('Name', 'random type(list) value(SMBSmallMedium-,Business Solutions-,Enterprise Solutions-)')
                .setDefinition('Name', 'random type(string) minLength(5) maxLength(5) startWith(upper) include(digit)');

        FObject createdAccount = newAccount.createRecords();
        Account createdAcc = (Account) createdAccount.getRecords()[0];
        newAccount.setDefinitionForUpdate(Account.Phone, 'random type(phone) format("(30) DDD dD-00-DD")')
                .setDefinitionForUpdate(Account.Industry, 'random type(picklist)')
                .setDefinitionForUpdate(Account.IsMasterDeleted__c, 'static value(true)')
                .setDefinitionForUpdate(Account.Rating, 'static value(Hot)')
                .setDefinitionForUpdate(Account.Site, 'random type(url)');
        if (createdAcc.Name.contains('SMBSmallMedium')) {
            newAccount.setDefinitionForUpdate(Account.Head_Segment__c, 'static value(SMB - Small Medium Business)')
                    .setDefinitionForUpdate(Account.Segment_Level1__c, 'static value(E)')
                    .setDefinitionForUpdate(Account.Segment_Level2__c, 'static value(B)')
                    .setDefinitionForUpdate(Account.Segment_Level3__c, 'static value(SA)')
                    .setDefinitionForUpdate(Account.Segment_Level4__c, 'static value(SA14)')
                    .setDefinitionForUpdate(Account.Segment_Type__c, 'static value(SA14)')
                    .setDefinitionForUpdate(Account.RecordTypeId, 'static value(Medium_Accounts)');
        } else if (createdAcc.Name.contains('Business Solutions')) {
            newAccount.setDefinitionForUpdate(Account.Head_Segment__c, 'static value(Business Solutions)')
                    .setDefinitionForUpdate(Account.Segment_Level1__c, 'static value(E)')
                    .setDefinitionForUpdate(Account.Segment_Level2__c, 'static value(B)')
                    .setDefinitionForUpdate(Account.Segment_Level3__c, 'static value(BA)')
                    .setDefinitionForUpdate(Account.Segment_Level4__c, 'static value(BAB)')
                    .setDefinitionForUpdate(Account.Segment_Level5__c, 'static value(BAB2)')
                    .setDefinitionForUpdate(Account.Segment_Type__c, 'static value(BP25)')
                    .setDefinitionForUpdate(Account.RecordTypeId, 'static value(Medium_Accounts)');
        } else if (createdAcc.Name.contains('Enterprise Solutions')) {
            newAccount.setDefinitionForUpdate(Account.Head_Segment__c, 'static value(Enterprise Solutions)')
                    .setDefinitionForUpdate(Account.Segment_Level1__c, 'static value(E)')
                    .setDefinitionForUpdate(Account.Segment_Level2__c, 'static value(KA)')
                    .setDefinitionForUpdate(Account.Segment_Level3__c, 'static value(KE1)')
                    .setDefinitionForUpdate(Account.Segment_Level4__c, 'static value(IIE)')
                    .setDefinitionForUpdate(Account.Segment_Level5__c, 'static value(IIEB)')
                    .setDefinitionForUpdate(Account.Segment_Type__c, 'static value(K1CB)')
                    .setDefinitionForUpdate(Account.RecordTypeId, 'static value(Large_Accounts)');
        }
        newAccount.setDefinitionForUpdate(Account.KIS_Number__c, 'random type(number) from(1000) to(9999) scale(-3)')
                .setDefinitionForUpdate(Account.KIS_Number__c, 'static value(-)')
                .setDefinitionForUpdate(Account.KIS_Number__c, 'random type(number) from(10) to(99) scale(-1)')
                .setDefinitionForUpdate(Account.KIS_Number__c, 'static value(-)')
                .setDefinitionForUpdate(Account.KIS_Number__c, 'random type(number) from(10) to(99) scale(-1)')
                .setDefinitionForUpdate(Account.KIS_Number__c, 'static value(-)')
                .setDefinitionForUpdate(Account.KIS_Number__c, 'random type(number) from(10) to(99) scale(-1)')
                .setDefinitionForUpdate(Account.KIS_Number__c, 'static value(.)')
                .setDefinitionForUpdate(Account.KIS_Number__c, 'random type(number) from(10) to(99) scale(-1)')
                .setDefinitionForUpdate(Account.KIS_Number__c, 'static value(.)')
                .setDefinitionForUpdate(Account.KIS_Number__c, 'random type(number) from(10) to(99) scale(-1)')
                .setDefinitionForUpdate(Account.KIS_Number__c, 'static value(.)')
                .setDefinitionForUpdate(Account.KIS_Number__c, 'random type(number) from(100000) to(999999) scale(-5)');

        newAccount.updateFields();
        newAccount.insertRecords(true);
        System.debug(newAccount.getInsertedRecords());
        return newAccount;
    }

    // returns definitions for: Accounts
    public static Map<String, FObject> getBusinessSolutionsAccounts(Integer accountCount, Map<String, FObject> templateAccounts) {
        templateAccounts.put('Account', new FObject('Account')
                .setNumberOfRecords(accountCount)
                .setDefinition('Name', 'static value(Business Solutions-)')
                .setDefinition('Name', 'random type(string) minLength(5) maxLength(5) startWith(upper) include(digit)')
                .setDefinition('Phone', 'random type(phone) format("(30) DDD dD-00-DD")')
                .setDefinition('Industry', 'random type(picklist)')
                .setDefinition('IsMasterDeleted__c', 'static value(true)')
                .setDefinition('Rating', 'static value(Hot)')
                .setDefinition('Site', 'random type(url)')
                .setDefinition('Head_Segment__c', 'static value(Business Solutions)')
                .setDefinition('Segment_Level1__c', 'static value(E)')
                .setDefinition('Segment_Level2__c', 'static value(B)')
                .setDefinition('Segment_Level3__c', 'static value(BA)')
                .setDefinition('Segment_Level4__c', 'static value(BAB)')
                .setDefinition('Segment_Level5__c', 'static value(BAB2)')
                .setDefinition('Segment_Type__c', 'static value(BP25)')
                .setDefinition('RecordTypeId', 'static value(Medium_Accounts)')
                .setDefinition('KIS_Number__c', 'random type(number) from(1000) to(9999) scale(-3)')
                .setDefinition('KIS_Number__c', 'static value(-)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(-)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(-)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(.)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(.)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(.)')
                .setDefinition('KIS_Number__c', 'random type(number) from(100000) to(999999) scale(-5)')
        );
        return templateAccounts ;
    }
    // returns definitions for: Accounts
    public static Map<String, FObject> getEnterpriseSolutionsAccounts(Integer accountCount, Map<String, FObject> templateAccounts) {
        templateAccounts.put('Account', new FObject('Account')
                .setNumberOfRecords(accountCount)
                .setDefinition('Name', 'static value(Enterprise Solutions-)')
                .setDefinition('Name', 'random type(string) minLength(5) maxLength(5) startWith(upper) include(digit)')
                .setDefinition('Phone', 'random type(phone) format("(30) DDD dD-00-DD")')
                .setDefinition('Industry', 'random type(picklist)')
                .setDefinition('IsMasterDeleted__c', 'static value(true)')
                .setDefinition('Rating', 'static value(Hot)')
                .setDefinition('Site', 'random type(url)')
                .setDefinition('Head_Segment__c', 'static value(Business Solutions)')
                .setDefinition('Segment_Level1__c', 'static value(E)')
                .setDefinition('Segment_Level2__c', 'static value(KA)')
                .setDefinition('Segment_Level3__c', 'static value(KE1)')
                .setDefinition('Segment_Level4__c', 'static value(IIE)')
                .setDefinition('Segment_Level5__c', 'static value(IIEB)')
                .setDefinition('Segment_Type__c', 'static value(K1CB)')
                .setDefinition('RecordTypeId', 'static value(Large_Accounts)')
                .setDefinition('KIS_Number__c', 'random type(number) from(1000) to(9999) scale(-3)')
                .setDefinition('KIS_Number__c', 'static value(-)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(-)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(-)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(.)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(.)')
                .setDefinition('KIS_Number__c', 'random type(number) from(10) to(99) scale(-1)')
                .setDefinition('KIS_Number__c', 'static value(.)')
                .setDefinition('KIS_Number__c', 'random type(number) from(100000) to(999999) scale(-5)')
        );
        return templateAccounts ;
    }

    // returns definitions for: Contacts
    public static Map<String, FObject> getAccountCampaignMembers(Integer acmCount, Map<String, FObject> templateObj) {
        templateObj.put('Account_Campaign_Member__c', new FObject('Account_Campaign_Member__c')
                .setNumberOfRecords(acmCount)
                .setDefinition('Name', 'static value(Telemarketing ACM-)')
                .setDefinition('Name', 'random type(string) minLength(5) maxLength(5) startWith(upper) include(digit)')
                .setDefinition('Account__c', 'random lookup(Account) source(forceea)')
                .setDefinition('CloseDate__c', 'random type(date) from(2022-08-07) to(2023-08-31)')
                .setDefinition('RecordTypeId', 'static value(Telemarketing)')
        );
        return templateObj;
    }

    // returns definitions for: Contacts
    public static Map<String, FObject> getOpportunity(Integer oppCount, Map<String, FObject> templateObj) {
        templateObj.put('Opportunity', new FObject('Opportunity')
                .setNumberOfRecords(oppCount)
                .setDefinition('Name', 'static value(Opp-)')
                .setDefinition('Name', 'random type(string) minLength(5) maxLength(5) startWith(upper) include(digit)')
                .setDefinition('Stagename', 'static value(New)')
                .setDefinition('closedate', 'random type(date) from(2022-08-07) to(2023-08-31)')
                .setDefinition('Duration__c', 'random type(number) from(3) to(20) scale(0)')
                .setDefinition('Amount', 'random type(number) from(10000) to(20000) scale(0)')
                .setDefinition('AccountId', 'random lookup(Account) source(forceea)')
                .setDefinition('WOW_Categorization__c', 'static value(Standard)')
                .setDefinition('Type', 'random type (picklist)')
                .setDefinition('RecordTypeId', 'static value(Default_Record_Type)')
                .setDefinition('Actimizer_Outbound_Number__c', 'random type(number) from(10000) to(20000) scale(0)')
        );
        return templateObj;
    }

    // inserts Accounts - Cases - Contracts - Opportunity
    public static void insertAccountsContactsCasesContractsOpportunityACM() {
        insertAccount(1);
        Map<String, FObject> templateObj = new Map<String, FObject>();
        templateObj = getContacts(1, templateObj);
        templateObj = getOpportunity(1, templateObj);
        templateObj = getCases(1, templateObj);
        templateObj = getContracts(1, templateObj);
        templateObj = getAccountCampaignMembers(1, templateObj);
        insertRecords(templateObj);
    }

    public static void insertSetOfAccounts(Integer accountSetCount) {
        Map<String, FObject> templateObj = new Map<String, FObject>();
        Integer index = 0;
        while (index < accountSetCount) {
            templateObj = getSMBSmallMediumAccounts(1, templateObj);
            insertRecords(templateObj);
            templateObj = getBusinessSolutionsAccounts(1, templateObj);
            insertRecords(templateObj);
            templateObj = getEnterpriseSolutionsAccounts(1, templateObj);
            insertRecords(templateObj);
            index++;
        }
    }

    public static void insertRecords(Map<String, Fobject> fobjects) {
        for (FObject obj : fobjects.values()) {
            obj.insertRecords(true);
        }
    }

    // returns definitions for: Email Message Records
    public static Map<String, FObject> createEmailMessageRecordsForCase(Integer numEmailMessages) {
        Map<String, FObject> templateEmailMessage = new Map<String, FObject>();
        templateEmailMessage.put('EmailMessage', new FObject('EmailMessage')
                .setNumberOfRecords(numEmailMessages)
                .setDefinition('ToAddress', 'random type(email)')
                .setDefinition('ParentId', 'random lookup(Case) source(forceea)')
                .setDefinition('Status', 'static value(0)')
        );
        return templateEmailMessage;
    }

    // returns definitions for: Dummy Accounts
    public static Map<String, FObject> insertDummyAccounts(Integer numEmailMessages) {
        Map<String, FObject> templateDummyAccount = new Map<String, FObject>();
        templateDummyAccount.put('Account', new FObject('Account')
                .setNumberOfRecords(1)
                .setDefinition('Name', Label.Dummy_Account_Name)
        );
        return templateDummyAccount;
    }
}