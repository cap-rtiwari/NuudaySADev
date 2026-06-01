/***********************************************************************************************************************************
  * @description :  Helper Class of GenesysAccountServiceClass.
  * @author : Chaitali Mistry.
  * @date :May 2024.
**************************************************************************************************************************************/
public without sharing class GenesysAccServiceHelper {
  
    /**
    **********************************************************************************************************************************
		* @description Get input type from Request URI   
    	* @param req
   	    * @return String
        * @comment input parameter from Genesys
	************************************************************************************************************************************
    */
       public static String getType(RestRequest req){
       String pType = '';
       if(req.requestURI.contains('cvr')){
            pType = 'cvr';
        }
        if(req.requestURI.contains('accountPhone')){
            pType = 'accountPhone';
        }
        if(req.requestURI.contains('contactPhone')){
            pType = 'contactPhone';
        }
        return pType;
    }

    /**
    ***********************************************************************************************************************************
	* @description Fetch and provide AccountIds for given parameter requested in Genesys request
                   Takes input paramenters and return AccountIds of passed CVR, AccountPhone, ContactPhone    
    * @param pType
    * @param pValue
    * @return Set < Id >  
    * @comment Get Account from Input provided by Genesys
	************************************************************************************************************************************
    */
	public static Set < Id > getAccountIds(String pType, String pValue) {
		Set < Id > resultIds = new Set < Id > ();
		List < Account > accs = new List < Account > ();
		List < Contact > cons = new List < Contact > ();
		//Get Account details based on the input provided by Genesys
		if (pType == 'cvr') {
			accs = [SELECT Id,
				Segment_Level2__c FROM Account WHERE CVR__c =: pValue WITH SECURITY_ENFORCED
			];
		}
		if (pType == 'accountPhone') {
			accs = [SELECT Id,
				Segment_Level2__c FROM Account WHERE Phone =: pValue WITH SECURITY_ENFORCED
			];
		}
		if (pType == 'contactPhone') {
			cons = [SELECT AccountId from Contact where Phone =: pValue or MobilePhone =: pValue WITH SECURITY_ENFORCED];
			Set < Id > conAccIds = new Set < Id > ();
			for (Contact c: cons) {
				conAccIds.add(c.AccountId);
			}
			if (cons.size() != 0) {
				accs = [SELECT Id,
					Segment_Level2__c FROM Account WHERE Id =: conAccIds WITH SECURITY_ENFORCED
				];
			}
		}
        
        if(accs.size()!=0){
			resultIds = (new Map < Id, SObject > (accs)).keySet();
            }
            return resultIds;
    }
    
   /**
    ******************************************************************************************************************************************
	* @description For the Accounts passed return one of each related Lead, Opportunity, ACM (Latest One) which meets the below criteria
    * @param accountIds
    * @return Map < Id, Account >
    * @criteria Open Opportunities, Open Leads(Not Converted), Open ACM (Not Interested,Not able to process) owned by users having access to Genesys callcenter 
      and having Account Segment as 'B' or 'SEL'
    * @comment Only one record of each related object is returned, if it exist.
  	******************************************************************************************************************************************
    */
	public static Map < Id, Account > getAccountMap(Set<Id> accountIds){
        Id callCenterId = getCallCenterId();
        Set < Id > usrIds = getUserIds();
        Map < Id, Account > accsMap = new Map < Id, Account > ([SELECT Id,
            Segment_Level2__c,
            (Select Id, OwnerId, Owner.MID__c, LastModifiedDate, AccountId from Opportunities where isClosed = false AND Owner.CallCenterId =: CallCenterId AND Account.Segment_Level2__c IN('B', 'SEL') order by LastModifiedDate desc limit 1),
            (Select Id, LastModifiedDate, Account_name__c, OwnerId, TYPEOF Owner WHEN User THEN MID__c END from Leads__r 
                where Owner.Type = 'User' AND OwnerId = : usrIds
                AND Status NOT IN ('Not Interested','Not able to process','Converted','Unqualified')
                AND Account_name__r.Segment_Level2__c IN('B', 'SEL') order by LastModifiedDate desc limit 1),
            (Select Id, LastModifiedDate, Account__c, OwnerId, TYPEOF Owner WHEN User THEN MID__c END from AccountCampaigns__r 
                where Owner.Type = 'User' AND OwnerId = : usrIds
                AND RecordType.DeveloperName = 'Tele_Sales'
                AND Status__c NOT IN ('Not Interested','Not processed','Interested') AND Account__r.Segment_Level2__c IN('B', 'SEL') order by LastModifiedDate desc limit 1)
            from Account where Id =: accountIds WITH SECURITY_ENFORCED
        ]);       
        return accsMap;
    }
    
    
	/**
	***********************************************************************************************************************************
	* @description Fetch and provide most recent record details (Opportunity, Lead or ACM) for given Accounts.
                   Takes Map of account and related Lead, Opportunity, ACM each per Account retrived in getAccountMap() method
                   Returns Map of account and one most recently modified Lead, Opportunity, ACM
    * @param accMap
    * @return Map < Id, String >
    * @comment Find recent record with owner to assign call.
    ************************************************************************************************************************************
    */
	public static Map < Id, String > getMostRecentLastModified(Map < Id, Account > accMap) {
    	Map < Id, String > mostRecentRecordMap = new Map < Id, String > ();
		for (Id acc: accMap.keySet()) {
			GenesysWrapper.RecordInfo mostRecentRecordInfo = null;
			if (!accMap.get(acc).Opportunities.isEmpty()) {
				Opportunity oppo = accMap.get(acc).Opportunities[0];
				mostRecentRecordInfo = getOppDetails(oppo, mostRecentRecordInfo);
			}
			if (!accMap.get(acc).Leads__r.isEmpty()) {
				Lead ld = accMap.get(acc).Leads__r[0];
				mostRecentRecordInfo = getLeadDetails(ld, mostRecentRecordInfo);
			}
			if (!accMap.get(acc).AccountCampaigns__r.isEmpty()) {
				Account_Campaign_Member__c acm = accMap.get(acc).AccountCampaigns__r[0];
				mostRecentRecordInfo = getACMDetails(acm, mostRecentRecordInfo);
			}
			if (mostRecentRecordInfo != null) {
				if (mostRecentRecordInfo.accountId != null && mostRecentRecordInfo.ownMid != null) {
					mostRecentRecordMap.put(mostRecentRecordInfo.accountId, mostRecentRecordInfo.ownMid);
				}
			}
			System.debug(LoggingLevel.DEBUG, '##mostRecentRecordInfo' + mostRecentRecordInfo);
		}
		return mostRecentRecordMap;
	}


    /**
    ***********************************************************************************************************************************
	* @description Return AccountId, Opportunity Id, Opportunity Owner's MID, Opportunity's Last Modified Date
				   Takes Opportunity and mostRecentRecord information
 				   Return record information, for given opportunity find if it's last modified date is most recent by comparing with mostRecentRecord
    * @param opp
    * @param mostRecentRecord
    * @return GenesysWrapper.RecordInfo
    * @comment Opp details
    ************************************************************************************************************************************
    */
	public static GenesysWrapper.RecordInfo getOppDetails(Opportunity opp, GenesysWrapper.RecordInfo mostRecentRecord) {
    		DateTime oppDate = opp.LastModifiedDate;
		Id oppId = opp.Id;
		Id accId = opp.AccountId;
		String oppMid = opp.Owner.MID__c;
		if (mostRecentRecord == null || oppDate > mostRecentRecord.lastModifiedDate) {
			mostRecentRecord = new GenesysWrapper.RecordInfo(accId, oppMid, oppDate);
		}
		return mostRecentRecord;
	}


    /**
    **********************************************************************************************************************************
	* @description Return AccountId, Lead Id, Lead Owner's MID, Lead's Last Modified Date
	               Lead and mostRecentRecord information
                   Return record information, for given Lead find if it's last modified date is most recent by comparing with mostRecentRecord
    * @param ld 
    * @param mostRecentRecord
    * @return GenesysWrapper.RecordInfo 
    * @comment Lead details
    ***********************************************************************************************************************************
    */
	public static GenesysWrapper.RecordInfo getLeadDetails(Lead ld, GenesysWrapper.RecordInfo mostRecentRecord) {
		Id leadId = ld.Id;
		Id accId = ld.Account_name__c;
		String leadMid = String.ValueOf(ld.Owner.get('MID__c'));
		DateTime leadDate = ld.LastModifiedDate;
		Set < Id > users = getUserIds();           
		if (mostRecentRecord == null || leadDate > mostRecentRecord.lastModifiedDate) {
				mostRecentRecord = new GenesysWrapper.RecordInfo(accId, leadMid, leadDate);
				//System.debug(LoggingLevel.DEBUG, '#mostRecentLead ' + mostRecentRecord + '#leadId ' +leadId);
		}
		return mostRecentRecord;
	}


    /**
    **********************************************************************************************************************************
	* @description Return AccountId, ACM Id, ACM Owner's MID, ACM's Last Modified Date
                   Takes input as ACM and mostRecentRecord information
                   For given ACM find if it's last modified date is most recent by comparing with mostRecentRecord 
	* @param acm
    * @param mostRecentRecord
    * @return GenesysWrapper.RecordInfo
    * @comment Acm details
    ************************************************************************************************************************************
    */
	public static GenesysWrapper.RecordInfo getACMDetails(Account_Campaign_Member__c acm, GenesysWrapper.RecordInfo mostRecentRecord) {
		Id acmId = acm.Id;
		Id accId = acm.Account__c;
		String acmMid = String.ValueOf(acm.Owner.get('MID__c'));
		DateTime acmDate = acm.LastModifiedDate;
		Set < Id > users = getUserIds();
	    if (mostRecentRecord == null || acmDate > mostRecentRecord.lastModifiedDate) {
				mostRecentRecord = new GenesysWrapper.RecordInfo(accId, acmMid, acmDate);
				//System.debug(LoggingLevel.DEBUG, '#mostRecentACM ' + mostRecentRecord + '#acmId' +acmId);
		}
		return mostRecentRecord;
	}

	/**
	***********************************************************************************************************************************
	* @description Return list of active users assigned with Genesys Call Center.
    * @return Set < Id >
    * @comment Genesys User List
	************************************************************************************************************************************
    */
	public static Set < Id > getUserIds() {
		Id callCenterId = getCallCenterId();
		List < User > userList = new List < User > ([
			Select Id from User where CallCenterId =: callCenterId
			AND IsActive = true
		]);
		Set < Id > usrIds = (new Map < Id, SObject > (userList)).keySet();
		return usrIds;
	}

	 /**
	***********************************************************************************************************************************
	* @description Return list of active users assigned with Genesys Call Center
    * @return Genesys CallCenter Id
    * @comment Query
	************************************************************************************************************************************
    */
	public static Id getCallCenterId() {
   		Id callCenterId = [
			Select id from CallCenter where InternalName = 'PureCloudForSalesforceLightning'
			LIMIT 1
		][0]?.Id;
		return callCenterId;
	}

}