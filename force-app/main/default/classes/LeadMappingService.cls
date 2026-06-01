/****************************************************************************************************************
* Author     : Chaitali Mistry
* Date       : 01 April, 2025
* Purpose    : This class is explicitly used for mapping Account and Contact on Lead based on Web_CVR and Email fields
               on Leads.
			   It updates Email Opt in field on Contact and also creates new contact if no contact is found 
			   required account or at all..
			   This also covers functionality to associate Account and Contact based on CVR.
* Test Class : LeadMappingServiceTest..
* Modification Logs :
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------

***************************** *****************************************************************************************/
public with sharing class LeadMappingService {
	/*********************************************************************************************************
	     *   Method    : leadMapping
	     *   Purpose   : used to associate marketing Leads with Account and contact for given cvr number
	     *   @param cvrAccountListMap - Map storing CVR and Account.
	     *   @param updateLeadList- List storing all new leads.
	     *   @param mcEmailContactMap - Map storing supplied email and Contact
	     *   @return null
	************************************************************************************************************/
	public static void leadMapping(Map < String, List < Account >> cvrAccountListMap, List < Lead > updateLeadList, Map < String, Contact > mcEmailContactMap) {
		Set < String > setEmails = new Set < String > ();
		List < Contact > contactsToUpdate = new List < Contact > ();
		Set < Id > duplicateCheck = new Set < Id > ();
		Map < Id, String > checkforMoreContactMap = new Map < Id, String > ();
		ContactProcessingWrapper contactWrapper = new ContactProcessingWrapper();
		for (Lead l: updateLeadList) {
			String cvr = l.Web_CVR__c;
			String uniqueKey = getuniqueKey(cvr, l.Email, l.Web_Email__c); // get cvr and email unique combination ex : 56567665_
			String orUniqueKey = null;
			if (uniqueKey!=null && uniqueKey.contains(',')) {
				List < String > keys = uniqueKey.split(',', 2); // Split into max 2 parts
				uniqueKey = keys[0].trim(); // Email value
				orUniqueKey = keys[1].trim(); // Web Email value
			}
			if (uniqueKey != null && mcEmailContactMap.containsKey(uniqueKey)) {
                //if Contact exist on for given email and CVR, update that
				processExistingContact(l, mcEmailContactMap.get(uniqueKey), contactWrapper);
			} else if (orUniqueKey != null && mcEmailContactMap.containsKey(orUniqueKey)) {
                 //if Contact exist on for given web email and CVR, update that
				processExistingContact(l, mcEmailContactMap.get(orUniqueKey), contactWrapper);
			} else {
                // otherwise create new
				processNewContact(l, cvrAccountListMap, contactWrapper);
			}
		}
		updateContacts(contactWrapper.contactsToUpdate, contactWrapper.checkforMoreContactMap, contactWrapper.duplicateCheck);
		//insertContacts(contactWrapper.contactsToInsert);
		for (Contact c: contactWrapper.checkNewContactMap.values()) {
			System.debug('&%& before error' + c);
		}
		List < Contact > contactsToInsert = new List < Contact > (contactWrapper.checkNewContactMap.values());
		insertContacts(contactsToInsert);
	}
	/*********************************************************************************************************************
	 *   Method    : processExistingContact
	 *   Purpose   : used to process existing contacts and update it
	 *   @param l - Current lead
	 *   @param existingContact- Current contact
	 *   @param contactsToUpdate - List of contacts to update
	 *   @param checkforMoreContactMap - Map of Account Id and Email
	 *   @param duplicateCheck - Set of contact Ids
	 *   @return null
	 ***********************************************************************************************************************/
	private static void processExistingContact(Lead l, Contact existingContact, ContactProcessingWrapper contactWrapper) {
		l.Account_name__c = existingContact.AccountId;
		l.Contact__c = existingContact.Id;
        //If found contact is inactive, activate it.
		if (existingContact.Inactive__c) {
			existingContact.Inactive__c = false;
		}
		if (!existingContact.Email_Opt_In__c && l.Email_Opt_In__c) {
            //If found contact has Email Opt in as false,but new lead pass Email Opt in as true then check if there are more active contacts on same account.
			existingContact.Email_Opt_In__c = true;
			contactWrapper.checkforMoreContactMap.put(existingContact.AccountId, existingContact.Email);
			contactWrapper.duplicateCheck.add(existingContact.Id);
		}
        // add to contactsToUpdate list
		if (!contactWrapper.contactsToUpdate.contains(existingContact)) {
			contactWrapper.contactsToUpdate.add(existingContact);
		}
	}
	/******************************************************************************************************************
	 *   Method    : processNewContact
	 *   Purpose   : Used to process new contact
	 *   @param l - Current lead
	 *   @param contactWrapper - Wrapper that has checkNewContactMap
	 *   @return null
	 ********************************************************************************************************************/
	private static void processNewContact(Lead l, Map < String, List < Account >> cvrAccountListMap, ContactProcessingWrapper contactWrapper) {
		String cvr = l.Web_CVR__c;
		String email;
		if (cvrAccountListMap.containsKey(cvr) && cvrAccountListMap.get(cvr).size() == 1) {
			l.Account_name__c = cvrAccountListMap.get(cvr).get(0).Id;
			Contact newContact = UtilityController.newContactfromMCLead(l);
            // get unique combination of CVR and Email
			String valueEmailStr = cvr + '_' + l.Email;
			String valueWebEmailStr = cvr + '_' + l.Web_Email__c;
			if (newContact.Id == null) {
				if (contactWrapper.checkNewContactMap.containsKey(valueEmailStr) && contactWrapper.checkNewContactMap.get(valueEmailStr).Email_Opt_In__c == false && l.Email_Opt_In__c) {
					//If contact is already added to map but Email opt in was false on it 
					//whereas new contact with unique same combination has Email opt in true, prefer that.
                    contactWrapper.checkNewContactMap.remove(valueEmailStr);
					contactWrapper.checkNewContactMap.put(valueEmailStr, newContact);
				} else if (l.Web_Email__c != l.Email && contactWrapper.checkNewContactMap.containsKey(valueWebEmailStr) && contactWrapper.checkNewContactMap.get(valueWebEmailStr).Email_Opt_In__c == false && l.Email_Opt_In__c) {
					contactWrapper.checkNewContactMap.remove(valueWebEmailStr);					
					contactWrapper.checkNewContactMap.put(valueWebEmailStr, newContact);
				} else if (!contactWrapper.checkNewContactMap.containsKey(valueEmailStr) && !contactWrapper.checkNewContactMap.containsKey(valueWebEmailStr)) {
					//If contact is not added to previously
                    contactWrapper.checkNewContactMap.put(valueEmailStr, newContact);
				}
			}
		}
	}
	/******************************************************************************************************************
	 *   Method    : updateContacts
	 *   Purpose   : Used to update contact if it has to be activated or if Email_opt_in__c needs to be set
	 *   @param contactsToUpdate - List of contacts to update
	 *   @param checkforMoreContactMap- Map of AcocuntId and email
	 *   @param duplicateCheck - Set of Contact Ids for duplicate checks
	 *   @return null
	 ********************************************************************************************************************/
	private static void updateContacts(List < Contact > contactsToUpdate, Map < Id, String > checkforMoreContactMap, Set < Id > duplicateCheck) {
		List < Contact > anymoreContacts = checkforMoreContactUpdate(checkforMoreContactMap, duplicateCheck);
		if (!anymoreContacts.isEmpty()) {
			contactsToUpdate.addAll(anymoreContacts);
		}
		if (!contactsToUpdate.isEmpty() && Schema.sObjectType.Contact.isUpdateable()) {
			Database.SaveResult[] results = Database.update(contactsToUpdate, false);
			UtilityController.handleExceptionOnRecords(results, contactsToUpdate, 'LeadMappingService - ContactUpdate');
		}
	}
	/******************************************************************************************************************
	 *   Method    : insertContacts
	 *   Purpose   : Used to update contact if it has to be activated or if Email_opt_in__c needs to be set
	 *   @param contactsToInsert - List of contacts to insert
	 *   @return null
	 ********************************************************************************************************************/
	private static void insertContacts(List < Contact > contactsToInsert) {
		//private static void insertContacts(Map <String, Contact > contactsToInsertMap) {
		// Convert the map to a list of Contacts
		SYstem.debug('contactsToInsert insert method' + contactsToInsert);
		if (!contactsToInsert.isEmpty() && Schema.sObjectType.Contact.isCreateable()) {
			// Step 1: Create DMLOptions
			Database.DMLOptions dml = new Database.DMLOptions();
			dml.DuplicateRuleHeader.allowSave = true;
			dml.DuplicateRuleHeader.runAsCurrentUser = true;
			// Step 2: Apply DMLOptions to each record
			for (Contact c: contactsToInsert) {
				c.setOptions(dml);
			}
			Database.SaveResult[] results = Database.insert(contactsToInsert, dml);
			// Step 4: Handle exceptions
			UtilityController.handleExceptionOnInsertRecords(results, 'LeadMappingService - ContactInsert');
		}
	}
	/******************************************************************************************************************
	 *   Method    : checkforMoreContactUpdate
	 *   Purpose   : Used to check if there are more contacts with same CVR, if yes set Email_Opt in to true
	 * 				 only if its Marketing lead and lead has set Email_Opt in to true
	 *   @param newMCMap - Map of Account Id and Email
	 *   @param excludeIds - Set of contact Ids to avoid duplicate
	 *   @return List of contacts
	 ********************************************************************************************************************/
	public static List < Contact > checkforMoreContactUpdate(Map < Id, String > newMCMap, Set < Id > excludeIds) {
		List < Contact > contacts = [
			SELECT Id, AccountId, Email_Opt_In__c, Email, Inactive__c
			FROM Contact
			WHERE AccountId IN: newMCMap.keySet()
			AND Email IN: newMCMap.values()
			AND Email_Opt_In__c = false
			AND Inactive__c = false AND Id NOT IN: excludeIds
		];
		for (Contact c: contacts) {
			if (c.Email == newMCMap.get(c.AccountId)) {
				c.Email_Opt_In__c = true;
			}
		}
		return contacts;
	}
	/*****************************************************************************************************************
	 *   Method    : associateLeadWithAccountContactforKisNumber
	 *   Purpose   : used to associate Leads with Account and contact for given kiss number
	 *   @param kisNoLeadMap Map storing Kis Number and Lead.
	 *   @param kisNoAccountMap Map storing Kis Number and Account.
	 *   @param emailContactMap Map storing supplied email and Contact
	 *   @return updateLeadList returns Lead list with Kis Number
	 ******************************************************************************************************************/
	public static void associateLeadWithAccountContactforKisNumber(Map < String, Account > kisNoAccountMap, Map < String, Contact > emailContactMap, List < Lead > updateLeadList) {
		// Iterate over lead List
		for (Lead l: updateLeadList) {
			String kisNo = l.Web_KIS_Number__c;
			// Check if Account exist with given Kis nr.
			if (kisNoAccountMap.containsKey(kisNo)) {
				l.Account_name__c = kisNoAccountMap.get(kisNo).id; // Associate Account based on Kis Nr
				if (emailContactMap != null && emailContactMap.containsKey(l.Web_Email__c) && emailContactMap.get(l.Web_Email__c) != null) {
					l.Contact__c = emailContactMap.get(l.Web_Email__c).Id;
				} // Associate Contact based on supplied Web Email
			}
		}
	}
	/******************************************************************************************************************
	 *   Method    : getUniqueKey
	 *   Purpose   : Used to form a unique key with combination of Account'cvr and contact's email
	 *   @param newMCMap - Map of Account Id and Email
	 *   @param excludeIds - Set of contact Ids to avoid duplicate
	 *   @return uniqueKey - String combination of Account'cvr and contact's email
	 ********************************************************************************************************************/
	public static String getUniqueKey(String cvr, String email, String webEmail) {
		String uniqueKey = null;
		if (email != webEmail && webEmail != null) {
			String webEmailValue = cvr + '_' + webEmail.toLowerCase();
			if (email != null) {
				String emailEmailValue = cvr + '_' + email.toLowerCase();
				uniqueKey = emailEmailValue + ',' + webEmailValue;
			} else {
				uniqueKey = webEmailValue;
			}
		} else if (email != null) {
			uniqueKey = cvr + '_' + email.toLowerCase();
		}
		return uniqueKey;
	}
}