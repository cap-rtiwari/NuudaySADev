/***************************************************************************************************************
* Author    :Vishal Nayak
* Date      :11 Oct May, 2019
* Purpose   :Contains helper methods to be called from Lead Trigger.
* Test Class: LeadTriggerHelperTest..
* Modification Logs :
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
Carsten Stage               01-06-2022          SFT-4620: added ProcessTransaction coverage for various scenarios
***************************** *****************************************************************************************/
public class LeadTriggerHelper extends TriggerHandler {
	/*
	 *   Method    : triggerAssignmentRules
	 *   Purpose   : Trigger Assignment Rules for assigning lead owner to relevant queue based on assignment rules
	 *   @param newLeadList holds all new Lead list
	 */
	@AuraEnabled
	public static void triggerAssignmentRules(List < Lead > newLeadList) {
		Lead leadObj = null;
		List < Lead > updateLeadList = new List < Lead > ();
		for (Lead l: newLeadList) {
			leadObj = new Lead();
			leadObj.Id = l.id;
			updateLeadList.add(leadObj);
		}
		List < AssignmentRule > aRList = [SELECT Id FROM AssignmentRule WHERE SobjectType = 'Lead'
			AND Active = true limit 1
		];
		if (aRList != null && !aRList.isEmpty()) {
			try {
				TriggerHandler.bypass('LeadTriggerHandler');
				Database.DMLOptions dmo = new Database.DMLOptions();
				dmo.assignmentRuleHeader.useDefaultRule = true;
				Database.SaveResult[] srList = Database.update(updateLeadList, dmo);
				Care_Util.processResults(srList, updateLeadList);
				TriggerHandler.clearBypass('LeadTriggerHandler');
			} catch (Exception e) {
				ProcessTransaction__c pt = UtilityController.createProcessTransactionRecord('LeadTriggerHelper', 'Method triggerAssignmentRules() exception: ' + e.getMessage(), 'Error', null);
				insert pt;
			}
		} else {
			ProcessTransaction__c pt = UtilityController.createProcessTransactionRecord('LeadTriggerHelper', 'No active Assignment Rule found for Lead object', 'Error', null);
			insert pt;
		}
	}
	/*
	 *   Method    : assignAccountByKisNumberOrCvrOrContactEmail
	 *   Purpose   : This is method to distinguish whether a lead based on Kis nr or CVR nr supplied on lead
	 *   @param newList - List of new leads
	 *   @return null
	 */
	public static void assignAccountByKisNumberOrCvrOrContactEmail(List < Lead > newList) {
		List < Lead > kisleadList = new List < Lead > ();
		List < Lead > leadList = new List < Lead > ();
		for (Lead l: newList) {
			if (l.Web_KIS_Number__c != null) {
				kisleadList.add(l); //add to list if its marketing lead                     
			} else {
				leadList.add(l); //add to list if its any other lead (manual, web-open pages etc)
			}
		}
		if (!leadList.isEmpty()) {
			assignAccountContactToLeads(leadList); // pass marketing leads to the method for processing further.
		}
		if (!kisleadList.isEmpty()) {
			assignAccountByKisNumber(kisleadList); // pass any other leads to the method for processing further.
		}
	}
	/*
	 *   Method    : assignAccountByKisNumberOrCvrOrContactEmail
	 *   Purpose   : for customercare Leads to assign Account to Lead based on Kis Number or CVR.
	 *   @param    : LeadList List of Leads created.
	 */
	public static void assignAccountByKisNumber(List < Lead > leadList) {
		// Prepare necessary maps and lists
		Map < String, Lead > kisNoLeadMap = new Map < String, Lead > ();
		List < String > emailList = new List < String > ();
		Map < String, Account > kisNoAccountMap = new Map < String, Account > ();
		Map < String, Contact > emailContactMap = new Map < String, Contact > ();
		// Process the lead list and populate the maps and email list
		for (Lead l: leadList) {
			if (l.Web_KIS_Number__c != null) {
				kisNoLeadMap.put(l.Web_KIS_Number__c, l); // Map Kis Number and Lead
			}
			if (l.Web_Email__c != null) {
				emailList.add(l.Web_Email__c); // Add supplied email to the list
			} else if (l.Email != null) {
				emailList.add(l.Email); // Add manually entered email to the list
			}
		}
		// Retrieve Contact information based on emails
		if (!emailList.isEmpty()) {
			emailContactMap = UtilityController.getContactfromEmail(emailList);
		}
		// Handle Account association based on Kis Number
		if (!kisNoLeadMap.isEmpty()) {
			kisNoAccountMap = UtilityController.getAccountforKisNumber(kisNoLeadMap);
			if (!kisNoAccountMap.isEmpty()) {
				LeadMappingService.associateLeadWithAccountContactforKisNumber(kisNoAccountMap, emailContactMap, leadList);
			}
		}
	}
	/*
	 *   Method    : assignAccountContactToLeads
	 *   Purpose   : Assign Account and COntact to Leads based on Web_CVR and Email fields
	 *   @param    : LeadList List of Leads created.
	 */
	public static void assignAccountContactToLeads(List < Lead > leadList) {
		if (leadList.isEmpty()) {
			return;
		} // Early return to reduce nesting
		Map < String, Lead > cvrLeadMap = new Map < String, Lead > ();
		Map < String, String > emailContactMap = new Map < String, String > ();
		processLeads(leadList, cvrLeadMap, emailContactMap);
		Map < String, Contact > emailContactCVRMap = ContactAccountFinderService.passLeads(leadList);
		for (String key: emailContactCVRMap.keySet()) {}
		for (String acc: cvrLeadMap.keySet()) {}
		if (!cvrLeadMap.isEmpty()) {
			Map < String, List < Account >> cvrAccountListMap = UtilityController.getAccountsforCVR(cvrLeadMap);
			LeadMappingService.leadMapping(cvrAccountListMap, leadList, emailContactCVRMap);
		}
	}
	// Process the lead list and populate the maps and email list non marketing leads
	private static void processLeads(List < Lead > leadList, Map < String, Lead > cvrLeadMap, Map < String, String > mcEmailContactMap) {
		for (Lead l: leadList) {
			if (l.Web_CVR__c != null) {
				cvrLeadMap.put(l.Web_CVR__c, l);
				if (l.Email != null) {
					mcEmailContactMap.put(l.Email, l.Web_CVR__c);
				}
				if (l.Web_Email__c != null) {
					mcEmailContactMap.put(l.Web_Email__c, l.Web_CVR__c);
				}
			}
		}
	}
	/*
	 *   Method    : triggerAutoResponse
	 *   Purpose   : Purpose is to fix the issue wherein autoresponse are not triggered when leads are created via API's 
	 *   @param    : newlyInsertedLeads newly Inserted Lead
	 */
	public static void triggerAutoResponse(List < Lead > newlyInsertedLeads) {
		if (!newlyInsertedLeads.isEmpty()) {
			try {
				TriggerHandler.bypass('LeadTriggerHandler');
				List < Lead > updateLeadList = new List < Lead > ();
				Lead leadObj = null;
				for (Lead l: newlyInsertedLeads) {
					leadObj = new Lead();
					leadObj.Id = l.id;
					updateLeadList.add(leadObj);
				}
				Database.DMLOptions autoResponseOptions = new Database.DMLOptions();
				autoResponseOptions.EmailHeader.triggerAutoResponseEmail = true;
				Database.SaveResult[] results = Database.update(updateLeadList, autoResponseOptions);
				TriggerHandler.clearBypass('LeadTriggerHandler');
			} catch (Exception e) {
				ProcessTransaction__c pt = UtilityController.createProcessTransactionRecord('LeadTriggerHelper', e.getMessage(), 'Error', null);
				insert pt;
			}
		}
	}
	/**
	 * @description share partner originated leads with their original creators after their submission to TDC
	 * @author Marco Parisi | 12-05-2026
	 * @param leadList List of leads to share
	 * @return List<Lead> where the submitted partner lead OwnerId != CreatedById
	 **/
	public static void shareSubmittedLeadWithPartnerUser(List <Lead> leadList) {
		List <LeadShare> leadShareList = new List <LeadShare>();
		for(Lead lRec : leadList) {
			if(lRec.LeadSource == Dictionary.LEAD_SOURCE_PARTNER_SUBMITTED && 
			   !lRec.Not_Submitted_By_Partner__c && 
			   lRec.OwnerId != lRec.CreatedById) {
				LeadShare lShare = new LeadShare();
				lShare.LeadId = lRec.Id;
				lShare.UserOrGroupId = lRec.CreatedById;
				lShare.LeadAccessLevel = 'Read';
				lShare.RowCause = Schema.OpportunityShare.RowCause.Manual; //Schema.OpportunityShare.RowCause.Manual;
				leadShareList.add(lShare);
			}
		}

		if(!leadShareList.isEmpty()) {	
			try {
				UtilityController.insertSObjectRecords(leadShareList, 'Lead AfterTrigger shareSubmittedLeadWithPartnerUser', false);	
			} catch (Exception e) {
				ProcessTransaction__c pt = UtilityController.createProcessTransactionRecord('LeadTriggerHelper', e.getMessage(), 'Error', null);
				insert pt;
			}	
		}
	}
	/**
	 * @description Find all Leads where Account was changed
	 * @author: Carsten Stage
	 * @param newLeadList storing the trigger.new
	 * @param oldMap storing trigger.oldMap
	 * @return List<Lead> where the Account_name__c was changed
	 **/
	public static List < Lead > accountChanged(List < Lead > newLeadList, Map < Id, Lead > oldMap) {
		List < Lead > accountChangedLeads = new List < Lead > ();
		for (Lead l: newLeadList) {
			if (l.Account_name__c != oldMap.get(l.id).Account_name__c) {
				accountChangedLeads.add(l);
			}
		}
		return accountChangedLeads;
	}
	/**
	 * @description Find all Leads where the related Account was changed from non-secret to secret
	 * @author Lars Østergaard | 11-12-2020 
	 * @param newLeadList storing the trigger.new
	 * @param oldMap storing trigger.oldMap
	 * @return List<Lead> where the related Account was changed from non-secret to secret
	 **/
	public static List < Lead > accountChangedNonSecretToSecret(List < Lead > newLeadList, Map < Id, Lead > oldMap) {
		Map < Id, Lead > newAccountChanged = new Map < Id, Lead > ();
		Map < Id, Lead > oldAccountChanged = new Map < Id, Lead > ();
		//verify that Account has changed
		for (Lead l: newLeadList) {
			System.debug(' OldMap.get(l.id).Account_name__c ---> ' + oldMap.get(l.id).Account_name__c);
			System.debug(' OldMap.get(l.id) ----> ' + oldMap.get(l.id));
			if (l.Account_name__c != oldMap.get(l.id).Account_name__c) {
				newAccountChanged.put(l.Account_name__c, l);
				oldAccountChanged.put(oldMap.get(l.id).Account_name__c, oldMap.get(l.id));
			}
		}
		List < Lead > accountChangedToSecret = new List < Lead > ();
		//if Account has changed verify that it was changed from non-secret to secret
		if (!newAccountChanged.isEmpty() && !oldAccountChanged.isEmpty()) {
			//get all new secret Account Ids
			Set < Id > newSecretAccountIds = getSecretAccountIds(newAccountChanged.keySet());
			//get all old secret Account Ids
			Set < Id > oldSecretAccountIds = getSecretAccountIds(oldAccountChanged.keySet());
			//add the Lead to accountChangedToSecret if the new Account is secret
			for (Id key: newAccountChanged.keySet()) {
				if (newSecretAccountIds.contains(key)) {
					accountChangedToSecret.add(newAccountChanged.get(key));
				}
			}
			//remove the Lead from accountChangedToSecret if the old Account was also secret
			for (Id Key: oldAccountChanged.keySet()) {
				if (oldSecretAccountIds.contains(key)) {
					Integer indexToRemove = accountChangedToSecret.indexOf(oldAccountChanged.get(key));
					if (indexToRemove != -1) {
						accountChangedToSecret.remove(indexToRemove);
					}
				}
			}
		}
		return accountChangedToSecret;
	}
	/**
	 * @description finds all the leads whose ownership has changed
	 * @author Marco Parisi | 12-05-2026
	 * @param newLeadList storing the trigger.new
	 * @param oldMap storing trigger.oldMap
	 * @return List<Lead> where the submitted partner lead OwnerId != CreatedById
	 **/
	//static Map <Id, Lead> ownerChanged_previousMap = new Map <Id, Lead>();
	public static List < Lead > ownerChanged(List < Lead > newLeadList, Map < Id, Lead > oldMap) {
		List < Lead > ownerChangedLeads = new List < Lead > (); 
		for (Lead l: newLeadList) {
			//if (l.OwnerId != oldMap?.get(l.id).OwnerId && !ownerChanged_previousMap.containsKey(l.Id)) {
			if(l.OwnerId != oldMap.get(l.id).OwnerId) {
				ownerChangedLeads.add(l);
			}
		}
		return ownerChangedLeads;
	}
	/**
	 * @description finds AccountIds where Secret_Account__c = true
	 * @author Lars Østergaard | 11-13-2020 
	 * @param accountIds set of Account Ids
	 * @return Set<Id> set of Account Ids where Secret_Account__c = true
	 **/
	private static Set < Id > getSecretAccountIds(Set < Id > accountIds) {
		List < Account > secretAccounts = new List < Account > ();
		secretAccounts = [SELECT Id
			FROM Account
			WHERE Id IN: accountIds AND Secret_Account__c = true
		];
		return (new Map < Id, Account > (secretAccounts)).keySet();
	}
	/**
	 * @description sets Secret_Lead__c = true for the List<Lead>
	 * @author Lars Østergaard | 11-16-2020 
	 * @param leads 
	 **/
	public static void setLeadsSecret(List < Lead > leads) {
		List < Lead > afterUpdateLeads = new List < Lead > ();
		for (Lead l: leads) {
			Lead afterUpdateLead = new Lead();
			afterUpdateLead.Id = l.Id;
			afterUpdateLead.Secret_Lead__c = true;
			afterUpdateLeads.add(afterUpdateLead);
		}
		try {
			UtilityController.updateSObjectRecords(afterUpdateLeads, 'Lead AfterTrigger setLeadsSecret', false);
		} catch (Exception e) {
			ProcessTransaction__c pt = UtilityController.createProcessTransactionRecord('LeadTriggerHelper', 'Method setLeadsSecret, exception: ' + e.getMessage(), 'Error', null);
			insert pt;
		}
	}
	/**
	 * @description finds Leads where the related Account has Secret_Account__c = true
	 * @author Lars Østergaard | 11-16-2020 
	 * @param Leads 
	 * @return List<Lead> 
	 **/
	public static List < Lead > leadsWithSecretAccounts(List < Lead > Leads) {
		Set < Id > accountIds = new Set < Id > ();
		for (Lead l: Leads) {
			accountIds.add(l.Account_name__c);
		}
		List < Lead > leadsWithSecretAccounts = new List < Lead > ();
		if (!accountIds.isEmpty()) {
			Set < Id > secretAccountIds = getSecretAccountIds(accountIds);
			for (Lead l: Leads) {
				if (secretAccountIds.contains(l.Account_name__c)) {
					leadsWithSecretAccounts.add(l);
				}
			}
		}
		return leadsWithSecretAccounts;
	}
	// Used for setting lead to secret when the linked account is secret
	// Future is used to fix the email activity issue. More details are in SFT-6758
	@future
	public static void setSecretLeadforSecretAccounts(Set < ID > leadIds) {
		List < Lead > secretAccountLeads = [SELECT Id, Account_name__r.Secret_Account__c, Secret_Lead__c FROM Lead where
			Account_name__c != null and Account_name__r.Secret_Account__c = true and Id in : leadIds
		];
		if (!secretAccountLeads.isEmpty()) {
			setLeadsSecret(secretAccountLeads);
			triggerAssignmentRules(secretAccountLeads);
		}
	}
	/*
	 *   Method    : setContactAccountInformationtoLeadRecords
	 *   Purpose   : Sets Contact/Account information to Lead during Manual Lead creation. 
	 *   @param newLeadList holds all new Lead list
	 */
	public static void setContactAccountInformationtoLeadRecords(List < Lead > newLeadList) {
		//Collect all Contact and Account IDs to query in bulk
		Set < Id > contactIds = new Set < Id > ();
		Set < Id > accountIds = new Set < Id > ();
		for (Lead leadObj: newLeadList) {
			if (leadObj.Contact__c != null) {
				contactIds.add(leadObj.Contact__c);
			}
			if (leadObj.Account_name__c != null) {
				accountIds.add(leadObj.Account_name__c);
			}
		}
		// Bulk Query: Get all required Contacts
		Map < Id, Contact > contactMap = new Map < Id, Contact > ();
		if (!contactIds.isEmpty()) {
			contactMap = UtilityController.getContactBasedOnIds(contactIds);
		}
		// Bulk Query: Get all required Accounts
		Map < Id, Account > accountMap = new Map < Id, Account > ();
		if (!accountIds.isEmpty()) {
			accountMap = UtilityController.getAccountBasedOnIds(accountIds);
		}
		// Assign values from Maps instead of querying inside the loop
		for (Lead leadObj: newLeadList) {
			if (leadObj.Contact__c != null && contactMap.containsKey(leadObj.Contact__c)) {
				Contact contact = contactMap.get(leadObj.Contact__c);
				leadObj.FirstName = contact.FirstName;
				leadObj.LastName = contact.LastName;
				leadObj.Email = contact.Email;
				leadObj.Phone = contact.Phone;
			}
			if (leadObj.Account_name__c != null && accountMap.containsKey(leadObj.Account_name__c)) {
				leadObj.Company = accountMap.get(leadObj.Account_name__c).Name;
			}
		}
	}
	/********************************************************************************************************************
	 * @description : Purpose of the method is to link newly created contacts to leads created by marketing cloud
	 * @param : Trigger.new leads
	 * @return : null
	 **********************************************************************************************************************/
	public static void linkNewContactAfterCreate(List < Lead > newLeadList) {
		Map < String, Contact > contactMap = new Map < String, Contact > ();
		Map < String, String > cvrEMailMap = new Map < String, String > ();
		List < Lead > updateLeadList = new List < Lead > ();
		for (Lead leadObj: newLeadList) {
			if (leadObj.Contact__c == null) {
				cvrEMailMap.put(leadObj.email, leadObj.Web_CVR__c);
				updateLeadList.add(leadObj);
			}
		}
		if (!cvrEMailMap.isEmpty()) {
			contactMap = ContactAccountFinderService.passLeads(updateLeadList);
		}
		if (!contactMap.isEmpty() && !updateLeadList.IsEmpty()) {
			for (Lead leadRec: updateLeadList) {
				String uniqueKey = LeadMappingService.getuniqueKey(leadRec.Web_CVR__c, leadRec.Email, leadRec.Web_Email__c);
				String orUniqueKey = null;
				if (uniqueKey.contains(',')) {
					List < String > keys = uniqueKey.split(',', 2); // Split into max 2 parts
					uniqueKey = keys[0].trim(); // Email value
					orUniqueKey = keys[1].trim(); // Web Email value
				}
				if (contactMap.containsKey(uniqueKey)) {
					leadRec.Contact__c = contactMap.get(uniqueKey).Id;
				} else if (contactMap.containsKey(orUniqueKey)) {
					leadRec.Contact__c = contactMap.get(orUniqueKey).Id;
				}
			}
		}
	}
}