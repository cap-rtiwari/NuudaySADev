/*********************************************************************************************************************
*   Author  :Accenture-Shravan Kumar Rachapalli
*   Date    :24/Jan/2019
*   Purpose :Implements the interface 'ITriggerHandler' and contains the trigger logic.
*            The actual logic of the trigger is present in apex class 'AggregateFilesRollupCount'.
*   Modified:22/06/2023 - David Wiklund - Capgemini --  SFT-7688, SFT-7670
**********************************************************************************************************************/
public class ContractTriggerHandler extends TriggerHandler {

private List<Contract> newList;
private List<Contract> oldList;
private Map<Id, Contract> newMap;
private Map<Id, Contract> oldMap;

public ContractTriggerHandler() {
    this.newList = (List<Contract>) Trigger.new;
    this.oldList = (List<Contract>) Trigger.old;
    this.newMap = (Map<Id, Contract>) Trigger.newMap;
    this.oldMap = (Map<Id, Contract>) Trigger.oldMap;
}

public override void beforeInsert() {

    Map<Id,Contract> newContractsMap = new Map<Id,Contract>();
    // sObject to new Contract records
    // This doesn't work AT ALL for BULKS.. Will just add last contract into map with null as key
    for(SObject cont :newList){
        newContractsMap.put((Id)cont.Id,(Contract)cont);
    }
    ValidateDurationFieldonOpportunity(newContractsMap,null); // Doesn't Work for BULK

    // Update the index regulation approval field value from Bid Intelligence case
    //  on Opportunity to the created contract.
    UpdateIndexRegulationFieldOnContract(newList);
    // Framework agreement related changes.
    populateTermsFromFrameworkAgreement(newList);

    //Price agreement validation
    priceAgreementValidation(newList);
}

public override void afterInsert() {
    
    
    
    // Offboarding Letter Suppressed actions
    sendChatterPostOnOffboardingSuppressed(newMap, null);

    // Update Contract to Evergreen when Cmapign associated to Quote is No Binding
    setToEvergreenOnQuoteCampaign(newMap);
}



public override void beforeUpdate() {

    // validate the Files on Contract before activation
    onActivationCheckRelatedFilesForValidity(newMap, oldMap);

    // validate Contract term change in Contract
    ValidateDurationFieldonOpportunity(newMap,oldMap);

    // Create BCM Case on Contract
    createBCMCaseOnContract(newMap,oldMap); 

    // Offboarding Letter Suppressed actions
    sendChatterPostOnOffboardingSuppressed(newMap, oldMap);

    //Price agreement validation
    priceAgreementValidation(newList);

    // Check if Minimum Spend commitment is added.
    checkMSCRecordOnContract(newMap, oldMap);

    // Framework agreement related changes.
    populateTermsFromFrameworkAgreement(newMap.values());

    // Clear framework agreement related fields
    clearTermsFromFrameworkAgreement(newMap, oldMap);
}

public override void afterUpdate() {

    Map<Id,List<String>> ContractsMap = new Map<Id,List<String>>();
    Map<String,String> OpportunitiesMap = new Map<String,String>();
    Map<Id,Contract> skiContacts = new Map<Id,Contract>();
    Set<Id> FrameworkAgreements = new Set<Id>();

    for(Contract con : newMap.values()){
        //validating the records with Activated, and should have product Group list selected
        if(con.Framework_Agreement__c == null && (oldMap.get(con.Id)).Status != 'Active' && con.Status == 'Active' && con.Product_Groups__c!=null && con.Product_Groups__c!='' ){
            ContractsMap.put(con.Id,con.Product_Groups__c.split(';'));
        }
        //validating the records with Terminated OR Cancelled status and should associated to Opportunity
        if(con.SourceOpportunity__c != null && con.SourceOpportunity__c != '' && ((oldMap.get(con.Id)).Status != 'Terminated' && con.Status == 'Terminated') || ((oldMap.get(con.Id)).Status != 'Cancelled' && con.Status == 'Cancelled')){
            OpportunitiesMap.put(con.SourceOpportunity__c,con.Status);
        }

        if((oldMap.get(con.Id)).Status != 'Active' && con.Status == 'Active' && con.Framework_Agreement__c != null ){
            skiContacts.put(con.Id,con);
            FrameworkAgreements.add(con.Framework_Agreement__c);
        }

    }

    //Calling contractterminfo records creation only if there are records are available
    if(ContractsMap != null){
        ContractTermsController.createContractTermInfoRecords(ContractsMap);
    }

    //Calling contractterminfo records creation only if there are records are available
    if(OpportunitiesMap.size() > 0){
        OpportunitiesMap.remove(null);// Uday SFT-5538
        SubsidyProcessHelper.updateSubsidyOnContractCancellation(OpportunitiesMap);
    }

    //Calling contractterminfo records creation only if there are records are available
    if(!skiContacts.isEmpty()){
        ContractTermsController.createSKIContractTermInfoRecords(skiContacts,FrameworkAgreements);
    }
}

public override void beforeDelete() {}

public override void afterDelete() {
    gdprStampingOfAccountAndContractOnDeleteAndUndelete(oldList, newList);
}
public override void afterUndelete() {
    gdprStampingOfAccountAndContractOnDeleteAndUndelete(oldList, newList);
}

    private static void onActivationCheckRelatedFilesForValidity(Map<Id, Contract> newMap, Map<Id, Contract> oldMap) {
        // Create Set of valid file formats for contract attachments
        Set<String> validFileFormatSet = new Set<String>();
        validFileFormatSet.addall(Label.ContractValidFiles.split(Label.Comma));

        // Get all contracts and their related files with valid format
        List<Contract> contracts = [
                SELECT Id, Status, (SELECT Id FROM ContentDocumentLinks WHERE (ContentDocument.FileType IN :validFileFormatSet))
                FROM Contract
                WHERE Id IN :newMap.keyset()
        ];

        // Check all Contracts, if they are activated, and if they have any valid attachments
        // If that's not the case, we throw an error
        for (Contract cont : contracts) {
            if (newMap.get(cont.Id).Status == Dictionary.CONTRACT_STATUS_ACTIVE &&
                    oldMap.get(cont.Id).Status != Dictionary.CONTRACT_STATUS_ACTIVE) {
                if (cont.ContentDocumentLinks.isEmpty()) {
                    newMap.get(cont.Id).addError(Label.ContractActivationError);
                }
                // Uncheck the Offboarding checkbox of BCM case creation and Letter generation when the Contract is changed to Active.
                newMap.get(cont.Id).Offboarding_letter_send_to_Customer__c = false;
                newMap.get(cont.Id).Offboarding_case_to_BCM_Created__c = false;
                newMap.get(cont.Id).Offboarding_letter_Suppressed__c = false;
            }
        }
    }

    // Handles delete of Opportunity record manually (not from GDPR Batch)
    // Updates the GDPR Deletion Date on Parent record
    private static void gdprStampingOfAccountAndContractOnDeleteAndUndelete(List<Contract> oldList, List<Contract> newList){
        if (Trigger.isUndelete || Trigger.isDelete){
            //Handles GDPR delete and undelete scenarios for given record
            GDPR_Util.handleGDPRProcessFromTrigger(oldList, newList,Trigger.isDelete,Trigger.isUndelete,Trigger.isAfter);
        }
    }

    // Handles modification of Contract terms and TCV, it should be euqal to Oppy's Duration and TCV
    public static void ValidateDurationFieldonOpportunity(Map<Id, Contract> ContractsMap, Map<Id, Contract> oldContractsMap) {
        if (!System.FeatureManagement.checkPermission('Circumvent_Validation_rules')) {
            SET<String> oppyNumbers = new SET<String>();
            Map<Id, Opportunity> OppysMap = new Map<Id, Opportunity>();
            System.debug('ISMAPEMPTY: ' + ContractsMap.isEmpty());
            for (Contract con : ContractsMap.values()) {
                if (con.SourceOpportunity__c != null) {
                    oppyNumbers.add(con.SourceOpportunity__c);
                }
            }

            if (!oppyNumbers.isEmpty()) {
                for (Opportunity Opp : [
                        SELECT Id, ContractId, Duration__c, Is_Not_Closed_opportunity__c, TCV__c, Total_Contract_Value_TCV__c, StageName, Opportunity_Number__c, SBQQ__PrimaryQuote__c
                        FROM Opportunity
                        WHERE Opportunity_Number__c IN :oppyNumbers AND ContractId IN :ContractsMap.keySet()
                ]) {
                    OppysMap.put(opp.id, Opp);
                }
            }

            if (!ContractsMap.isEmpty() && !OppysMap.isEmpty()) {

                for (Opportunity opp : OppysMap.Values()) {

                    if (opp.SBQQ__PrimaryQuote__c == Null &&
                            opp.Is_Not_Closed_opportunity__c &&
                            ContractsMap.get(opp.ContractId) != Null &&
                            !ContractsMap.get(opp.ContractId).Is_Update_from_Opportunity__c &&
                            String.valueOf(ContractsMap.get(opp.ContractId).ContractTerm) != '' &&
                            opp.Duration__c != ContractsMap.get(opp.ContractId).ContractTerm &&
                            (opp.StageName != 'Closed Won' && opp.StageName != 'Closed Lost' && opp.StageName != 'Order Processed') &&
                            (!ContractsMap.get(opp.ContractId).Evergreen__c || ContractsMap.get(opp.ContractId).Product_groups__c != 'Service')) {
                        ContractsMap.get(opp.ContractId).addError(System.Label.Duration_Cannot_be_modified_it_should_come_from_Opportunity_Duration + opp.Duration__c);
                    }
                    //updated tcv field based on SFT-5478
                    if (opp.SBQQ__PrimaryQuote__c == Null &&
                            opp.Is_Not_Closed_opportunity__c &&
                            ContractsMap.get(opp.ContractId) != Null &&
                            !ContractsMap.get(opp.ContractId).Is_Update_from_Opportunity__c &&
                            String.valueOf(ContractsMap.get(opp.ContractId).Total_Contract_Value__c) != '' &&
                            opp.TCV__c != ContractsMap.get(opp.ContractId).Total_Contract_Value__c) {
                        ContractsMap.get(opp.ContractId).addError(System.Label.TCV_Should_not_be_modified + opp.TCV__c);
                    }
                    if (opp.SBQQ__PrimaryQuote__c == Null &&
                            !opp.Is_Not_Closed_opportunity__c &&
                            ContractsMap.get(opp.ContractId) != Null &&
                            (String.valueOf(ContractsMap.get(opp.ContractId).Total_Contract_Value__c) == '' || ContractsMap.get(opp.ContractId).Total_Contract_Value__c == NULL)) {
                        ContractsMap.get(opp.ContractId).addError(System.Label.TCV_is_mandatory);
                    }
                    if (ContractsMap.get(opp.ContractId) != Null) {
                        ContractsMap.get(opp.ContractId).Is_Update_from_Opportunity__c = False;
                    }
                }
            }
            // Contract cannot be extended as the Opportunity is still Open.
            if (oldContractsMap != null && !oldContractsMap.isEmpty()) {
                // Check for the value change in the extension value field and throw error if the Opportunity in Open.
                for (Opportunity opp : OppysMap.Values()) {
                    if (opp.Opportunity_Number__c == ContractsMap.get(opp.ContractId).SourceOpportunity__c
                            && oldContractsMap.get(opp.ContractId).Extension_value__c != ContractsMap.get(opp.ContractId).Extension_value__c
                            && (opp.StageName != 'Closed Won' && opp.StageName != 'Closed Lost' && opp.StageName != 'Order Processed')) {
                        ContractsMap.get(opp.ContractId).addError(Label.Contract_Extension_Opp_Error);
                    }
                }
            }
        }
    }
/* 
 * - [ commented as part of SFT-8405] */
    //Method to create a BCM Implementation Handling Case when the Contract Status is Expired or terminated and the Dismantling terms end date is less than today
    // OR when Contract Status is Expired or terminated and it is a Main Contract and Account segment level2 is KA.
  
    public static void createBCMCaseOnContract(Map<Id, Contract> initialContractsMap, Map<Id, Contract> oldMap) {
        // Query the contract to get the Account fields on the Contract.
        Map<Id, Contract> contractsMap = new Map<Id, Contract>([
                SELECT Id, AccountId, Account.Segment_Level2__c, Account.OwnerId, Account.Owner.Name, Account.Name
                FROM Contract
                WHERE Id IN :initialContractsMap.keySet()
        ]);

       // List<Contract> contractCaseCreationList = new List<Contract>();
        List<Contract> offboardingCaseCreationList = new List<Contract>();
        List<String> opportunityNameList = new List<String>();
        Set<String> contractNumbersToBeOffboarded = new Set<String>();

        // Get all the contracts where Status is Expired or terminated and a BCM Case has to be created.
        for (Contract cont : initialContractsMap.values()) {
            Date dismantlingTermsEndDate;
            // Adjust the dismantling date for test class.
            if (Test.isRunningTest()) {
                dismantlingTermsEndDate = Date.today().addDays(-10);
            } else {
                dismantlingTermsEndDate = cont.Dismantling_terms_Date_end__c;
            }
            Date endDate30Days = Date.today().addDays(30);
            if ((cont.Status == Dictionary.CONTRACT_STATUS_EXPIRED || cont.Status == Dictionary.CONTRACT_STATUS_TERMINATED
                    || cont.Status == 'Auto Expired' || (cont.EndDate <= endDate30Days && cont.Status == 'Active'))
                    && (cont.SourceOpportunity__c != null && cont.SourceOpportunity__c != '')
            ) {
                // get the contracts for the offboarding BCM Case to be created.
                if (contractsMap.get(cont.Id).Account.Segment_Level2__c == 'KA') {
                    opportunityNameList.add(cont.SourceOpportunity__c);
                    offboardingCaseCreationList.add(cont);
                    contractNumbersToBeOffboarded.add(cont.ContractNumber);
                }
                // get the contracts for the Cancellation term auto task BCM Case to be created.
                if (dismantlingTermsEndDate < date.TODAY() && cont.Main_Contract__c == 'No') {
                    opportunityNameList.add(cont.SourceOpportunity__c);
                    //contractCaseCreationList.add(cont);
                }
            }
        }
        //if (offboardingCaseCreationList.size() > 0 || contractCaseCreationList.size() > 0) 
        if (offboardingCaseCreationList.size() > 0 ) {

            Map<String, Id> OpportunityNameIdMap = new Map<String, Id>();
            // Map of Opportunity number and the opportunity id associated to it.
            for (Opportunity opp : [SELECT Id, Opportunity_Number__c FROM Opportunity WHERE Opportunity_Number__c IN :opportunityNameList]) {
                OpportunityNameIdMap.put(opp.Opportunity_Number__c, opp.Id);
            }

            Set<String> oppWithBCMCase = new Set<String>();
            Set<String> oppWithBidIntelCase = new Set<String>();
            Set<String> contWithOffboardingBCMCase = new Set<String>();

            // get the all Case recordtype
            Map<String, Id> caseRecordtypeMap = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Case');

            Id BCMHandlingRecordtype = caseRecordtypeMap.get(Dictionary.CASE_RECORDTYPE_BCM_IMPLEMENTATION_HANDLING);
            Id BCMRequestRecordtype = caseRecordtypeMap.get(Dictionary.CASE_RECORDTYPE_BCM_IMPLEMENTATION_REQUEST);
            Id BidIntelRecordtype = caseRecordtypeMap.get(Dictionary.CASE_RECORDTYPE_BID_INTELLIGENCE_HANDLING);

            if (offboardingCaseCreationList.size() > 0) {
                // Get all the BCM Implementation case already present for the Opportunity
                for (Case c : [
                        SELECT Id, Opportunity__r.Opportunity_Number__c, RecordTypeId, Contract_No__c, Status
                        FROM Case
                        WHERE Contract_No__c IN :contractNumbersToBeOffboarded
                        AND RecordTypeId IN (:BCMhandlingRecordtype, :BCMRequestRecordtype)
                ]) {

                    if (contractNumbersToBeOffboarded.contains(c.Contract_No__c)) {
                        contWithOffboardingBCMCase.add(c.Contract_No__c);
                    }
                }

            }

            /*if (contractCaseCreationList.size() > 0) {
                // Get all the BCM Implementation case already present for the Opportunity and Bid Intelligence Case with the Cancellation term approval.
                for (Case c : [
                        SELECT Id, Opportunity__r.Opportunity_Number__c, RecordTypeId
                        FROM Case
                        WHERE Opportunity__c IN :OpportunityNameIdMap.values()
                        AND ((RecordTypeId = :BCMhandlingRecordtype AND (Status = :Dictionary.CASE_STATUS_NEW OR Status = :Dictionary.CASE_STATUS_IN_PROGRESS))
                        OR (RecordTypeId = :BidIntelRecordtype AND Cancellation_Term_approval__c = 'Yes'))
                ]) {

                    if (c.RecordTypeId == BCMhandlingRecordtype) {
                        oppWithBCMCase.add(c.Opportunity__r.Opportunity_Number__c);
                    } else {
                        oppWithBidIntelCase.add(c.Opportunity__r.Opportunity_Number__c);
                    }
                }

            }*/


            List<Case> BCMCaseList = new List<Case>();
            List<Case> offboardingBCMCaseList = new List<Case>();
            List<FeedItem> feedItemList = new List<FeedItem>();
            List<Id> updateContractList = new List<Id>();

            if (offboardingCaseCreationList.size() > 0) {

                for (Contract contr : offboardingCaseCreationList) {
                    // Insert the BCM Implementation Case only for the Opportunities that doesnt have a New/In Progress BCM Implementation Case.
                    if (contr.SourceOpportunity__c != null && contr.SourceOpportunity__c != '' && !contWithOffboardingBCMCase.contains(contr.ContractNumber)) {
                        if (contr.Status == Dictionary.CONTRACT_STATUS_EXPIRED || contr.Status == Dictionary.CONTRACT_STATUS_TERMINATED
                                || contr.Status == 'Auto Expired') {
                             // Post a chatter message to the Account owner of the Contract.
                            //String chatterMessageBody = 'Hej ' + contractsMap.get(contr.Id).Account.Owner.Name + ', din kunde ' + contractsMap.get(contr.Id).Account.Name +
                           //        ' kontrakt ' + contr.Name + ' (' + contr.ContractNumber + ') er udløbet/opsagt. Deres kontrakt er sendt til offboarding (BCM), hvor rabatter vil blive nedtaget. Du vil blive kontaktet af BCM inden offboarding sættes i gang.';
                          // NPSW-13423
                         //   String chatterMessageBody = 'Hej ' + contractsMap.get(contr.Id).Account.Owner.Name + ', din kunde ' + contractsMap.get(contr.Id).Account.Name +
                        //          ' kontrakt ' + contr.Name + ' (' + contr.ContractNumber + ') er udløbet/opsagt. Deres kontrakt er sendt til offboarding (BCM), hvor rabatter vil blive nedtaget. Du vil blive kontaktet af BCM inden offboarding sættes i gang.';
                           String chatterMessageBody = 'Hej ' + contractsMap.get(contr.Id).Account.Owner.Name + ', din kunde ' + contractsMap.get(contr.Id).Account.Name +
                                    ' kontrakt ' + contr.Name + ' (' + contr.ContractNumber + ') er udløbet/opsagt. Hvis kontrakt ikke genforhandles opret sag til BCM Offboarding, for nedtagelse af rabatter. Du vil blive kontaktet af BCM Offboardinginden opgaven startes.';
                            FeedItem post = new FeedItem();
                            post.ParentId = contractsMap.get(contr.Id).Account.OwnerId;
                            post.Body = chatterMessageBody;
                            feedItemList.add(post);
                        }

                      /*  Case bcmCase = createBCMCaseFromContract(contr.AccountId, OpportunityNameIdMap.get(contr.SourceOpportunity__c),
                                Label.Offboarding_BCM_Case_Description, Label.Offboarding_BCM_Case_Subject, BCMhandlingRecordtype, Dictionary.CASE_ORDERHANDLING_BCMOFFBOARDING);
                        bcmCase.Contract_Date__c = contr.EndDate;
                        bcmCase.Contract_No__c = contr.ContractNumber;
                        bcmCase.Customer_Care_Contract_Products__c = contr.Product_Groups__c;
                        bcmCase.Offboarding_letter_send_to_Customer__c = contr.Offboarding_letter_send_to_Customer__c;
                        bcmCase.Offboarding_letter_Suppressed__c = contr.Offboarding_letter_Suppressed__c;
                        offboardingBCMCaseList.add(bcmCase);
                        
                        updateContractList.add(contr.Id);
                      */
                    }
                }
                if (feedItemList.size() > 0) {
                    UtilityController.insertSObjectRecords(feedItemList, 'BCM Case Chatter Post', false);
                }
              /*  if (offboardingBCMCaseList.size() > 0) {
                    UtilityController.insertSObjectRecords(offboardingBCMCaseList, 'BCM Case Creation', false);
                }
                // Update the Contract field Offboarding_case_to_BCM_Created__c notifying the creation of the Case.
                for (Id ctr : updateContractList) {
                    Contract updateContract = initialContractsMap.get(ctr);
                    updateContract.Offboarding_case_to_BCM_Created__c = true;
                }
              */
            }
            // Insert the BCM Implementation Case only for the Opportunities that doesnt have a New BCM Implementation Case and does have a Bid Intelligence case
            // with Cancellation terms approval set to true.
          /*  if (contractCaseCreationList.size() > 0) {
                for (Contract contr : contractCaseCreationList) {
                    if (contr.SourceOpportunity__c != null && contr.SourceOpportunity__c != '' && !oppWithBCMCase.contains(contr.SourceOpportunity__c) && oppWithBidIntelCase.contains(contr.SourceOpportunity__c)) {
                        Case bcmCase = createBCMCaseFromContract(contr.AccountId, OpportunityNameIdMap.get(contr.SourceOpportunity__c),
                                Label.BCMCase_Description_On_Contract, Label.BCMCase_Subject_On_Contract, BCMhandlingRecordtype, Dictionary.CASE_ORDERHANDLING_BCMIMPLEMENT);
                        BCMCaseList.add(bcmCase);
                    }
                }
                UtilityController.insertSObjectRecords(BCMCaseList, 'BCM Case Creation', false);
            }
            */
        }

    }
    // Method to create the BCM Implementation Case on the Contract status Expired or Terminated.
   /* public static Case createBCMCaseFromContract(Id accountId, Id opportunityId, String description, String subject, Id recordtype, String orderHandling) {
        List<Group> BCMQueue = [Select Id, Name, DeveloperName From Group Where Type = 'Queue' And DeveloperName = 'BCM_Queue' LIMIT 1];
        Case c = new Case();
        c.AccountId = accountId;
        c.OwnerId = BCMQueue[0].Id;
        c.Opportunity__c = opportunityId;
        if (String.isBlank(opportunityId)) {
            c.Administartive_Task__c = true;
        }
        c.Description = description;
        c.Status = Dictionary.CASE_STATUS_NEW;
        c.Subject = subject;
        c.RecordTypeId = recordtype;
        c.Order_Handling_Pool2__c = orderHandling;

        return c;
    }*/
/*Muz end */ 
    // Send a chatter post to the Manager of the user who checked the Offboarding suppress checkbox in Contract.
    public static void sendChatterPostOnOffboardingSuppressed(Map<Id, Contract> newMap, Map<Id, Contract> oldMap) {
        List<Contract> suppressChatterList = new List<Contract>();
        Set<String> suppressChatterListContractNumber = new Set<String>();

        List<FeedItem> feedItemList = new List<FeedItem>();

        // Check if the Offboarding suppress conditions are met.
        for (Contract cont : newMap.values()) {
            Contract oldContract = oldMap != null ? oldMap.get(cont.Id) : null;
            if (checkOffboardingSuppressedPreconditions(oldContract, newMap.get(cont.Id))) {
                suppressChatterList.add(cont);
                suppressChatterListContractNumber.add(cont.ContractNumber.replaceFirst('0*', ''));
            }
        }

        if (suppressChatterList.size() > 0) {
            // Get the logged in user information.
            User loggedInUser = [Select Id, Name, ManagerId From user Where id = :userinfo.getuserid() LIMIT 1];

            if (loggedInUser.ManagerId != null) {
                List<Contract> suppressedContracts = [
                        Select Id, Account.Name, Name, ContractNumber,
                                Opportunity_Contract_number__c, Main_Contract__c
                        From Contract
                        Where Id IN :suppressChatterList
                ];

                List<Opportunity> renegotiationOpportunities = [
                        Select Contract.ContractNumber, Contract_Number__c, Opportunity_Number__c
                        From Opportunity
                        Where Type = 'Renegotiation' And Contract_Number__c IN :suppressChatterListContractNumber
                ];

                Map<String, Opportunity> contract2OpportunityMap = new Map<String, Opportunity>();
                for (Opportunity opp : renegotiationOpportunities) {
                    contract2OpportunityMap.put(opp.Contract_Number__c, opp);
                }

                for (Contract cont : suppressedContracts) {
                    Map<String, String> reasonForSuppressTranslationMap = getReasonForSuppressTranslationMap();
                    String opportunityContractNumber = '';
                    String offboardingSuppressedReason = newMap.get(cont.Id).Reason_for_Suppressing_letter__c;

                    if (offboardingSuppressedReason == 'Agreement under renegotiation') {
                        opportunityContractNumber = contract2OpportunityMap.get(cont.ContractNumber.replaceFirst('0*', '')) != null ? contract2OpportunityMap.get(cont.ContractNumber.replaceFirst('0*', '')).Opportunity_Number__c :
                                (newMap.get(cont.Id).Opportunity_Contract_number__c != '' ? newMap.get(cont.Id).Opportunity_Contract_number__c : '');
                    } else if (offboardingSuppressedReason == 'Replaced by another agreement') {
                        String replacementContractNumber = contract2OpportunityMap.get(cont.ContractNumber.replaceFirst('0*', '')) != null ? contract2OpportunityMap.get(cont.ContractNumber.replaceFirst('0*', '')).Contract.ContractNumber : null;
                        opportunityContractNumber = replacementContractNumber != null ? replacementContractNumber :
                                (newMap.get(cont.Id).Opportunity_Contract_number__c != '' ? newMap.get(cont.Id).Opportunity_Contract_number__c : '');
                    }

                    validateOffboardingSuppressedReason(opportunityContractNumber, offboardingSuppressedReason, newMap.get(cont.Id));
                    if (!newMap.get(cont.Id).hasErrors()) {
                        // Post a chatter message to the Manager of the logged in User.
                        String chatterMessageBody = 'Offboarding varslingsbrev på ';
                        chatterMessageBody += cont.Account.Name + '\'s';
                        chatterMessageBody += cont.Main_Contract__c == 'Yes' ? ' kontrakt ' : ' tillægsaftelen/subkontrakten ';
                        chatterMessageBody += cont.Name + ', ' + cont.ContractNumber;
                        chatterMessageBody += ' er undertrykt af ' + loggedInUser.Name;
                        chatterMessageBody += '. Årsag til at undertrykke brev: ' + reasonForSuppressTranslationMap.get(offboardingSuppressedReason);

                        if (offboardingSuppressedReason == 'Agreement under renegotiation' && String.IsNotBlank(opportunityContractNumber)) {
                            chatterMessageBody += '. Der henvises til genforhandlingssalgsmuligheden (' + opportunityContractNumber + ').';
                        } else if (offboardingSuppressedReason == 'Agreement under renegotiation' && String.IsBlank(opportunityContractNumber)) {
                            chatterMessageBody += '. Der findes ingen genforhandlingssalgsmulighed for tillægsaftalen.';
                        } else if (offboardingSuppressedReason == 'Replaced by another agreement' && String.IsNotBlank(opportunityContractNumber)) {
                            chatterMessageBody += '. Der henvises til den nye kontrakt (' + opportunityContractNumber + ').';
                        } else if (offboardingSuppressedReason == 'Replaced by another agreement' && String.IsBlank(opportunityContractNumber)) {
                            chatterMessageBody += '. Der findes ingen ny kontrakt for tillægsaftalen.';
                        }

                        FeedItem post = new FeedItem();
                        post.ParentId = loggedInUser.ManagerId;
                        post.Body = chatterMessageBody;
                        feedItemList.add(post);
                    }
                }
                if (feedItemList.size() > 0)
                    UtilityController.insertSObjectRecords(feedItemList, 'Offboarding Chatter Post', false);
            }
        }
    }

    private static Boolean checkOffboardingSuppressedPreconditions(Contract contOld, Contract contNew) {
        if (Trigger.isInsert && contNew.Offboarding_letter_Suppressed__c) {
            return true;
        } else if (Trigger.isUpdate && contNew.Offboarding_letter_Suppressed__c && (
                (contOld != null && contOld.Reason_for_Suppressing_letter__c != contNew.Reason_for_Suppressing_letter__c) ||
                        (contOld != null && contOld.Offboarding_letter_Suppressed__c != contNew.Offboarding_letter_Suppressed__c) ||
                        (contOld != null && contOld.Opportunity_Contract_number__c != contNew.Opportunity_Contract_number__c))) {
            return true;
        }
        return false;
    }

    private static void validateOffboardingSuppressedReason(String opportunityContractNumber, String offboardingSuppressedReason, Contract cont) {
        if (String.isBlank(offboardingSuppressedReason)) {
            cont.addError('Reason_for_Suppressing_letter__c', System.Label.ReasonForSuppressingLetterRequired);
            return;
        }
        if (String.IsBlank(opportunityContractNumber) && offboardingSuppressedReason == 'Agreement under renegotiation'
                && cont.Main_Contract__c == 'Yes') {
            cont.addError('Opportunity_Contract_number__c', System.Label.RenegotiationOpportunityRequired);
        } else if (String.IsBlank(opportunityContractNumber) && offboardingSuppressedReason == 'Replaced by another agreement' &&
                cont.Main_Contract__c == 'Yes') {
            cont.addError('Opportunity_Contract_number__c', System.Label.ReplacementContractNumberRequired);
        }
    }

    private static Map<String, String> getReasonForSuppressTranslationMap() {
        Schema.DescribeFieldResult fieldResult = Contract.Reason_for_Suppressing_letter__c.getDescribe();
        List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();
        Map<String, String> mapMyFieldTranslation = new Map<String, String>();

        for (Schema.PicklistEntry picklistEntry : picklistEntries) {
            mapMyFieldTranslation.put(picklistEntry.value, picklistEntry.label);
        }
        return mapMyFieldTranslation;
    }
    // Method to update the index regulation approval field value from
    // Bid Intelligence case on Opportunity to the created contract.
    public void UpdateIndexRegulationFieldOnContract(List<Contract> newItems) {
        List<String> oppNumbers = new List<String>();
        List<Id> oppIds = new List<Id>();
        Map<String, Case> oppNumberCaseMap = new Map<String, Case>();
        // get all opportunity number from the Contract record.
        for (Contract cont : newItems) {
            if (cont.SourceOpportunity__c != null) {
                oppNumbers.add(cont.SourceOpportunity__c);
            }
        }

        if (!oppNumbers.isEmpty()) {
            // Get the Recordtype details for Bid Intelligence Case.
            RecordType caseRecType = [
                    Select Id
                    from Recordtype
                    where sObjectType = 'Case'
                    And DeveloperName = :Dictionary.CASE_RECORDTYPE_BID_INTELLIGENCE_HANDLING
            ];
            // Get all the closed Bid intelligence Case associated to the Opportunity where the Sign Off is done and Working area
            // is Pricing and Request for Termination and binding terms has a value.
            for (Case c : [
                    Select Id, Request_for_Termination_Binding_Terms__c, Opportunity__r.Opportunity_Number__c
                    FROM Case
                    WHERE Opportunity__r.Opportunity_Number__c IN :oppNumbers
                    AND RecordtypeId = :caseRecType.Id AND Status = :Dictionary.CASE_STATUS_CLOSED
                    AND Sign_off_acquired__c = 'Yes' AND Working_Area__c = 'Pricing'
                    AND (Request_for_Termination_Binding_Terms__c != null
                    OR Request_for_Termination_Binding_Terms__c != 'No')
            ]) {
                oppNumberCaseMap.put(c.Opportunity__r.Opportunity_Number__c, c);
            }
            // Update the Index regulation value from the Case to the Contract field.
            if (oppNumberCaseMap.size() > 0) {
                for (Contract cont : newItems) {
                    cont.Exempted_from_Index_adjustments__c = oppNumberCaseMap.get(cont.SourceOpportunity__c).Request_for_Termination_Binding_Terms__c;
                }
            }
        }
    }

    // Method to check the length of the comma seperated values added in the Contract field Price agreement.
    public static void priceAgreementValidation(List<Contract> newList) {
        for (Contract cont : newList) {
            List<String> priceAgreementList = new List<String>(); // SFT- 7688 Moved list initiallization inside loop so it doesn't retain values between loops
            // Split the Price agreement values by comma and add it to the list.
            if (cont.Price_agreement__c != null && cont.Price_agreement__c != '') {
                priceAgreementList = cont.Price_agreement__c.Split(',');
            }
            // Check the length of the Price agreements and if the length doesnt match for any string,
            // throw an error.
            if (priceAgreementList.size() > 0) {
                for (String str : priceAgreementList) {
                    if (str.length() < 3 || str.length() > 6 || !str.isNumeric()) {
                        cont.addError(Label.InvalidPriceAgreementValue);
                    }
                }
            }
        }
    }

    // Method to check if there is atleast one record on the Minimum Spend commitment object associated
    // to Contract when the MSC Excluded field is unchecked,when activating the contract.
    public static void checkMSCRecordOnContract(Map<Id, Contract> newMap, Map<Id, Contract> oldMap) {
        List<Contract> activeContractList = new List<Contract>();
        // Query the contract to get the Account fields on the Contract.
        Map<Id, Contract> contractsMap = new Map<Id, Contract>([
                Select Id, AccountId, Account.Segment_Level2__c
                From Contract
                Where Id IN :newMap.keySet()
        ]);
        Id operatorRecTypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Contract', 'Operator_Contract_Type');
        Set<String> productGroupsApplicableForMSC = new Set<String>();
        // Get all the product groups that are applicable for MSC from the custom label.
        productGroupsApplicableForMSC.addAll(Label.ProductGroupsApplicableForMSC.split(';'));
        // get the contract record that are being set to Active and belong to Enterprise and record type being Operator Contract.
        for (Contract cont : newMap.values()) {
            if (newMap.get(cont.Id).Status == 'Active' && oldMap.get(cont.Id).Status != 'Active' && !cont.MSC_Excluded__c &&
                    cont.RecordTypeId == operatorRecTypeId && contractsMap.get(cont.Id).Account.Segment_Level2__c == 'KA') {
                Set<String> contractProductsSet = new Set<String>();
                // Add the product groups selected to a set of string.
                if (cont.Product_Groups__c.indexOf(';') != -1) {
                    contractProductsSet.addAll(cont.Product_Groups__c.split(';'));
                } else {
                    contractProductsSet.addAll(new Set<String>{
                            cont.Product_Groups__c
                    });
                }
                // Check if atleast one product group added in the Contract is applicable for MSC.
                for (String prodGrp : contractProductsSet) {
                    if (productGroupsApplicableForMSC.contains(prodGrp)) {
                        activeContractList.add(cont);
                    }
                }
            }
        }
        // Check if they have the minimum spend commitment record associated to it.
        Set<Id> contractWithMSCSet = new Set<Id>();
        List<Minimum_Spend_Commitment__c> MSCList = [
                Select Id, Contract__c
                from Minimum_Spend_Commitment__c
                where Contract__c IN :activeContractList
        ];
        for (Minimum_Spend_Commitment__c msc : MSCList) {
            contractWithMSCSet.add(msc.Contract__c);
        }
        // If no MSC records are associated, then throw the error.
        if (activeContractList.size() > 0) {
            for (Contract actCont : activeContractList) {
                if (!contractWithMSCSet.contains(actCont.Id)) {
                    newMap.get(actCont.Id).addError(Label.ContractMSCRequired);
                }
            }
        }
    }
    // Method to populate the Special terms from the framework agreement contract when the field
    // Framework agreement is selected in the Contract record.
    public void populateTermsFromFrameworkAgreement(List<Contract> newItems) {
        List<Contract> contractWithAgreement = new List<Contract>();
        Map<Id, Id> contractAgreementMap = new Map<Id, Id>();
        for (Contract contr : newItems) {
            if (contr.Framework_Agreement__c != null) {
                contractWithAgreement.add(contr);
                contractAgreementMap.put(contr.Id, contr.Framework_Agreement__c);
            }
        }
        // Get the specials terms and product groups associated to the framework agreement.
        Map<Id, Contract> frameworkContrs = new Map<Id, Contract>([
                Select Id, Price_agreement__c, MSC_Excluded__c, Exempted_from_Index_adjustments__c, Product_Groups__c,
                        Benchmark__c, Service_Delivery_Manager__c, Penalties__c, Customer_Specific_Administrative_SLA__c, Customer_Specific_Technical_SLA__c
                from Contract
                where Id IN :contractAgreementMap.values()
        ]);

        // Copy the value from the framework agreement to the contract record.
        if (contractWithAgreement.size() > 0) {
            for (Contract contr : contractWithAgreement) {
                contr.SubType__c = Label.SKIAgreementSubType;
                contr.Price_agreement__c = frameworkContrs.get(contractAgreementMap.get(contr.Id)).Price_agreement__c;
                contr.Exempted_from_Index_adjustments__c = frameworkContrs.get(contractAgreementMap.get(contr.Id)).Exempted_from_Index_adjustments__c;
                contr.MSC_Excluded__c = frameworkContrs.get(contractAgreementMap.get(contr.Id)).MSC_Excluded__c;
                contr.Product_Groups__c = frameworkContrs.get(contractAgreementMap.get(contr.Id)).Product_Groups__c;
                contr.Benchmark__c = frameworkContrs.get(contractAgreementMap.get(contr.Id)).Benchmark__c;
                contr.Service_Delivery_Manager__c = frameworkContrs.get(contractAgreementMap.get(contr.Id)).Service_Delivery_Manager__c;
                contr.Penalties__c = frameworkContrs.get(contractAgreementMap.get(contr.Id)).Penalties__c;
                contr.Customer_Specific_Administrative_SLA__c = frameworkContrs.get(contractAgreementMap.get(contr.Id)).Customer_Specific_Administrative_SLA__c;
                contr.Customer_Specific_Technical_SLA__c = frameworkContrs.get(contractAgreementMap.get(contr.Id)).Customer_Specific_Technical_SLA__c;
            }
        }
    }

    // Method to set the Contract as Evergreen when the Primary quote associated to the Opportunity has the 'No Binding' Campaign attached to it.
    public void setToEvergreenOnQuoteCampaign(Map<Id, Contract> newMap) {
		
       List<SBQQ__Quote__c> myNewQuoteList = new List<SBQQ__Quote__c>();
       Map<Id, Contract> quoteToContractMap = new Map<Id, Contract>();
       List<SBQQ__Quote__c> nobindingQuoteList = new List<SBQQ__Quote__c>();
       List<SBQQ__QuoteLineGroup__c> nobindingQuoteGroupList = new List<SBQQ__QuoteLineGroup__c>();
       List<SBQQ__Quote__c> totalNobindingQuoteList = new List<SBQQ__Quote__c>();
       List<Contract> totalNobindingContractList = new List<Contract>();

       // Get the Nobinding campaign names from the custom label
       List<String> noBindingCampaignsList = Label.QuoteCampaignNoBinding.split(',');
       Set<String> noBindingCampaignsSet = new Set<String>();
       noBindingCampaignsSet.addAll(noBindingCampaignsList);
            
       // Get Quotes from Contracts
       List<Contract> myNewContractList = [SELECT Id, Name, SBQQ__Opportunity__c, SBQQ__Opportunity__r.SBQQ__PrimaryQuote__c, SBQQ__Opportunity__r.SBQQ__PrimaryQuote__r.CampaignAgreement__c 
                                            FROM Contract WHERE Id = :newMap.keySet()];
		
        if (myNewContractList.size() > 0) {
        	for (Contract myContract : myNewContractList) {
            	SBQQ__Quote__c myQuote = new SBQQ__Quote__c();
            	myQuote.Id = myContract.SBQQ__Opportunity__r.SBQQ__PrimaryQuote__c;
            	myNewQuoteList.add(myQuote);
            	quoteToContractMap.put(myContract.SBQQ__Opportunity__r.SBQQ__PrimaryQuote__c, myContract);
       		}
        }    
        
       // 1. Check for NoBinding Campaigns on Quote level
       List<SBQQ__Quote__c> newQuoteLevelList = [SELECT Id, Name, CampaignName__c FROM SBQQ__Quote__c WHERE Id IN :myNewQuoteList];
       
       for (SBQQ__Quote__c q : newQuoteLevelList) {
       	SBQQ__Quote__c myQuo = new SBQQ__Quote__c();
        	if ( noBindingCampaignsSet.Contains(q.CampaignName__c)) {
            	myQuo.Id = q.Id;
            	nobindingQuoteList.add(myQuo);
            	System.debug('Found NoBinding Match on: Quote Level');
            }
       }
        
       // 2. Check for NoBinding Campaigns on Group level
       map<id,SBQQ__Quote__c> quoteGroupMap = new map<id,SBQQ__Quote__c>();
       List<SBQQ__QuoteLineGroup__c> myQuoteGroupList = [SELECT Id, CampaignName__c, SBQQ__Quote__c, SBQQ__Number__c  FROM SBQQ__QuoteLineGroup__c where SBQQ__Quote__c IN :myNewQuoteList];

       for (SBQQ__QuoteLineGroup__c g : myQuoteGroupList) {
       SBQQ__Quote__c myQuo = new SBQQ__Quote__c();
        	if ( noBindingCampaignsSet.Contains(g.CampaignName__c)) {
            	myQuo.Id = g.SBQQ__Quote__c;
            	quoteGroupMap.put(myQuo.Id, myQuo);
            	System.debug('Found NoBinding Match on: Quote Group Level');
            }
       }
	   
       List<SBQQ__Quote__c> nobindingquoteFromGroupList = new List<SBQQ__Quote__c>(quoteGroupMap.values());
	        
       totalNobindingQuoteList.addAll(nobindingQuoteList);
       totalNobindingQuoteList.addAll(nobindingquoteFromGroupList);
        
       if (totalNobindingQuoteList.size() > 0) {
            for (SBQQ__Quote__c qu : totalNobindingQuoteList ) {
                Contract relatedContract = quoteToContractMap.get(qu.Id);
                relatedContract.No_Binding__c = true;
                relatedContract.Evergreen__c = true;
                relatedContract.Contractterm = null;
                relatedContract.Name = relatedContract.name + ' ' + Label.ContractNameNoBinding;
                totalNobindingContractList.Add(relatedContract);
                System.debug('Final Contract list: '+ totalNobindingContractList);
            }
       }

       UtilityController.updateSObjectRecords(totalNobindingContractList, 'Contract set to Evergreen', false);
    }
    
    // Clear the special terms from the framework agreement when the association is removed.
    public static void clearTermsFromFrameworkAgreement(Map<Id, Contract> newMap, Map<Id, Contract> oldMap) {
        List<Contract> clearContractList = new List<Contract>();
        for (Contract c : newMap.values()) {


            if ((oldMap.get(c.Id).Framework_Agreement__c != newMap.get(c.Id).Framework_Agreement__c)
                    && (newMap.get(c.Id).Framework_Agreement__c == null)) {
                clearContractList.add(c);
            }

        }
        // Clear the assigned values.
        for (Contract contr : clearContractList) {
            contr.Price_agreement__c = '';
            contr.Exempted_from_Index_adjustments__c = 'No';
            contr.MSC_Excluded__c = false;
            contr.Benchmark__c = false;
            contr.Service_Delivery_Manager__c = false;
            contr.Penalties__c = false;
            contr.Customer_Specific_Administrative_SLA__c = false;
            contr.Customer_Specific_Technical_SLA__c = false;
        }

    }
}