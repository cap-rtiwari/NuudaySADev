/***********************************************************************************************************************
*   Author  :Uday Kumar Karekallu.
    Date     :29/Oct/2019..
*   Purpose :Implements the interface utiltiy methods can be used for multiple purposes
*   Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Vishal Nayak              21/July/2020        SFT-3139: Code Optimization & Implementation of Trigger framework for Case
* Vishal Nayak              21/July/2020        SFT-3139: Code Optimization & Implementation of Trigger framework for Case
* Vishal Nayak              04/Feb/2021         SFT-4627: Added method generateSaltedEncryptedId for setting secure external id for service cases
* Lars Østergaard           05/July/2021        SFT-5210: Added methods formatDate and listToString
* Lars Østergaard           08/Oct/2021         SFT-5542: Added method getGlobalConfigSetting
* Manas Behera  d           08/Jun/2022         SFT-6114: Added method  getAccountIdByKisNumber,findPriceBookEntryForProductNumber,uploadBase64FileToObject,getUserIdByMidElseDataMIgrationUser 

**********************************************************************************************************************/
public class UtilityController {
	public static String VF_PAGE_TEST_ID = 'ThisIsSampleSessionWhichIsSentInTestClass';
	// Method used for getting the session ID of the the user to lauch X-author app as Uesr.getSessionId is not directly supporting while using Aura component
	public static String getSessionIdFromVFPage() {
		String SESSION_ID_START = 'SESSION_ID_START';
		String SESSION_ID_END = 'SESSION_ID_END';
		String pageContent;
		if (!Test.isRunningTest()) {
			pageContent = Page.SessionIdPage.getContent().toString();
		} else {
			pageContent = '<html>SESSION_ID_START' + VF_PAGE_TEST_ID + 'SESSION_ID_END</html>';
		}
		Integer startIndex = pageContent.indexOf(SESSION_ID_START) + SESSION_ID_START.length();
		Integer endIndex = pageContent.indexOf(SESSION_ID_END);
		return pageContent.substring(startIndex, endIndex);
	}
	/*
	 *   Method      :insertSObjectRecords
	 *   Purpose     :Method to insert the list of records parallely logging exception records if there is an Exception.
	 */
	public static Database.SaveResult[] insertSObjectRecords(List < sObject > records, String ProcessName, Boolean allOrNone) {
		Database.SaveResult[] srList = Database.insert(records, allOrNone);
		if (srList.size() > 0) {
			UtilityController.handleExceptionOnRecords(srList, records, ProcessName);
		}
		return srList;
	}
	/*
	 *   Method      :updateSObjectRecords
	 *   Purpose     :Method to update the list of records parallely logging exception records if there is an Exception.
	 */
	public static Database.SaveResult[] updateSObjectRecords(List < sObject > records, String ProcessName, Boolean allOrNone) {
		Database.SaveResult[] srList = Database.update(records, allOrNone);
		if (srList.size() > 0) {
			UtilityController.handleExceptionOnRecords(srList, records, ProcessName);
		}
		return srList;
	}
	/*
	 *   Method      :deleteSObjectRecords
	 *   Purpose     :Method to delete the list of records parallely logging exception records if there is an Exception.
	 */
	public static void deleteSObjectRecords(List < sObject > records, String ProcessName, Boolean allOrNone) {
		Database.DeleteResult[] drList = Database.delete(records, allOrNone);
		if (drList.size() > 0) {
			UtilityController.handleExceptionOnRecordDelete(drList, records, ProcessName);
		}
	}
	/*
	 *   Method      :upsertSObjectRecords
	 *   Purpose     :Method to upsert the list of records parallely logging exception records if there is an Exception.
	 */
	public static void upsertSObjectRecords(List < sObject > records, String ProcessName, Boolean allOrNone) {
		Database.UpsertResult[] urList = Database.upsert(records, allOrNone);
		if (urList.size() > 0) {
			UtilityController.handleExceptionOnRecordUpsert(urList, records, ProcessName);
		}
	}
	/*
	 *   Method      :unlockSObjectRecords
	 *   Purpose     :Method to unlock the list of records parallely logging exception records if there is an Exception.
	 */
	public static void unlockSObjectRecords(List < sObject > records, String ProcessName, Boolean allOrNone) {
		Approval.UnlockResult[] lrList = Approval.unlock(records, allOrNone);
		if (lrList.size() > 0) {
			UtilityController.handleExceptionOnRecordUnlock(lrList, records, ProcessName);
		}
	}
	// Method to store the error log in the Process transaction object.
	public static ProcessTransaction__c createProcessTransactionRecord(String Process, String ErrorMessage, String StatusCode, Id RecordId) {
		ProcessTransaction__c pt = new ProcessTransaction__c();
		pt.Process__c = Process;
		pt.Error_Message__c = ErrorMessage;
		pt.Status_Code__c = StatusCode;
		pt.Record_Id__c = String.valueOf(RecordId);
		return pt;
	}
	/*
	 *   Method      :handleExceptionOnRecords
	 *   Purpose     :To process the list of records after insert or update. This method will insert process transaction records if there is any exception.
	 */
	public static void handleExceptionOnRecords(Database.SaveResult[] srList, list < sObject > sObjectsUpdated, String processName) {
		// Processing errors in deletion
		list < ProcessTransaction__c > errorlogsToInsert = new list < ProcessTransaction__c > ();
		for (Integer i = 0; i < srList.size(); i++) {
			Database.SaveResult dr = srList[i];
			if (!dr.isSuccess()) {
				// Operation failed, so get all errors                
				for (Database.Error err: dr.getErrors()) {
					// Add the error transaction as a ProcessTransaction record
					ProcessTransaction__c pt = createProcessTransactionRecord(processName, err.getMessage(), String.valueOf(err.getStatusCode()), sObjectsUpdated[i].Id);
					errorlogsToInsert.add(pt);
				}
			}
		}
		//Inserting error records in the process transaction object.
		if (!errorlogsToInsert.isEmpty()) {
			insert errorlogsToInsert;
		}
	}
	public static void handleExceptionOnInsertRecords(Database.SaveResult[] srList, String processName) {
		// Processing errors in deletion
		list < ProcessTransaction__c > errorlogsToInsert = new list < ProcessTransaction__c > ();
		for (Integer i = 0; i < srList.size(); i++) {
			Database.SaveResult dr = srList[i];
			if (!dr.isSuccess()) {
				// Operation failed, so get all errors                
				for (Database.Error err: dr.getErrors()) {
					// Add the error transaction as a ProcessTransaction record
					ProcessTransaction__c pt = createProcessTransactionRecord(processName, err.getMessage(), String.valueOf(err.getStatusCode()), null);
					errorlogsToInsert.add(pt);
				}
			}
		}
		//Inserting error records in the process transaction object.
		if (!errorlogsToInsert.isEmpty()) {
			insert errorlogsToInsert;
		}
	}
	/*
	 *   Method      :handleExceptionOnRecordUnlock
	 *   Purpose     :To process the list of records after unlock. This method will insert process transaction records if there is any exception.
	 */
	public static void handleExceptionOnRecordUnlock(Approval.unlockResult[] lrList, list < sObject > sObjectsUpdated, String processName) {
		// Processing errors in deletion
		list < ProcessTransaction__c > errorlogsToInsert = new list < ProcessTransaction__c > ();
		for (Integer i = 0; i < lrList.size(); i++) {
			Approval.unlockResult lr = lrList[i];
			if (!lr.isSuccess()) {
				// Operation failed, so get all errors                
				for (Database.Error err: lr.getErrors()) {
					// Add the error transaction as a ProcessTransaction record
					ProcessTransaction__c pt = createProcessTransactionRecord(processName, err.getMessage(), String.valueOf(err.getStatusCode()), sObjectsUpdated[i].Id);
					errorlogsToInsert.add(pt);
				}
			}
		}
		//Inserting error records in the process transaction object.
		if (!errorlogsToInsert.isEmpty()) {
			insert errorlogsToInsert;
		}
	}
	/*
	 *   Method      :handleExceptionOnRecordDelete
	 *   Purpose     :To process the list of records after delete. This method will insert process transaction records if there is any exception.
	 */
	public static void handleExceptionOnRecordDelete(Database.DeleteResult[] drList, list < sObject > sObjectsDeleted, String processName) {
		// Processing errors in deletion
		list < ProcessTransaction__c > errorlogsToInsert = new list < ProcessTransaction__c > ();
		for (Integer i = 0; i < drList.size(); i++) {
			Database.DeleteResult dr = drList[i];
			if (!dr.isSuccess()) {
				// Operation failed, so get all errors                
				for (Database.Error err: dr.getErrors()) {
					// Add the error transaction as a ProcessTransaction record
					ProcessTransaction__c pt = createProcessTransactionRecord(processName, err.getMessage(), String.valueOf(err.getStatusCode()), sObjectsDeleted[i].Id);
					errorlogsToInsert.add(pt);
				}
			}
		}
		//Inserting error records in the process transaction object.
		if (!errorlogsToInsert.isEmpty()) {
			insert errorlogsToInsert;
		}
	}
	/*
	 *   Method      :handleExceptionOnRecordUpsert
	 *   Purpose     :To process the list of records after upsert. This method will insert process transaction records if there is any exception.
	 */
	public static void handleExceptionOnRecordUpsert(Database.UpsertResult[] urList, list < sObject > sObjectsUpserted, String processName) {
		// Processing errors in deletion
		list < ProcessTransaction__c > errorlogsToInsert = new list < ProcessTransaction__c > ();
		for (Integer i = 0; i < urList.size(); i++) {
			Database.UpsertResult dr = urList[i];
			if (!dr.isSuccess()) {
				// Operation failed, so get all errors                
				for (Database.Error err: dr.getErrors()) {
					// Add the error transaction as a ProcessTransaction record
					ProcessTransaction__c pt = createProcessTransactionRecord(processName, err.getMessage(), String.valueOf(err.getStatusCode()), sObjectsUpserted[i].Id);
					errorlogsToInsert.add(pt);
				}
			}
		}
		//Inserting error records in the process transaction object.
		if (!errorlogsToInsert.isEmpty()) {
			insert errorlogsToInsert;
		}
	}
	/*
	 *   Method      :createFileAttachedToRecord
	 *   Purpose     :To process the list of records after upsert. This method will insert process transaction records if there is any exception.
	 */
	public static ContentVersion createFileAttachedToRecord(Blob fileContents, Id attachedTo, String fileName) {
		ContentVersion fileToUpload = new ContentVersion();
		fileToUpload.ContentLocation = 'S'; // Salesforce. The other option is: 'E'
		fileToUpload.pathOnClient = fileName;
		fileToUpload.title = fileName;
		fileToUpload.versionData = fileContents;
		fileToUpload.firstPublishLocationId = attachedTo;
		return fileToUpload;
	}
	// Method to check if the trigger has been deactivated from the custom metadata type Trigger config.
	public static Boolean checkTriggerConfigForDeactivation() {
		// Get the object on which trigger is running.
		SObjectType triggerType = trigger.isDelete ? trigger.old.getSObjectType() : trigger.new.getSObjectType();
		//getting custom metadata information for trigger object.
		List < Trigger_Config__mdt > triggerConfig = [Select Id, MasterLabel, Active__c, User_Id__c
			FROM Trigger_Config__mdt
			WHERE MasterLabel = : String.valueOf(triggerType)
		];
		Boolean bypassTrigger = false;
		//Bypass the trigger validation for the custom metadata record which has Active field as false.
		//If the user Id is filled,deactivate the trigger for only that user, else deactivate for all users.
		if (triggerConfig[0].Active__c == false && ((triggerConfig[0].User_Id__c == null) || (userinfo.getUserId() == triggerConfig[0].User_Id__c))) {
			bypassTrigger = true;
		}
		return bypassTrigger;
	}
	/*
	 * @description this is a method used to get Account for  Kis Number
	 * @param kisNoAccountMap  Map storing Kis Number and Account.
	 * @param kisNoCaseMap  Map storing Kis Number and Case.
	 * @return kisNoAccountMap returns account with Kis Number
	 */
	public static Map < String, Account > getAccountforKisNumber(Map < String, Case > kisNoCaseMap) {
		Map < string, Account > kisNoAccountMap = new Map < string, Account > (); // Map storing Kis Number and Account.
		if (!kisNoCaseMap.KeySet().isEmpty()) { //for cases with kis number 
			for (Account acc: [select id, KIS_Number__c, Segment_Level2__c, Segment_Level4__c from account where KIS_Number__c in : kisNoCaseMap.KeySet()]) { //get all the accounts for the given Kis Number
				kisNoAccountMap.put(acc.KIS_Number__c, acc); // map of kis number and Account
			}
		}
		return kisNoAccountMap;
	}
	/*
	 * @description this is a method used to get Account List for CVR Number
	 * @param cvrAccountListMap Map storing CVR Number and List of Account.
	 * @param cvrCaseMap Map storing CVR and Case.
	 * @return cvrAccountListMap returns account list with CVR Number
	 */
	public static Map < String, List < Account >> getAccountsforCVR(Map < String, Case > cvrCaseMap) {
		Map < string, List < Account >> cvrAccountListMap = new Map < string, List < Account >> ();
		if (!CVRCaseMap.KeySet().isEmpty()) { // for cases with CVR 
			for (Account acc: [select id, CVR__c, Segment_Level2__c, Segment_Level4__c from Account where CVR__c in : cvrCaseMap.KeySet()]) { //get all the accounts for the given CVR number
				if (cvrAccountListMap.containsKey(acc.CVR__c)) {
					cvrAccountListMap.get(acc.CVR__c).add(acc);
				} else {
					cvrAccountListMap.put(acc.CVR__c, new List < Account > {
						acc
					});
				}
			}
		}
		return cvrAccountListMap;
	}
	/*
	 * @description this method returns the contact based on the email.
	 * @param caseList List of cases created.
	 * @return void nothing returned as update is happening inside the method
	 */
	public static Map < String, Contact > getContactfromEmail(List < String > webEmailList) {
		String strEmailFields = '';
		String condition = '';
		String emList = '';
		for (String eM: webEmailList) {
			emList += ', \'' + eM + '\'';
		}
		emList = emList.removeStart(',');
		List < String > EmailListFields = new List < String > ();
		for (Schema.SObjectField field: Contact.getSobjectType().getDescribe().fields.getMap().values()) {
			if (Schema.DisplayType.EMAIL == field.getDescribe().getType()) {
				strEmailFields += ', ' + field.getDescribe().getName();
				EmailListFields.add(field.getDescribe().getName());
				condition += ' OR ' + field.getDescribe().getName() + ' IN (' + emList + ')';
			}
		}
		strEmailFields = strEmailFields.removeStart(',');
		condition = condition.removeStart(' OR');
		String querystring = 'select id,AccountId,Account.CVR__c,Account.Segment_Level2__c,Account.Segment_Level4__c,' + strEmailFields + ' from Contact where ' + condition;
		List < Contact > conList = Database.query(querystring);
		Set < String > emailExclusionSet = new Set < String > ();
		Map < String, Contact > emailContactMap = new Map < String, Contact > ();
		for (Contact c: conList) {
			for (String S: EmailListFields) {
				if (c.get(S) != null && !emailContactMap.containsKey((String) c.get(S)) && !emailExclusionSet.contains((String) c.get(S))) {
					emailContactMap.put((String) c.get(S), c);
				} else if (emailContactMap != null && emailContactMap.containsKey((String) c.get(S)) && c.Id != emailContactMap.get((String) c.get(S)).Id) {
					emailExclusionSet.add((String) c.get(S));
					emailContactMap.remove((String) c.get(S));
				}
			}
		}
		if (!emailContactMap.isEmpty()) {
			return emailContactMap;
		}
		return null;
	}
	/*
	 * @description this method returns the Fields based on the Layout and Sections
	 * @param Layout and Section Names
	 * @return Field names
	 */
	@AuraEnabled(cacheable = true)
	public static List < String > getLayoutFields(String LayoutName, String SectionNames, String FieldsToAvoid) {
		MAP < String, String > MapOfSections = new MAP < String, String > ();
		MAP < String, String > MapOfFields = new MAP < String, String > ();
		for (String SectionVal: SectionNames.Split(',')) {
			MapOfSections.put(SectionVal, SectionVal);
		}
		List < Metadata.Metadata > layouts = Metadata.Operations.retrieve(Metadata.MetadataType.Layout, new List < String > {
			LayoutName
		});
		Metadata.Layout layoutMd = (Metadata.Layout) layouts.get(0);
		for (Metadata.LayoutSection section: layoutMd.layoutSections) {
			if (!MapOfSections.isEmpty() && MapOfSections.get(section.label) != null) {
				for (Metadata.LayoutColumn column: section.layoutColumns) {
					if (column.layoutItems != null) {
						for (Metadata.LayoutItem item: column.layoutItems) {
							MapOfFields.put(item.field, item.field);
						}
					}
				}
			}
		}
		if (FieldsToAvoid != null || FieldsToAvoid != '') {
			for (String FieldsToAvoidVal: FieldsToAvoid.Split(',')) {
				MapOfFields.remove(FieldsToAvoidVal);
			}
		}
		return MapOfFields.values();
	}
	/*
	 * @description this is a method used to get Account for  Kis Number
	 * @param kisNoAccountMap  Map storing Kis Number and Account.
	 * @param kisNoCaseMap  Map storing Kis Number and Lead.
	 * @return kisNoAccountMap returns account with Kis Number
	 */
	public static Map < String, Account > getAccountforKisNumber(Map < String, Lead > kisNoLeadMap) {
		Map < string, Account > kisNoAccountMap = new Map < string, Account > (); // Map storing Kis Number and Account.
		if (!kisNoLeadMap.KeySet().isEmpty()) { //for Lead with kis number 
			for (Account acc: [select id, KIS_Number__c, Head_Segment__c, Segment_Level4__c from account where KIS_Number__c in : kisNoLeadMap.KeySet()]) { //get all the accounts for the given Kis Number
				kisNoAccountMap.put(acc.KIS_Number__c, acc); // map of kis number and Account
			}
		}
		return kisNoAccountMap;
	}
	/*
	 * @description this is a method used to get Account List for CVR Number
	 * @param cvrAccountListMap Map storing CVR Number and List of Account.
	 * @param cvrCaseMap Map storing CVR and Lead.
	 * @return cvrAccountListMap returns account list with CVR Number
	 */
	public static Map < String, List < Account >> getAccountsforCVR(Map < String, Lead > cvrLeadMap) {
		Map < string, List < Account >> cvrAccountListMap = new Map < string, List < Account >> ();
		if (!CVRLeadMap.KeySet().isEmpty()) { // for Lead with CVR 
			for (Account acc: [select id, CVR__c, Head_Segment__c, Segment_Level4__c from Account where CVR__c in : cvrLeadMap.KeySet()]) { //get all the accounts for the given CVR number
				if (cvrAccountListMap.containsKey(acc.CVR__c)) {
					cvrAccountListMap.get(acc.CVR__c).add(acc);
				} else {
					cvrAccountListMap.put(acc.CVR__c, new List < Account > {
						acc
					});
				}
			}
		}
		return cvrAccountListMap;
	}
	/*
	 *   Method  : generateSaltedEncryptedId
	 *   Purpose : Used for generating a secure external id. Returns a HEX encoded SHA id as data type String 
	 *   @return : String
	 */
	public static String generateSaltedEncryptedId() {
		Double randomNumber = Math.random();
		Blob myBlob = Blob.valueOf(randomNumber + '-' + UserInfo.getOrganizationId()); // randomNumber-orgId
		Blob mySha = Crypto.generateDigest('SHA-256', myBlob);
		String myHex = EncodingUtil.convertToHex(mySha);
		String shortUuid = myHex.substring(0, 10);
		return shortUuid;
	}
	/*
	 *   Method  : isEmailDeliverabilityEnabled
	 *   Purpose : Used for checking if the email deliverability is switched ON or OFF. 
	 *   Used in test class to check email alerts only when the email deliverability is ON.
	 *   @return : boolean i
	 */
	public static boolean isEmailDeliverabilityEnabled() {
		Boolean emailDeliverabilityEnabled = true;
		try {
			Messaging.reserveSingleEmailCapacity(1);
			Messaging.reserveMassEmailCapacity(1);
		} catch (System.NoAccessException e) {
			emailDeliverabilityEnabled = false;
		}
		return emailDeliverabilityEnabled;
	}
	/*
	 *   Method  : getCaseRecordTypeId
	 *   Purpose : Used for getting the Case Recordtype id based on Recordtype Name
	 *   @return : case record type id
	 */
	public static Id getCaseRecordTypeId(String recordTypeName) {
		return Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(recordTypeName).getRecordTypeId();
	}
	/*
	 *   Method  : getHttpRequest
	 *   Purpose : Utility method used for getting the http request
	 *   @return : HttpRequest
	 */
	public static HttpRequest getHttpRequest(HttpWrapper wrapper) {
		HttpRequest request = new HttpRequest();
		request.setEndpoint(wrapper.endPoint);
		request.setMethod(wrapper.method);
		if (wrapper.body != null) {
			request.setBody(wrapper.body);
		}
		if (wrapper.requestHeadersMap != null) {
			for (String key: wrapper.requestHeadersMap.keySet()) {
				request.setHeader(key, wrapper.requestHeadersMap.get(key));
			}
		}
		if (wrapper.clientCertificateName != null) {
			request.setClientCertificateName(wrapper.clientCertificateName);
		}
		return request;
	}
	/*
	 *   Method  : invokeRestService
	 *   Purpose : generic API service method which will support 
	 *   @return : case record type id
	 */
	public static HttpResponse invokeRestService(HttpWrapper wrapper) {
		Http http = new Http();
		Httpresponse response = null;
		String responseBody = null;
		String responseStatus = null;
		try {
			response = http.send(getHttpRequest(wrapper));
		} catch (CalloutException e) { // To handle read time out exception
			responseBody = e.getMessage();
			responseStatus = '503';
			retryAndOrLogError(JSON.serialize(wrapper), responseBody, responseStatus);
		}
		if (response != null && !wrapper.successHttpStatusCodes.contains(response.getStatusCode())) {
			responseBody = response.getBody();
			responseStatus = String.valueOf(response.getStatusCode());
			retryAndOrLogError(JSON.serialize(wrapper), responseBody, responseStatus);
		}
		return response;
	}
	@future(callout = true)
	public static void retryAndOrLogError(String jsonWrapper, String responseBody, String responseStatus) {
		HttpWrapper wrapper = (HttpWrapper) JSON.deserialize(jsonWrapper, HttpWrapper.class);
		System.debug('!!!WRAPPER: ' + wrapper);
		ProcessTransaction__c proccessTransaction = new ProcessTransaction__c();
		proccessTransaction.Error_Message__c = responseBody;
		proccessTransaction.IsSuccessTransaction__c = false;
		proccessTransaction.Process__c = wrapper.process;
		proccessTransaction.Request_Details__c = wrapper.body;
		proccessTransaction.End_Point_URL__c = wrapper.endPoint;
		proccessTransaction.Response_Details__c = responseBody;
		proccessTransaction.Status_Code__c = responseStatus;
		proccessTransaction.ClassName__c = wrapper.className;
		proccessTransaction.ClassMethodName__c = wrapper.classMethodName;
		if ((wrapper.retryScheduleInMinutes != null && !wrapper.retryScheduleInMinutes.isEmpty()) || wrapper.retryScheduleInMinutesDefault) {
			wrapper.processTransaction = proccessTransaction;
			System.enqueueJob(new RetryFailedCallout(wrapper));
		} else {
			insertSObjectRecords(new List < ProcessTransaction__c > {
				proccessTransaction
			}, 'UtilityController.retryAndOrLogError', false);
		}
	}
	//returns the Datetime formatted in the Europe/Paris Timezone, which is the same we're using on User records
	public static String formatDate(DateTime dateToFormat) {
		return dateToFormat != null ? dateToFormat.format('yyyy-MM-dd HH:mm:ss', 'Europe/Paris') : null;
	}
	//returns the Datetime formatted in the Europe/Paris Timezone, which is the same we're using on User records
	public static String formatDateInDanish(DateTime dateToFormat) {
		return dateToFormat != null ? dateToFormat.format('dd-MM-yyyy HH:mm:ss', 'Europe/Paris') : null;
	}
	public static String listToString(List < String > aList) {
		return string.join(aList, ',');
	}
	//get endpoint from the Custom Metadata Endpoint_Definition__mdt
	public static String getEndpoint(String application) {
		String searchString = application + '%';
		//if test is running we hardcode the baseURL to get code coverage for all scenarios in all environments
		String baseURL;
		if (!Test.isRunningTest()) {
			baseURL = URL.getSalesforceBaseUrl().toExternalForm();
		} else {
			if (application == 'ITSG_Prod') {
				baseURL = 'https://tdcerhverv.my.salesforce.com';
			} else if (application == 'ITSG_Test') {
				baseURL = 'https://tdcerhverv--sandbox.my.salesforce.com';
			}
		}
		List < Endpoint_Definition__mdt > endpointDefinitions = [SELECT DeveloperName, Environment_Base_URL__c, Endpoint__c FROM Endpoint_Definition__mdt WHERE DeveloperName LIKE: searchString];
		if (!endpointDefinitions.isEmpty()) {
			String catchAllEndpoint;
			for (Endpoint_Definition__mdt endpointDefinition: endpointDefinitions) {
				if (endpointDefinition.Environment_Base_URL__c == baseURL) {
					return endpointDefinition.Endpoint__c;
				} else if (String.isBlank(endpointDefinition.Environment_Base_URL__c)) {
					catchAllEndpoint = endpointDefinition.Endpoint__c;
				}
			}
			return catchAllEndpoint;
		}
		return 'No endpoint matching the application';
	}
	public static Datetime getDatetimeInDanishTimezone(Datetime dt) {
		if (dt != null) {
			Timezone tz = Timezone.getTimeZone('Europe/Paris');
			Integer offset = tz.getOffset(dt);
			Datetime danishDt = dt.addSeconds(offset / 1000);
			return danishDt;
		}
		return null;
	}
	// Convert Datetime into a String with Zulu format (the same format as Chipper delivers)
	public static String getZuluDatetimeString(Datetime dt) {
		if (dt != null) {
			return dt.formatGMT('yyyy-MM-dd\'T\'HH:mm:ss.SSSZ');
		}
		return null;
	}
	public static Response convertSaveResultToResponseObject(Database.SaveResult sr) {
		Response res = new UtilityController.Response();
		res.success = sr.success;
		res.id = sr.id;
		res.errors = new UtilityController.Error[] {};
		for (Database.Error err: sr.getErrors()) {
			res.errors.add(new Error(String.valueOf(err.getStatusCode()), err.getMessage()));
		}
		return res;
	}
	public class Response {
		public String id;
		public boolean success;
		public Error[] errors;
	}
	public class Error {
		public String statusCode;
		public String message;
		public Error(String statusCode, string message) {
			this.statusCode = statusCode;
			this.message = message;
		}
	}
	@AuraEnabled(cacheable = true)
	public static GlobalConfig__c getGlobalConfigSetting() {
		return GlobalConfig__c.getOrgDefaults();
	}
	/*
	 * @description: this is a method used to get PriceBookEntryId  for Provided Product Number and PriceBook
	 * @param :productNumber for product Number.
	 * @param :priceBookId for searching the product number from the Pricebook entry 
	 * @return :return priceBookEntryId from pricebook entry 
	 */
	public static Id findPriceBookEntryForProductNumber(String productNumber, String priceBookId) {
		Id priceBookEntryId;
		try {
			priceBookEntryId = [select Id from PricebookEntry where Product2.Product_Number__c = : productNumber and Pricebook2Id = : priceBookId].id;
		} catch (QueryException qe) {
			System.debug('PriceBook Query Exception' + qe.getMessage());
		}
		System.debug('priceBookEntryId :::::::' + priceBookEntryId);
		return priceBookEntryId;
	}
	/*
	 * @description: this is a method used to return the Userif for provided mid 
	 * @param :mId for User.
	 * @return :return UserId value for the user related to Mid If user is not present then it returns the userId value of data migration user from pricebook entry 
	 */
	public static Id getUserIdByMidElseDataMIgrationUser(String mid) {
		Id userId;
		try {
			userId = [SELECT id FROM User WHERE MID__c = : mid].Id;
		} catch (QueryException qe) {
			userId = [select id from user where name = 'Data Migration User'].Id;
		}
		return userId;
	}
	/*
	* @description: this is a method used to get accountId for KIS_Number__c
	* @param :mId for product Number.
	* @return :return UserId value for the user related to Mid If user is not present then it returns the userId value of data migration user from pricebook entry 
	
	*/
	public static Id uploadBase64FileToObject(Id recordId, String blobItem, String name) {
		Id contentDocumentId;
		try {
			//Create Document
			ContentVersion contentVersion = new Contentversion();
			contentVersion.Title = name;
			contentVersion.ContentLocation = 'S';
			contentVersion.PathOnClient = '/' + name;
			contentVersion.VersionData = EncodingUtil.base64Decode(blobItem);
			contentVersion.IsMajorVersion = true;
			insert contentVersion;
			//Get Content Documents
			contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = : contentVersion.Id].ContentDocumentId;
			//Create ContentDocumentLink
			ContentDocumentLink cdl = New ContentDocumentLink();
			cdl.LinkedEntityId = recordId;
			cdl.ContentDocumentId = contentDocumentId;
			cdl.ShareType = 'V';
			insert cdl;
		} catch (System.CalloutException e) {}
		return contentDocumentId;
	}
	/*
	 * @description: this is a method used to email a specific user
	 * @param :userId - Id of the user to be emailed
	 * @param :className - String className to be inserted in the Subject of the email
	 * @param :job - AsyncApexJob job that is running
	 * @param :recordsProcessed - Integer used to email the count of records processed
	 * @param :failedIds - String to capture semi-colon separated Ids
	 * @calls : sendEmail method
	 * @return :return void
	 */
	public static void emailDevelopers(Id userId, String className, AsyncApexJob job, Integer recordsProcessed, String failedIds) {
		String userEmail = [SELECT Id, Email FROM User WHERE Id = : userId].Email;
		List < String > failedIdsList = new List < String > ();
		if (String.isNotBlank(failedIds)) {
			failedIdsList = failedIds.split(';');
		}
		String body = ' The batch Apex job with Id ' + job.Id + ' has executed ' + job.TotalJobItems + ' batches \n and  ' + recordsProcessed + ' records were processed out of which ' + failedIdsList.size() + ' records failed to get upserted. ' + '\n  ';
		Integer countFail = 0;
		if (failedIdsList.size() > 0) {
			body += '\n See the list of unique id(s) from the records which were not updated: ';
			for (String id: failedIdsList) {
				if (!body.contains(id)) {
					countFail++;
					body += '\n ' + countFail + ') ' + id + ' ';
				}
			}
		}
		String subject = className + ' - Status: ' + job.Status;
		sendEmail(userEmail, subject, body);
	}
	/*
	 * @description: this is a method used to email a specific user
	 * @param :toAddresses - String with semi-colon separated emails addresses
	 * @param :subject - String to include the subject of the email
	 * @param :body - String to capture the email body
	 * @return :return void
	 */
	public static void sendEmail(String toAddresses, String subject, String body) {
		Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
		email.toAddresses = toAddresses.split(';');
		email.setSubject(subject);
		email.setPlainTextBody(body);
		email.setCcAddresses(email.toAddresses);
		email.setSaveAsActivity(false);
		try {
			Messaging.SendEmailResult[] result = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {
				email
			});
		} catch (Exception ex) {
			System.debug('Error sending email: ' + ex.getMessage() + ', line: ' + ex.getLineNumber());
		}
	}
	/*
	 * @description: this is a method used to create a FeedItem specific user
	 * @param :userId - Id of the user to be emailed
	 * @param :body - String to represent body of the post
	 * @return :return void
	 */
	public static FeedItem createFeedItem(Boolean doInsert, Id userId, String body) {
		FeedItem post = new FeedItem();
		post.ParentId = userId;
		post.Body = body;
		if (doInsert) {
			insert post;
		}
		return post;
	}
	/*
	 * @description: This Method will return the accountId for specific Kis Number Provided
	 * @param :kisNumber - KisNumber for the Accopunt
	 * @param :accountQueryResponse - send the response if Account is not found 
	 * @return :return accountId
	 */
	public static id getAccountIdByKisNumber(String kisNumber) {
		Id accId;
		try {
			accId = [select id from Account where KIS_Number__c = : kisNumber].id;
		} catch (QueryException qe) {
			System.debug('PriceBook Query Exception' + qe.getMessage());
		}
		return accId;
	}
	/*
	 * @description: This Method will return the RestResponse for specific status code and responseBody
	 * @param :standardResponse - RestResponse for the response context created prior to this meth0d
	 * @param :statusCode - RestResponse status code
	 * @param :responseBody -  RestResponse body
	 * @return :return RestResponse
	 */
	public static void createJSONRestResponse(Integer statusCode, String responseBody) {
		RestResponse standardResponse = RestContext.response;
		standardResponse.addHeader('Content-Type', 'application/json');
		standardResponse.statusCode = statusCode;
		standardResponse.responseBody = Blob.valueOf(responseBody);
	}
	public static Map < Id, Contact > getContactBasedOnIds(Set < Id > contactIds) {
		Map < Id, Contact > retContactMap = new Map < Id, Contact > ();
		for (Contact con: [SELECT Id, FirstName, LastName, Email, Phone FROM Contact WHERE Id IN: contactIds]) {
			retContactMap.put(con.Id, con);
		}
		return retContactMap;
	}
	public static Map < Id, Account > getAccountBasedOnIds(Set < Id > accountIds) {
		Map < Id, Account > retAccountMap = new Map < Id, Account > ();
		for (Account acc: [SELECT Id, Name FROM Account WHERE Id IN: accountIds]) {
			retAccountMap.put(acc.Id, acc);
		}
		return retAccountMap;
	}
	public static Contact newContactfromMCLead(Lead mcLead) {
		Contact newContact = new Contact();
		newContact.Id = null;
		newContact.FirstName = mcLead.FirstName;
		newContact.LastName = mcLead.LastName;
		newContact.Email = mcLead.Email;
		newContact.Phone = mcLead.Phone;
		newContact.MobilePhone = mcLead.MobilePhone;
		newContact.AccountId = mcLead.Account_name__c;
		newContact.Inactive__c = false;
		newContact.Email_Opt_In__c = mcLead.Email_Opt_In__c;
		return newContact;
	}
}