/*********************************************************************************************************************
* Author    		: Manas Kumaar Behera
* Date      		: 12th of December, 2022
* Modification      : 

**********************************************************************************************************************/

@isTest
public class GenesysCTIExtensionTest {
    /*************************************
	*-Preparation of Test data
	*-Test Data for integration attribute  onsavelog() method for Inbound and outbound call
	**************************************/
    @TestSetup
    static void createTestData() {
        Account acc = TestDataUtil.createAccount(true);
        acc.Segment_Level2__c = 'KA';
        update acc;
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Date todayDate=Date.today();
        Task tk=new Task();
        tk.WhatId=acc.Id;
        tk.Subject='Call';
        tk.CallDurationInSeconds=5;
        tk.Status='Completed';
        tk.CallType='Inbound';
        tk.Type='Call';
        tk.ActivityDate=Date.valueOf(todayDate);
        insert tk;
  
    }

    @isTest
    public static void  onSaveLogTestOutBoundOnAccount(){
        Account acc=[select id from Account limit 1];
        String inputStringJSONDisconnectedOutBoundCall = '{\"callLog\":{\"whatid\":\"accId\",\"subject\":\"Call nowTime\",\"CallDurationInSeconds\":5,\"Status\":\"Completed\",\"CallType\":\"Outbound\",\"CallObject\":\"callObjectSring\",\"Type\":\"Call\",\"ActivityDate\":\"dateToday\"},\"interaction\":{\"id\":\"11762ecc-6b43-473f-92bf-342067adbe6d\",\"connectedTime\":\"2022-12-22T07:16:19.023Z\",\"endTime\":\"2022-12-22T07:16:23.897Z\",\"phone\":\"tel:+4577777777777\",\"name\":\"Mobile Number, Denmark\",\"isConnected\":false,\"isDisconnected\":true,\"isDone\":true,\"state\":\"DISCONNECTED\",\"isCallback\":false,\"isDialer\":false,\"isChat\":false,\"isEmail\":false,\"isMessage\":false,\"isVoicemail\":false,\"remoteName\":\"Mobile Number, Denmark\",\"recordingState\":\"none\",\"displayAddress\":\"+4577777777777\",\"ani\":\"Internal\",\"calledNumber\":\"+4577777777777\",\"interactionDurationSeconds\":5,\"direction\":\"Outbound\",\"isInternal\":false,\"startTime\":\"2022-12-22T07:16:16.505Z\"},\"eventName\":\"interactionDisconnected\"}';
        Date todayDate=Date.today();
        DateTime nowTime = DateTime.now();
        inputStringJSONDisconnectedOutBoundCall=inputStringJSONDisconnectedOutBoundCall.replace('accId', String.valueOf(acc.Id)).replace('dateToday', String.valueOf(todayDate)).replace('nowTime',  String.valueOf(nowTime.format('yyyy/MM/dd hh:mm:ss'))).replace('callObjectSring', String.valueOf(nowTime));
        GenesysCTIExtension gce= new GenesysCTIExtension();
        String callLogId= gce.onSaveLog(inputStringJSONDisconnectedOutBoundCall);
        System.assert(callLogId != null);
    }

    /*
    @isTest
    public static void  onSaveLogTestOutBoundonLead(){
        Account acc=[select id from Account limit 1];
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Lead ld = TestDataUtil.createLead(false);
        ld.Account_name__c=acc.Id;
        ld.Contact__c=con.Id;
        insert ld;
        String inputStringJSONDisconnectedOutBoundCall = '{\"callLog\":{\"whoid\":\"leadId\",\"subject\":\"Call nowTime\",\"CallDurationInSeconds\":5,\"Status\":\"Completed\",\"CallType\":\"Outbound\",\"CallObject\":\"callObjectSring\",\"Type\":\"Call\",\"ActivityDate\":\"dateToday\"},\"interaction\":{\"id\":\"11762ecc-6b43-473f-92bf-342067adbe6d\",\"connectedTime\":\"2022-12-22T07:16:19.023Z\",\"endTime\":\"2022-12-22T07:16:23.897Z\",\"phone\":\"tel:+4577777777777\",\"name\":\"Mobile Number, Denmark\",\"isConnected\":false,\"isDisconnected\":false,\"isDone\":true,\"state\":\"DISCONNECTED\",\"isCallback\":false,\"isDialer\":false,\"isChat\":false,\"isEmail\":false,\"isMessage\":false,\"isVoicemail\":false,\"remoteName\":\"Mobile Number, Denmark\",\"recordingState\":\"none\",\"displayAddress\":\"+4577777777777\",\"ani\":\"Internal\",\"calledNumber\":\"+4577777777777\",\"interactionDurationSeconds\":5,\"direction\":\"Outbound\",\"isInternal\":false,\"startTime\":\"2022-12-22T07:16:16.505Z\"},\"eventName\":\"interactionDisconnected\"}';
        Date todayDate=Date.today();
        DateTime nowTime = DateTime.now();
        inputStringJSONDisconnectedOutBoundCall=inputStringJSONDisconnectedOutBoundCall.replace('leadId', String.valueOf(ld));
        GenesysCTIExtension gce= new GenesysCTIExtension();
        String callLogId= gce.onSaveLog(inputStringJSONDisconnectedOutBoundCall);
    }
    */
    @isTest
    public static void  onSaveLogTestInBoundonAccount(){
        Account acc=[select id from Account limit 1];
        String inputStringJSONDisconnectedInBoundCall = '{\"callLog\":{\"whatid\":\"accId\",\"subject\":\"Call nowTime\",\"CallDurationInSeconds\":5,\"Status\":\"Completed\",\"CallType\":\"Inbound\",\"CallObject\":\"callObjectSring\",\"Type\":\"Call\",\"ActivityDate\":\"dateToday\"},\"interaction\":{\"id\":\"11762ecc-6b43-473f-92bf-342067adbe6d\",\"connectedTime\":\"2022-12-22T07:16:19.023Z\",\"endTime\":\"2022-12-22T07:16:23.897Z\",\"phone\":\"tel:+4577777777777\",\"name\":\"Mobile Number, Denmark\",\"isConnected\":false,\"isDisconnected\":true,\"isDone\":true,\"state\":\"DISCONNECTED\",\"isCallback\":false,\"isDialer\":false,\"isChat\":false,\"isEmail\":false,\"isMessage\":false,\"isVoicemail\":false,\"remoteName\":\"Mobile Number, Denmark\",\"recordingState\":\"none\",\"displayAddress\":\"+4577777777777\",\"ani\":\"Internal\",\"calledNumber\":\"+4577777777777\",\"interactionDurationSeconds\":5,\"direction\":\"Outbound\",\"isInternal\":false,\"startTime\":\"2022-12-22T07:16:16.505Z\"},\"eventName\":\"interactionDisconnected\"}';
        Date todayDate=Date.today();
        DateTime nowTime = DateTime.now();
        inputStringJSONDisconnectedInBoundCall=inputStringJSONDisconnectedInBoundCall.replace('accId', String.valueOf(acc.Id)).replace('dateToday', String.valueOf(todayDate)).replace('nowTime',  String.valueOf(nowTime.format('yyyy/MM/dd hh:mm:ss'))).replace('callObjectSring', String.valueOf(nowTime));
        GenesysCTIExtension gce= new GenesysCTIExtension();
        String callLogId= gce.onSaveLog(inputStringJSONDisconnectedInBoundCall);
        System.assert(callLogId != null);
    }   
    @isTest
    public static void  onSaveLogTestNULLonAccount(){
        Account acc=[select id from Account limit 1];
        Task tk=[select id from Task where whatId =:acc.id];
        String inputStringJSONDisconnected = '{\"callLog\":{"id":"taskId","CallDisposition":"WrapUpCode"},\"interaction\":{\"id\":\"11762ecc-6b43-473f-92bf-342067adbe6d\",\"CallDurationInSeconds\":5,\"connectedTime\":\"2022-12-22T07:16:19.023Z\",\"endTime\":\"2022-12-22T07:16:23.897Z\",\"phone\":\"tel:+4577777777777\",\"name\":\"Mobile Number, Denmark\",\"isConnected\":false,\"isDisconnected\":true,\"isDone\":true,\"state\":\"DISCONNECTED\",\"isCallback\":false,\"isDialer\":false,\"isChat\":false,\"isEmail\":false,\"isMessage\":false,\"isVoicemail\":false,\"remoteName\":\"Mobile Number, Denmark\",\"recordingState\":\"none\",\"displayAddress\":\"+4577777777777\",\"ani\":\"Internal\",\"calledNumber\":\"+4577777777777\",\"interactionDurationSeconds\":5,\"direction\":\"Outbound\",\"isInternal\":false,\"startTime\":\"2022-12-22T07:16:16.505Z\"},\"eventName\":\"interactionDisconnected\"}';

        inputStringJSONDisconnected=inputStringJSONDisconnected.replace('taskId', String.valueOf(tk.Id));
        GenesysCTIExtension gce= new GenesysCTIExtension();
        String callLogId=  gce.onSaveLog(inputStringJSONDisconnected);
        System.assert(callLogId != null);
    }
    @isTest
    public static void  onSaveLogTestOutBoundonCase(){
        Account acc=[select id from Account limit 1];
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Case caseItem = TestDataUtil.createCase(false, acc.Id, null);
        caseItem.ContactId = con.Id;
        caseItem.Administartive_Task__c = true;
        insert caseItem;

        Case caseId=[select id from Case limit 1];
        String inputStringJSONDisconnectedOutBoundCall = '{\"callLog\":{\"whatid\":\"caseId\",\"subject\":\"Call nowTime\",\"CallDurationInSeconds\":5,\"Status\":\"Completed\",\"CallType\":\"Outbound\",\"CallObject\":\"callObjectSring\",\"Type\":\"Call\",\"ActivityDate\":\"dateToday\"},\"interaction\":{\"id\":\"11762ecc-6b43-473f-92bf-342067adbe6d\",\"connectedTime\":\"2022-12-22T07:16:19.023Z\",\"endTime\":\"2022-12-22T07:16:23.897Z\",\"phone\":\"tel:+4577777777777\",\"name\":\"Mobile Number, Denmark\",\"isConnected\":false,\"isDisconnected\":true,\"isDone\":true,\"state\":\"DISCONNECTED\",\"isCallback\":false,\"isDialer\":false,\"isChat\":false,\"isEmail\":false,\"isMessage\":false,\"isVoicemail\":false,\"remoteName\":\"Mobile Number, Denmark\",\"recordingState\":\"none\",\"displayAddress\":\"+4577777777777\",\"ani\":\"Internal\",\"calledNumber\":\"+4577777777777\",\"interactionDurationSeconds\":5,\"direction\":\"Outbound\",\"isInternal\":false,\"startTime\":\"2022-12-22T07:16:16.505Z\"},\"eventName\":\"interactionDisconnected\"}';
        Date todayDate=Date.today();
        DateTime nowTime = DateTime.now();
        inputStringJSONDisconnectedOutBoundCall=inputStringJSONDisconnectedOutBoundCall.replace('caseId', String.valueOf(caseItem.Id)).replace('dateToday', String.valueOf(todayDate)).replace('nowTime',  String.valueOf(nowTime.format('yyyy/MM/dd hh:mm:ss'))).replace('callObjectSring', String.valueOf(nowTime));
        GenesysCTIExtension gce= new GenesysCTIExtension();
        String callLogId= gce.onSaveLog(inputStringJSONDisconnectedOutBoundCall);
        System.assert(callLogId != null);
    }

    @isTest
    public static void  onSaveLogTestOutBoundonACMIsDisconnectedFalse(){
        Account acc=[select id from Account limit 1];
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(false);
        acm.Account__c=acc.Id;
        insert acm;

        String inputStringJSONDisconnectedOutBoundCall = '{\"callLog\":{\"whatid\":\"acmId\",\"subject\":\"Call nowTime\",\"CallDurationInSeconds\":5,\"Status\":\"Completed\",\"CallType\":\"Outbound\",\"CallObject\":\"callObjectSring\",\"Type\":\"Call\",\"ActivityDate\":\"dateToday\"},\"interaction\":{\"id\":\"11762ecc-6b43-473f-92bf-342067adbe6d\",\"connectedTime\":\"2022-12-22T07:16:19.023Z\",\"endTime\":\"2022-12-22T07:16:23.897Z\",\"phone\":\"tel:+4577777777777\",\"name\":\"Mobile Number, Denmark\",\"isConnected\":false,\"isDisconnected\":false,\"isDone\":true,\"state\":\"DISCONNECTED\",\"isCallback\":false,\"isDialer\":false,\"isChat\":false,\"isEmail\":false,\"isMessage\":false,\"isVoicemail\":false,\"remoteName\":\"Mobile Number, Denmark\",\"recordingState\":\"none\",\"displayAddress\":\"+4577777777777\",\"ani\":\"Internal\",\"calledNumber\":\"+4577777777777\",\"interactionDurationSeconds\":5,\"direction\":\"Outbound\",\"isInternal\":false,\"startTime\":\"2022-12-22T07:16:16.505Z\"},\"eventName\":\"interactionDisconnected\"}';
        Date todayDate=Date.today();
        DateTime nowTime = DateTime.now();
        inputStringJSONDisconnectedOutBoundCall=inputStringJSONDisconnectedOutBoundCall.replace('acmId', String.valueOf(acm.Id)).replace('dateToday', String.valueOf(todayDate)).replace('nowTime',  String.valueOf(nowTime.format('yyyy/MM/dd hh:mm:ss'))).replace('callObjectSring', String.valueOf(nowTime));
        GenesysCTIExtension gce= new GenesysCTIExtension();
        String callLogId= gce.onSaveLog(inputStringJSONDisconnectedOutBoundCall);
        System.assert(callLogId != null);
    }

    @isTest
    public static void onSaveLogTestOutBoundOnACMIsDescriptionChangedWhenDisconnected(){
        Account acc=[select id from Account limit 1];
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(false);
        acm.Account__c=acc.Id;
        insert acm;

        Test.startTest();
        String inputStringJSONDisconnectedOutBoundCall = '{\"callLog\":{ \"description\":\"after call log\", \"whatid\":\"acmId\",\"subject\":\"Call nowTime\",\"CallDurationInSeconds\":5,\"Status\":\"Completed\",\"CallType\":\"Outbound\",\"CallObject\":\"callObjectSring\",\"Type\":\"Call\",\"ActivityDate\":\"dateToday\"},\"interaction\":{\"id\":\"11762ecc-6b43-473f-92bf-342067adbe6d\",\"connectedTime\":\"2022-12-22T07:16:19.023Z\",\"endTime\":\"2022-12-22T07:16:23.897Z\",\"phone\":\"tel:+4577777777777\",\"name\":\"Mobile Number, Denmark\",\"isConnected\":false,\"isDisconnected\":false,\"isDone\":true,\"state\":\"DISCONNECTED\",\"isCallback\":false,\"isDialer\":false,\"isChat\":false,\"isEmail\":false,\"isMessage\":false,\"isVoicemail\":false,\"remoteName\":\"Mobile Number, Denmark\",\"recordingState\":\"none\",\"displayAddress\":\"+4577777777777\",\"ani\":\"Internal\",\"calledNumber\":\"+4577777777777\",\"interactionDurationSeconds\":5,\"direction\":\"Outbound\",\"isInternal\":false,\"startTime\":\"2022-12-22T07:16:16.505Z\"},\"eventName\":\"interactionDisconnected\"}';
        Date todayDate=Date.today();
        DateTime nowTime = DateTime.now();
        inputStringJSONDisconnectedOutBoundCall=inputStringJSONDisconnectedOutBoundCall.replace('acmId', String.valueOf(acm.Id)).replace('dateToday', String.valueOf(todayDate)).replace('nowTime',  String.valueOf(nowTime.format('yyyy/MM/dd hh:mm:ss'))).replace('callObjectSring', String.valueOf(nowTime));
        GenesysCTIExtension gce= new GenesysCTIExtension();
        String callLogId= gce.onSaveLog(inputStringJSONDisconnectedOutBoundCall);
        Test.stopTest();
        System.assert(callLogId != null);
        Task t = [SELECT Id, Description FROM Task WHERE Id =: callLogId];
        System.assertEquals('after call log', t.Description);
    }

    @isTest
    public static void onSaveLogTestOutBoundOnACMIsDescriptionChangedDuringCall(){
        Account acc=[select id from Account limit 1];
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(false);
        acm.Account__c=acc.Id;
        insert acm;

        Test.startTest();
        String inputStringJSONDisconnectedOutBoundCall = '{\"callLog\":{ \"description\":\"during call log\", \"whatid\":\"acmId\",\"subject\":\"Call nowTime\",\"CallDurationInSeconds\":5,\"Status\":\"Completed\",\"CallType\":\"Outbound\",\"CallObject\":\"callObjectSring\",\"Type\":\"Call\",\"ActivityDate\":\"dateToday\"},\"interaction\":{\"id\":\"11762ecc-6b43-473f-92bf-342067adbe6d\",\"connectedTime\":\"2022-12-22T07:16:19.023Z\",\"endTime\":\"2022-12-22T07:16:23.897Z\",\"phone\":\"tel:+4577777777777\",\"name\":\"Mobile Number, Denmark\",\"isConnected\":false,\"isDisconnected\":false,\"isDone\":true,\"state\":\"DISCONNECTED\",\"isCallback\":false,\"isDialer\":false,\"isChat\":false,\"isEmail\":false,\"isMessage\":false,\"isVoicemail\":false,\"remoteName\":\"Mobile Number, Denmark\",\"recordingState\":\"none\",\"displayAddress\":\"+4577777777777\",\"ani\":\"Internal\",\"calledNumber\":\"+4577777777777\",\"interactionDurationSeconds\":5,\"direction\":\"Outbound\",\"isInternal\":false,\"startTime\":\"2022-12-22T07:16:16.505Z\"},\"eventName\":\"openCallLog\"}';
        Date todayDate=Date.today();
        DateTime nowTime = DateTime.now();
        inputStringJSONDisconnectedOutBoundCall=inputStringJSONDisconnectedOutBoundCall.replace('acmId', String.valueOf(acm.Id)).replace('dateToday', String.valueOf(todayDate)).replace('nowTime',  String.valueOf(nowTime.format('yyyy/MM/dd hh:mm:ss'))).replace('callObjectSring', String.valueOf(nowTime));
        GenesysCTIExtension gce= new GenesysCTIExtension();
        String callLogId= gce.onSaveLog(inputStringJSONDisconnectedOutBoundCall);
        Test.stopTest();

        inputStringJSONDisconnectedOutBoundCall = '{\"callLog\":{ \"id\":\"' + callLogId + '\", \"description\":\"after call log\", \"whatid\":\"acmId\",\"subject\":\"Call nowTime\",\"Status\":\"Completed\",\"CallType\":\"Outbound\",\"CallObject\":\"callObjectSring\",\"Type\":\"Call\",\"ActivityDate\":\"dateToday\"},\"interaction\":{\"id\":\"11762ecc-6b43-473f-92bf-342067adbe6d\",\"connectedTime\":\"2022-12-22T07:16:19.023Z\",\"endTime\":\"2022-12-22T07:16:23.897Z\",\"phone\":\"tel:+4577777777777\",\"name\":\"Mobile Number, Denmark\",\"isConnected\":false,\"isDisconnected\":false,\"isDone\":true,\"state\":\"DISCONNECTED\",\"isCallback\":false,\"isDialer\":false,\"isChat\":false,\"isEmail\":false,\"isMessage\":false,\"isVoicemail\":false,\"remoteName\":\"Mobile Number, Denmark\",\"recordingState\":\"none\",\"displayAddress\":\"+4577777777777\",\"ani\":\"Internal\",\"calledNumber\":\"+4577777777777\",\"interactionDurationSeconds\":5,\"direction\":\"Outbound\",\"isInternal\":false,\"startTime\":\"2022-12-22T07:16:16.505Z\"},\"eventName\":\"interactionDisconnected\"}';
        inputStringJSONDisconnectedOutBoundCall=inputStringJSONDisconnectedOutBoundCall.replace('acmId', String.valueOf(acm.Id)).replace('dateToday', String.valueOf(todayDate)).replace('nowTime',  String.valueOf(nowTime.format('yyyy/MM/dd hh:mm:ss'))).replace('callObjectSring', String.valueOf(nowTime));
        callLogId= gce.onSaveLog(inputStringJSONDisconnectedOutBoundCall);
        System.assert(callLogId != null);
        Task t = [SELECT Id, Description, CallDurationInSeconds FROM Task WHERE Id =: callLogId];
        System.assertEquals('after call log', t.Description);
        System.assert(t.CallDurationInSeconds == 5);
    }

    /*
    @isTest
    public static void  onSaveLogTestOutBoundonLeadIsDisconnectedFalse(){
       
        Account acc=[select id from Account limit 1];
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Lead leadId = TestDataUtil.createLead(false);
        leadId.Account_name__c=acc.Id;
        leadId.Contact__c=con.Id;
        insert leadId;
        String inputStringJSONDisconnectedOutBoundCall = '{\"callLog\":{\"whoid\":\"leadId\",\"subject\":\"Call nowTime\",\"CallDurationInSeconds\":5,\"Status\":\"Completed\",\"CallType\":\"Outbound\",\"CallObject\":\"callObjectSring\",\"Type\":\"Call\",\"ActivityDate\":\"dateToday\"},\"interaction\":{\"id\":\"11762ecc-6b43-473f-92bf-342067adbe6d\",\"connectedTime\":\"2022-12-22T07:16:19.023Z\",\"endTime\":\"2022-12-22T07:16:23.897Z\",\"phone\":\"tel:+4577777777777\",\"name\":\"Mobile Number, Denmark\",\"isConnected\":false,\"isDisconnected\":false,\"isDone\":true,\"state\":\"DISCONNECTED\",\"isCallback\":false,\"isDialer\":false,\"isChat\":false,\"isEmail\":false,\"isMessage\":false,\"isVoicemail\":false,\"remoteName\":\"Mobile Number, Denmark\",\"recordingState\":\"none\",\"displayAddress\":\"+4577777777777\",\"ani\":\"Internal\",\"calledNumber\":\"+4577777777777\",\"interactionDurationSeconds\":5,\"direction\":\"Outbound\",\"isInternal\":false,\"startTime\":\"2022-12-22T07:16:16.505Z\"},\"eventName\":\"interactionDisconnected\"}';
        Date todayDate=Date.today();
        DateTime nowTime = DateTime.now();
        inputStringJSONDisconnectedOutBoundCall=inputStringJSONDisconnectedOutBoundCall.replace('leadId', String.valueOf(leadId)).replace('dateToday', String.valueOf(todayDate)).replace('nowTime',  String.valueOf(nowTime.format('yyyy/MM/dd hh:mm:ss'))).replace('callObjectSring', String.valueOf(nowTime));
        GenesysCTIExtension gce= new GenesysCTIExtension();
        String callLogId= gce.onSaveLog(inputStringJSONDisconnectedOutBoundCall);
        System.assert(callLogId != null);
    } */
    
    
    @isTest
    public static void  onSaveLogTestOutBoundonACM(){
        Account acc=[select id from Account limit 1];
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Account_Campaign_Member__c acm = TestDataUtil.createAccountCampaignMember(false);
        acm.Account__c=acc.Id;
        insert acm;

        String inputStringJSONDisconnectedOutBoundCall = '{\"callLog\":{\"whatid\":\"acmId\",\"subject\":\"Call nowTime\",\"CallDurationInSeconds\":5,\"Status\":\"Completed\",\"CallType\":\"Outbound\",\"CallObject\":\"callObjectSring\",\"Type\":\"Call\",\"ActivityDate\":\"dateToday\"},\"interaction\":{\"id\":\"11762ecc-6b43-473f-92bf-342067adbe6d\",\"connectedTime\":\"2022-12-22T07:16:19.023Z\",\"endTime\":\"2022-12-22T07:16:23.897Z\",\"phone\":\"tel:+4577777777777\",\"name\":\"Mobile Number, Denmark\",\"isConnected\":false,\"isDisconnected\":true,\"isDone\":true,\"state\":\"DISCONNECTED\",\"isCallback\":false,\"isDialer\":false,\"isChat\":false,\"isEmail\":false,\"isMessage\":false,\"isVoicemail\":false,\"remoteName\":\"Mobile Number, Denmark\",\"recordingState\":\"none\",\"displayAddress\":\"+4577777777777\",\"ani\":\"Internal\",\"calledNumber\":\"+4577777777777\",\"interactionDurationSeconds\":5,\"direction\":\"Outbound\",\"isInternal\":false,\"startTime\":\"2022-12-22T07:16:16.505Z\"},\"eventName\":\"interactionDisconnected\"}';
        Date todayDate=Date.today();
        DateTime nowTime = DateTime.now();
        inputStringJSONDisconnectedOutBoundCall=inputStringJSONDisconnectedOutBoundCall.replace('acmId', String.valueOf(acm.Id)).replace('dateToday', String.valueOf(todayDate)).replace('nowTime',  String.valueOf(nowTime.format('yyyy/MM/dd hh:mm:ss'))).replace('callObjectSring', String.valueOf(nowTime));
        GenesysCTIExtension gce= new GenesysCTIExtension();
        String callLogId= gce.onSaveLog(inputStringJSONDisconnectedOutBoundCall);
        System.assert(callLogId != null);
    }
    @isTest
    public static void  onSaveLogTestOutBoundonLeadwithContact(){
        Account acc=[select id from Account limit 1];
        Contact con = TestDataUtil.createContact(true, acc.Id);
        Lead ld = TestDataUtil.createLead(false);
        ld.Account_name__c=acc.Id;
        ld.Contact__c=con.Id;
        insert ld;

        String inputStringJSONDisconnectedOutBoundCall = '{\"callLog\":{\"whoId\":\"leadId\",\"subject\":\"Call nowTime\",\"CallDurationInSeconds\":5,\"Status\":\"Completed\",\"CallType\":\"Outbound\",\"CallObject\":\"callObjectSring\",\"Type\":\"Call\",\"ActivityDate\":\"dateToday\"},\"interaction\":{\"id\":\"11762ecc-6b43-473f-92bf-342067adbe6d\",\"connectedTime\":\"2022-12-22T07:16:19.023Z\",\"endTime\":\"2022-12-22T07:16:23.897Z\",\"phone\":\"tel:+4577777777777\",\"name\":\"Mobile Number, Denmark\",\"isConnected\":false,\"isDisconnected\":true,\"isDone\":true,\"state\":\"DISCONNECTED\",\"isCallback\":false,\"isDialer\":false,\"isChat\":false,\"isEmail\":false,\"isMessage\":false,\"isVoicemail\":false,\"remoteName\":\"Mobile Number, Denmark\",\"recordingState\":\"none\",\"displayAddress\":\"+4577777777777\",\"ani\":\"Internal\",\"calledNumber\":\"+4577777777777\",\"interactionDurationSeconds\":5,\"direction\":\"Outbound\",\"isInternal\":false,\"startTime\":\"2022-12-22T07:16:16.505Z\"},\"eventName\":\"interactionDisconnected\"}';
        Date todayDate=Date.today();
        DateTime nowTime = DateTime.now();
        inputStringJSONDisconnectedOutBoundCall=inputStringJSONDisconnectedOutBoundCall.replace('leadId', String.valueOf(ld.Id)).replace('dateToday', String.valueOf(todayDate)).replace('nowTime',  String.valueOf(nowTime.format('yyyy/MM/dd hh:mm:ss'))).replace('callObjectSring', String.valueOf(nowTime));
        GenesysCTIExtension gce= new GenesysCTIExtension();
        String callLogId= gce.onSaveLog(inputStringJSONDisconnectedOutBoundCall);
        System.assert(callLogId != null);
    }
}