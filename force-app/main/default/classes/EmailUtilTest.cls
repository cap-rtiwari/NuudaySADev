/*
*   Author  :TDC-Carsten Stage, Srinath Vallab(Accenture)
*   Date    :4/Jan/2019
*   Purpose: Test of EmailUtil
*
*   Change log:
*   Name:               Change:                                                                         Date:
*   Lars Østergaard     No longer setting Case field "Send email to customer contact" true,             9/Oct/2019
*                       as that fires Assignment Rules and creates a second EmailMessageRelation
*                       Cleaned up some unused User/runas()
*/
@IsTest
private class EmailUtilTest {
    @testSetup static void setup() {
        //get entitlement process in the org as entitlement process cannot be created in test class.
        Slaprocess sla = [
                SELECT Id, NAME, versionnumber
                FROM Slaprocess
                WHERE IsActive = true
                AND Name = 'Complaint baseline SLA process'
                order by versionnumber desc
                limit 1
        ];
        //Create Account
        Account account = new account();
        account.Name = Label.Dummy_Account_Name;
        account.Bad_Debts_Overwritten__c = false;
        account.Segment_Level2__c = 'KA';
        insert account;

        //Create Contact
        Contact contact = new Contact();
        contact.FirstName = 'Trigger1';
        contact.LastName = 'EmailUtilTest';
        contact.AccountId = account.id;
        contact.Email = 'email@gmail.com';
        contact.Phone = '9743800309';
        insert contact;

        //Create new entitlement with above account and entitlement process
        Entitlement defaultEntitlement = new Entitlement();
        defaultEntitlement.SlaProcessId = sla.id;
        defaultEntitlement.AccountId = account.id;
        defaultEntitlement.Name = label.Care_Default_Entitlement_name;
        defaultEntitlement.Type__c = 'Complaint';
        defaultEntitlement.StartDate = Date.newInstance(2016, 12, 9);
        insert defaultEntitlement;
    }

    @IsTest
    static void testKnownTemplate_forContact() {
        //fetch account and contact test data
        Account account = [SELECT Id FROM Account WHERE Name = :Label.Dummy_Account_Name LIMIT 1];
        Contact contact = [SELECT Id, Name, Email FROM Contact WHERE FirstName = 'Trigger1' LIMIT 1];

        //set relevant contact params 
        EmailUtil.EmailParameter contactParameter = new EmailUtil.EmailParameter();
        contactParameter.recordId = contact.id; //Get contact Id and parse
        contactParameter.emailTemplateDeveloperName = 'Permission_Acceptance_Email';
        contactParameter.fromEmailAddress = 'tdcerhverv@tdc.dk';
        //execute email logging
        Test.startTest();
        EmailUtil.EmailParameter[] contactParameterArray = new EmailUtil.EmailParameter[]{
                contactParameter
        };
        EmailUtil.logEmailEntry(contactParameterArray);
        Test.stopTest();

        //test the inserted emailMessageRelation
        List<EmailMessageRelation> emailMessageRelations = [SELECT Id, RelationId, RelationAddress, EmailMessageId FROM EmailMessageRelation WHERE RelationId = :contact.id and RelationObjectType = 'Contact' and RelationType = 'ToAddress'];
        Assert.isNotNull(emailMessageRelations);

        Assert.areEqual(1, emailMessageRelations.size());
        Assert.areEqual(contact.id, emailMessageRelations[0].RelationId);
        Assert.areEqual(contact.email, emailMessageRelations[0].RelationAddress);

        //test the related emailMessage
        List<EmailMessage> emailMessages = [SELECT Id, ActivityId, ToAddress, FromAddress FROM EmailMessage WHERE Id = :emailMessageRelations[0].EmailMessageId];
        Assert.isNotNull(emailMessages);
        Assert.areEqual(1, emailMessages.size());
        Assert.areEqual(contact.email, emailMessages[0].ToAddress);
        Assert.areEqual(Label.Erhverv_Default_Email_Sender_Address, emailMessages[0].FromAddress);

        //test the related activity
        List<Task> tasks = [SELECT Id, AccountId, WhoId FROM Task WHERE Id = :emailMessages[0].ActivityId];
        Assert.isNotNull(tasks);
        Assert.areEqual(1, tasks.size());
        Assert.areEqual(account.id, tasks[0].AccountId);
        Assert.areEqual(contact.id, tasks[0].WhoId);

    }

    @IsTest
    static void testKnownTemplate_forCase() {
        //fetch account and contact test data
        Account account = [SELECT Id FROM Account WHERE Name = :Label.Dummy_Account_Name LIMIT 1];
        Contact contact = [SELECT Id, Name, Email FROM Contact WHERE FirstName = 'Trigger1' LIMIT 1];
        //set relevant contact params
        EmailUtil.EmailParameter contactParameter = new EmailUtil.EmailParameter();
        contactParameter.recordId = contact.id; //Get contact Id and parse
        contactParameter.emailTemplateDeveloperName = 'Permission_Acceptance_Email';
        contactParameter.fromEmailAddress = 'tdcerhverv@tdc.dk';
        EmailUtil.EmailParameter[] contactParameterArray = new EmailUtil.EmailParameter[]{
                contactParameter
        };
        EmailUtil.logEmailEntry(contactParameterArray);
        //execute email logging

        Test.startTest();
        Case c = new Case();
        c.recordtypeid = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        c.AccountId = account.Id;
        c.contactId = contact.Id;
        c.subject = 'Test SFT 1027';
        c.origin = 'Manual';
        c.type__c = 'Complaint';

        c.ownerid = Userinfo.getuserid();
        insert c;
        Test.stopTest();

        //test the inserted emailMessageRelation
        List<EmailMessageRelation> emailMessageRelations = [SELECT Id, RelationId, RelationAddress, EmailMessageId FROM EmailMessageRelation WHERE RelationId = :contact.id and RelationObjectType = 'Contact' and RelationType = 'ToAddress'];
        Assert.isNotNull(emailMessageRelations);

        //Assert.areEqual(1, emailMessageRelations.size()); // TDO DO SALESESFORCE ISSUE. SHOULD BE UNCOMMENTED ONCE WE KNOW THE FIX
        Assert.areEqual(contact.id, emailMessageRelations[0].RelationId);
        Assert.areEqual(contact.email, emailMessageRelations[0].RelationAddress);

        //test the related emailMessage
        List<EmailMessage> emailMessages = [SELECT Id, ActivityId, ToAddress, FromAddress FROM EmailMessage WHERE Id = :emailMessageRelations[0].EmailMessageId];
        Assert.isNotNull(emailMessages);
        Assert.areEqual(1, emailMessages.size());
        Assert.areEqual(contact.email, emailMessages[0].ToAddress);
        Assert.areEqual('tdcerhverv@tdc.dk', emailMessages[0].FromAddress);
    }
    @IsTest static void testNullMethodCall() {
        Test.startTest();
        EmailUtil.logEmailEntry(null);
        Test.stopTest();
    }

    @IsTest static void testNullParams() {
        //set null contact params 
        EmailUtil.EmailParameter contactParameter = new EmailUtil.EmailParameter();
        contactParameter.recordId = null;
        contactParameter.emailTemplateDeveloperName = null;
        contactParameter.fromEmailAddress = 'tdcerhverv@tdc.dk';
        Test.startTest();
        EmailUtil.logEmailEntry(new EmailUtil.EmailParameter[]{
                contactParameter
        });
        Test.stopTest();
    }

    @IsTest static void testNonExistingEmailTemplateParam() {
        Contact contact = [SELECT Id, Name, Email FROM Contact WHERE FirstName = 'Trigger1' LIMIT 1];

        EmailUtil.EmailParameter contactParameter = new EmailUtil.EmailParameter();
        contactParameter.recordId = contact.id;
        contactParameter.emailTemplateDeveloperName = 'ThisEmailTemplateDoesNotExist';

        Test.startTest();
        EmailUtil.logEmailEntry(new EmailUtil.EmailParameter[]{
                contactParameter
        });
        Test.stopTest();
    }

    @IsTest static void testGetTokensEmptyTemplate() {
        EmailTemplate etemp = new EmailTemplate();
        etemp.HtmlValue = null;
        etemp.Body = 'TestingBody';
        etemp.Subject = 'TestingSubject';

        Test.startTest();
        Set<String> result = EmailUtil.getTokens(etemp, 'Contact');
        Test.stopTest();
        Assert.isTrue(result.isEmpty());
    }

    @IsTest static void testGetAvailableFieldsOfObjectAvFieldSetNotEmpty() {
        EmailUtil.availableFieldSet = new set<String>();
        EmailUtil.availableFieldSet.add('testField__c');
        Test.startTest();
        Set<String> result = EmailUtil.getAvailableFieldsOfObject('Account');
        Test.stopTest();
        Assert.areEqual(1, result.size());
        Assert.areEqual(EmailUtil.availableFieldSet, result);
    }

    @IsTest
    static void testKnownTemplate_forCaseInsertEmailMessages() {
        //fetch account and contact test data
        Account account = [SELECT Id FROM Account WHERE Name = :Label.Dummy_Account_Name LIMIT 1];
        Contact contact = [SELECT Id, Name, Email FROM Contact WHERE FirstName = 'Trigger1' LIMIT 1];
        //set relevant contact params
        EmailUtil.EmailParameter contactParameter = new EmailUtil.EmailParameter();
        contactParameter.recordId = contact.id; //Get contact Id and parse
        contactParameter.emailTemplateDeveloperName = 'Permission_Acceptance_Email';
        contactParameter.fromEmailAddress = 'tdcerhverv@tdc.dk';
        EmailUtil.EmailParameter[] contactParameterArray = new EmailUtil.EmailParameter[]{
                contactParameter
        };
        EmailUtil.logEmailEntry(contactParameterArray);
        //execute email logging

        Case c = new Case();
        c.recordtypeid = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        c.AccountId = account.Id;
        c.contactId = contact.Id;
        c.subject = 'Test SFT 1027';
        c.origin = 'Manual';
        c.type__c = 'Complaint';

        c.ownerid = Userinfo.getuserid();
        insert c;
        EmailTemplate eTemplate = [SELECT Id, HtmlValue, Subject, body FROM EmailTemplate WHERE DeveloperName = 'Permission_Acceptance_Email' LIMIT 1];
        Set<String> tokens = EmailUtil.getTokens(eTemplate, 'Case');
        List<Case> cases = new List<Case>();
        cases.add(c);
        Test.startTest();
        EmailUtil.insertEmailMessages(eTemplate, 'test@fromtest.dk', 'test@totest.dk', tokens, 'Case', cases);
        Test.stopTest();
        List<EmailMessageRelation> emailMessageRelations = [SELECT Id, RelationId, RelationAddress, EmailMessageId FROM EmailMessageRelation WHERE RelationId = :contact.id and RelationObjectType = 'Contact' and RelationType = 'ToAddress'];
        Assert.isNotNull(emailMessageRelations);

        Assert.areEqual(contact.id, emailMessageRelations[0].RelationId);
        Assert.areEqual(contact.email, emailMessageRelations[0].RelationAddress);

        //test the related emailMessage
        List<EmailMessage> emailMessages = [SELECT Id, ActivityId, ToAddress, FromAddress FROM EmailMessage WHERE Id = :emailMessageRelations[0].EmailMessageId];
        System.assert(emailMessages != null);
        Assert.areEqual(1, emailMessages.size());
        Assert.areEqual(contact.email, emailMessages[0].ToAddress);
        Assert.areEqual('tdcerhverv@tdc.dk', emailMessages[0].FromAddress);
    }

}