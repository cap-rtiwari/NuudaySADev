/**
* @File Name          : ContractTermsController.cls
* @Description        : 
* @Author             : Srinath Vallab,Uday
* @Group              : 
* @Last Modified By   : Srinath Vallab
* @Last Modified On   : 12/18/2019, 11:26:21 AM
* @Modification Log   : 
* Ver      Date        Author              Modification
* 1.0      12/2/2019   Srinath Vallab      Initial Version
* 2.0      12/6/2019   Srinath Vallab      SFT-1275
* 3.0      12/6/2019   Srinath Vallab      SFT-2462
**/
public class ContractTermsController {

    public static Boolean runOnce = true;

    public static void createContractTermInfoRecords(Map<Id, List<String>> contractProductsList) {
        // Create ContractTermInfo records
        Map<Id, List<ContractTermInfo__c>> contractTermInfoRecsList = new Map<Id, List<ContractTermInfo__c>>();
        List<ContractTermInfo__c> newContractTermInfoRec = new List<ContractTermInfo__c>();

        for (ContractTermInfo__c cti : [SELECT Id, Product_Group__c, Contract__c FROM ContractTermInfo__c WHERE Contract__c IN :contractProductsList.keySet()]) {
            if (!contractTermInfoRecsList.containsKey(cti.Contract__c)) {
                List<ContractTermInfo__c> ctilist = new List<ContractTermInfo__c>();
                ctilist.add(cti);
                contractTermInfoRecsList.put(cti.Contract__c, ctilist);
            }
            else {
                List<ContractTermInfo__c> ctilist = new List<ContractTermInfo__c>();
                ctilist = contractTermInfoRecsList.get(cti.Contract__c);
                ctilist.add(cti);
                contractTermInfoRecsList.put(cti.Contract__c, ctilist);
            }
        }

        for (Id contractId : contractProductsList.keySet()) {
            if (!contractTermInfoRecsList.containsKey(contractId)) {
                // Creating new ContractTermInfo record for each product selected.
                for (String productGroup : contractProductsList.get(contractId)) {
                    ContractTermInfo__c cti = new ContractTermInfo__c();
                    cti.Product_Group__c = productGroup;
                    cti.Contract__c = contractId;
                    newContractTermInfoRec.add(cti);
                }
            }
            else {
                newContractTermInfoRec.clear();
            }
        }

        if (!newContractTermInfoRec.isEmpty()) {
            insert newContractTermInfoRec;
        }
    }

    public static void createAccountContractTermInfoRecordsSKI(List<Opportunity> Opportunities) {
        List<String> OppyNumbers = new List<String>();
        Map<Id, Contract> ContractsMap = new Map<Id, Contract>();
        Map<Id, Opportunity> OpportunitiesMap = new Map<Id, Opportunity>();
        List<AccountContractTermInfo__c> actInforecs = new List<AccountContractTermInfo__c>();
        Map<Id, AccountContractTermInfo__c> MapactInforecs = new Map<Id, AccountContractTermInfo__c>();
        //Map<Id, list<Case>> MapofCases = new Map<Id, list<Case>>();
        //Map<Id, Finance_Sign_off__c> MapofFSOs = new Map<Id, Finance_Sign_off__c>();
        Map<Id, ContractTermInfo__c> MapofCTI = new Map<Id, ContractTermInfo__c>();

        List<ContractTermInfo__c> ctInforec = new List<ContractTermInfo__c>();
        //List<ContractTermInfo__c> updatingctInforec = new List<ContractTermInfo__c>();
        //List<Finance_Sign_off__c> SignOffList = new List<Finance_Sign_off__c>();

        Map<String, AccountContractTermInfo__c> AccountctInforecMapToInsert = new Map<String, AccountContractTermInfo__c>();
        //MAP<String, MAP<String, Integer>> CancellationTermMap = new MAP<String, MAP<String, Integer>>();
        //MAP<String, MAP<String, String>> CommitmentTermMap = new MAP<String, MAP<String, String>>();
        //MAP<String, MAP<String, Integer>> PaymentTermMap = new MAP<String, MAP<String, Integer>>();
        //MAP<String, MAP<String, Object>> customerCareTermMap = new MAP<String, MAP<String, Object>>();

        for (Opportunity opp : Opportunities) {
            OpportunitiesMap.put(opp.Id, opp);
            OppyNumbers.add(opp.Opportunity_Number__c);
        }

        //Get all the Active contracts associated to Opportunity  
        for (Contract c : [
                SELECT Id, Product_Groups__c, SourceOpportunity__c
                FROM Contract
                WHERE Status = 'Active' AND SourceOpportunity__c In :OppyNumbers
                Order by CreatedDate Desc
        ]) {
            ContractsMap.put(c.id, c);
        }
        //Get all the ContractTermInfos associated to Contracts
        for (ContractTermInfo__c cti : [
                Select id, Contract__c, Product_Group__c, Contract__r.AccountId, Commitment_Term__c, Cancellation_Term__c, Payment_Term__c, Other__c,
                        Immediate_Credit__c, RTILBA__c, Exemption_from_using_SE__c, Whitelisted_Customers__c, Wait_Listed__c, Exemption_for_specific_fees__c
                FROM ContractTermInfo__c
                WHERE Contract__c In :ContractsMap.keySet()
        ]) {
            ctInforec.add(cti);
            MapofCTI.put(cti.id, cti);
        }

        //Get all the AccountContractTermInfos associated to Contracts
        for (AccountContractTermInfo__c act : [
                SELECT id, Contract_term_info_Master_Detail__c
                FROM AccountContractTermInfo__c
                WHERE Contract_term_info_Master_Detail__r.Contract__c In :ContractsMap.keySet()
        ]) {
            actInforecs.add(act);
            MapactInforecs.put(act.Contract_term_info_Master_Detail__c, act);
        }

        Map<Id, set<Id>> OppIdVsContTermInfoIdsMap = new Map<Id, set<Id>>();
        for (Opportunity op : OpportunitiesMap.values()) {
            for (ContractTermInfo__c cti : MapofCTI.values()) {
                if (op.ContractId == cti.Contract__c) {
                    if (cti.Commitment_Term__c != null || cti.Cancellation_Term__c != null || cti.Payment_Term__c != null ||
                            cti.Immediate_Credit__c || cti.RTILBA__c || cti.Exemption_from_using_SE__c || cti.Whitelisted_Customers__c ||
                            cti.Wait_Listed__c || cti.Exemption_for_specific_fees__c || cti.Other__c) {
                        set<Id> tempCTIIdSet = new set<Id>();
                        if (OppIdVsContTermInfoIdsMap.containsKey(op.Id)) {
                            tempCTIIdSet = OppIdVsContTermInfoIdsMap.get(op.Id);
                        }
                        tempCTIIdSet.add(cti.Id);
                        OppIdVsContTermInfoIdsMap.put(op.Id, tempCTIIdSet);
                    }
                }
            }
        }

        if (actInforecs.isEmpty()) {
            //SFT-1395:Updated logic to insert Non standard terms to all associated accounts and parent account.   
            for (Opportunity op : [
                    SELECT Id, Associated_Account_Ids__c, accountid
                    FROM Opportunity
                    WHERE Id IN :OpportunitiesMap.keyset()
            ]) {
                set<String> accountIds = new set<String>();
                accountIds.add(op.accountId);
                if (op.Associated_Account_Ids__c != null && op.Associated_Account_Ids__c.trim() != '' && op.Associated_Account_Ids__c.contains(',')) {
                    accountIds.addAll(op.Associated_Account_Ids__c.trim().split(','));
                }
                else if (op.Associated_Account_Ids__c != null && op.Associated_Account_Ids__c.trim() != '') {
                    accountIds.add(op.Associated_Account_Ids__c);
                }

                for (String accountId : accountIds) {
                    if (OppIdVsContTermInfoIdsMap.containsKey(op.Id)) {
                        for (Id ctiId : OppIdVsContTermInfoIdsMap.get(op.Id)) {
                            AccountContractTermInfo__c acti = new AccountContractTermInfo__c();
                            acti.Contract_term_info_Master_Detail__c = ctiId;
                            acti.Account_Master_Detail__c = accountId;
                            //Usage of map will take care of any duplicates
                            AccountctInforecMapToInsert.put((String) ctiId + AccountId, acti);
                        }
                    }
                }
            }
            if (!AccountctInforecMapToInsert.isEmpty()) {
                Insert AccountctInforecMapToInsert.values();
            }
        }
    }

    //Purpose	:Called from Opportunity trigger. Updates contractTermInfo records
    public static void createAccountContractTermInfoRecordsAll(List<Opportunity> Opportunities) {

        List<String> OppyNumbers = new List<String>();
        Map<Id, Contract> ContractsMap = new Map<Id, Contract>();
        Map<Id, Opportunity> OpportunitiesMap = new Map<Id, Opportunity>();
        List<AccountContractTermInfo__c> actInforecs = new List<AccountContractTermInfo__c>();
        Map<Id, AccountContractTermInfo__c> MapactInforecs = new Map<Id, AccountContractTermInfo__c>();
        Map<Id, list<Case>> MapofCases = new Map<Id, list<Case>>();
        Map<Id, Finance_Sign_off__c> MapofFSOs = new Map<Id, Finance_Sign_off__c>();
        Map<Id, ContractTermInfo__c> MapofCTI = new Map<Id, ContractTermInfo__c>();

        List<ContractTermInfo__c> ctInforec = new List<ContractTermInfo__c>();
        List<ContractTermInfo__c> updatingctInforec = new List<ContractTermInfo__c>();
        List<Finance_Sign_off__c> SignOffList = new List<Finance_Sign_off__c>();

        MAP<String, AccountContractTermInfo__c> AccountctInforecMapToInsert = new MAP<String, AccountContractTermInfo__c>();
        MAP<String, MAP<String, Integer>> CancellationTermMap = new MAP<String, MAP<String, Integer>>();
        MAP<String, MAP<String, String>> CommitmentTermMap = new MAP<String, MAP<String, String>>();
        MAP<String, MAP<String, Integer>> PaymentTermMap = new MAP<String, MAP<String, Integer>>();
        MAP<String, MAP<String, Object>> customerCareTermMap = new MAP<String, MAP<String, Object>>();

        //creation of AccountContractTermInfo records only if there is an Active contracts
        Map<Id, set<Id>> OppIdVsContTermInfoIdsMap = new Map<Id, set<Id>>();
        Id Bid_Intelligence_Handling_RecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Bid_Intelligence_Handling').getRecordTypeId();
        Id SignOff_Customer_Care_RecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('SignOff_Customer_Care').getRecordTypeId();

        for (Opportunity opp : Opportunities) {
            OpportunitiesMap.put(opp.id, opp);
            OppyNumbers.add(opp.Opportunity_Number__c);
        }

        //Get all the Active contracts associated to Opportunity  
        for (Contract c : [
                SELECT Id, Product_Groups__c, SourceOpportunity__c
                FROM Contract
                WHERE Status = 'Active' AND SourceOpportunity__c In :OppyNumbers
                Order by CreatedDate Desc
        ]) {
            ContractsMap.put(c.id, c);
        }

        //Get all the Case(Closed) associated to Opportunity
        for (Case ca : [
                SELECT Id, RecordTypeId, Sign_off_acquired__c, Working_Area__c, Product_Area__c, Cancellation_Contract_Products__c, Commitment_term_approval__c, Commitment_Contract_Products__c, Cancellation_Term_approval__c, Cancellation_days__c, General_Salesforce_Terms_Update__c,
                        Commitment_days__c, Opportunity__c, Immediate_Credit__c, RTILBA__c, Exemption_from_using_SE__c, Whitelisted_Customers__c, Wait_Listed__c, Has_Other_Non_Standard_Terms__c, Exemption_for_specific_fees__c, Other_Non_Standard_Term__c, Customer_Care_Contract_Products__c
                FROM Case
                WHERE (RecordTypeId = :SignOff_Customer_Care_RecordtypeId OR RecordTypeId = :Bid_Intelligence_Handling_RecordtypeId)
                AND Status = 'Closed'
                AND Opportunity__c In :OpportunitiesMap.keySet()
                ORDER BY CreatedDate Desc
        ]) {
            list<Case> tempList = new list<Case>();
            if (MapofCases.containsKey(ca.Opportunity__c)) {
                tempList.addAll(MapofCases.get(ca.Opportunity__c));
            }
            tempList.add(ca);
            MapofCases.put(ca.Opportunity__c, tempList);
        }

        //Get all the FinancialSignOff(Approved) associated to Opportunity
        for (Finance_Sign_off__c fso : [
                SELECT Id, Product_Group__c, Payment_Term__c, Opportunity__c
                FROM Finance_Sign_off__c
                WHERE Status__c = 'Approved' AND Opportunity__c In :OpportunitiesMap.keySet()
                ORDER BY CreatedDate ASC
        ]) {
            SignOffList.add(fso);
            MapofFSOs.put(fso.Opportunity__c, fso);
        }

        //Get all the ContractTermInfos associated to Contracts 
        for (ContractTermInfo__c cti : [
                Select id, Contract__c, Product_Group__c, Contract__r.AccountId, Commitment_Term__c, Cancellation_Term__c, Payment_Term__c, Other__c,
                        Immediate_Credit__c, RTILBA__c, Exemption_from_using_SE__c, Whitelisted_Customers__c, Wait_Listed__c, Exemption_for_specific_fees__c
                FROM ContractTermInfo__c
                WHERE Contract__c In :ContractsMap.keySet()
        ]) {
            ctInforec.add(cti);
            MapofCTI.put(cti.id, cti);
        }

        //Get all the AccountContractTermInfos associated to Contracts
        for (AccountContractTermInfo__c act : [
                SELECT id, Contract_term_info_Master_Detail__c
                FROM AccountContractTermInfo__c
                WHERE Contract_term_info_Master_Detail__r.Contract__c In :ContractsMap.keySet()
        ]) {
            actInforecs.add(act);
            MapactInforecs.put(act.Contract_term_info_Master_Detail__c, act);
        }

        for (Opportunity op : OpportunitiesMap.values()) {
            if (MapofCases.containsKey(op.Id)) {
                Set<Id> executedCaseRecordTypes = new set<Id>();
                for (Case caseRec : MapofCases.get(op.Id)) {
                    //SFT-2462: Checking if logic is already executed for current case record type.
                    if (executedCaseRecordTypes.contains(caseRec.recordTypeId)) {
                        continue;
                    }
                    if (caseRec.recordTypeId == Bid_Intelligence_Handling_RecordtypeId &&
                            (caseRec.Cancellation_Contract_Products__c != NUll || caseRec.Commitment_Contract_Products__c != NUll) &&
                            caseRec.Working_Area__c != null && caseRec.Working_Area__c.equalsIgnoreCase('Pricing')) {
                        if (caseRec.Cancellation_Term_approval__c == 'Yes' && caseRec.General_Salesforce_Terms_Update__c == 'Yes' && caseRec.Cancellation_Contract_Products__c != NUll) {
                            for (String prodName : caseRec.Cancellation_Contract_Products__c.Split(';')) {
                                MAP<String, Integer> termMap = new MAP<String, Integer>();
                                termMap.put('CancellationTerm', Integer.valueOf(caseRec.Cancellation_days__c));
                                CancellationTermMap.put(prodName, termMap);
                            }
                        }

                        if (caseRec.Commitment_term_approval__c == 'Yes' && caseRec.General_Salesforce_Terms_Update__c == 'Yes' && caseRec.Commitment_Contract_Products__c != NUll) {
                            for (String prodName : caseRec.Commitment_Contract_Products__c.Split(';')) {
                                MAP<String, String> termMap = new MAP<String, String>();
                                termMap.put('CommitmentTerm', caseRec.Commitment_days__c);
                                CommitmentTermMap.put(prodName, termMap);
                            }
                        }

                        //SFT-2462: Adding current case record type to execute only once.
                        executedCaseRecordTypes.add(caseRec.recordTypeId);
                    }
                    else if (caseRec.recordTypeId == SignOff_Customer_Care_RecordtypeId) {
                        if (caseRec.Customer_Care_Contract_Products__c != null && caseRec.Customer_Care_Contract_Products__c != '' && (caseRec.Sign_off_acquired__c == 'Yes' || caseRec.Sign_off_acquired__c == 'Partly Approved') && caseRec.General_Salesforce_Terms_Update__c == 'Yes') {
                            for (String prodName : caseRec.Customer_Care_Contract_Products__c.Split(';')) {
                                MAP<String, Object> termMap = new MAP<String, Object>();
                                termMap.put('Immediate_Credit', caseRec.Immediate_Credit__c);
                                termMap.put('RTILBA', caseRec.RTILBA__c);
                                termMap.put('Exemption_from_using_SE', caseRec.Exemption_from_using_SE__c);
                                termMap.put('Whitelisted_Customers', caseRec.Whitelisted_Customers__c);
                                termMap.put('Wait_Listed', caseRec.Wait_Listed__c);
                                termMap.put('Exemption_for_specific_fees', caseRec.Exemption_for_specific_fees__c);
                                termMap.put('Has_Other_Non_Standard_Terms', caseRec.Has_Other_Non_Standard_Terms__c);
                                termMap.put('Other_Non_Standard_Term', caseRec.Other_Non_Standard_Term__c);
                                customerCareTermMap.put(prodName, termMap);
                            }
                        }
                        //SFT-2462: Adding current case record type to execute only once.
                        executedCaseRecordTypes.add(caseRec.recordTypeId);
                    }
                }
            }


            if (MapofFSOs.containsKey(op.Id) && MapofFSOs.get(op.Id).Product_Group__c != NULL) {
                for (String prodName : (MapofFSOs.get(op.Id).Product_Group__c).Split(';')) {
                    MAP<String, Integer> termMap = new MAP<String, Integer>();
                    termMap.put('PaymentTerm', Integer.valueOf(MapofFSOs.get(op.Id).Payment_Term__c));
                    PaymentTermMap.put(prodName, termMap);

                }
            }

            //SFT2377 if there is no Active Contract and there are terms available throw error

            if ((!PaymentTermMap.isEmpty() || !CommitmentTermMap.isEmpty() || !CancellationTermMap.isEmpty() || !customerCareTermMap.isEmpty()) && ContractsMap.isEmpty()) {
                OpportunitiesMap.get(op.Id).addError(System.Label.Contract_is_not_exist_for_Closing_Opportunity);
            }


            for (ContractTermInfo__c cti : MapofCTI.values()) {
                if (op.ContractId == cti.Contract__c) {
                    if (!CommitmentTermMap.isEmpty() && CommitmentTermMap.get(cti.Product_Group__c) != NULL) {
                        cti.Commitment_Term__c = CommitmentTermMap.get(cti.Product_Group__c).get('CommitmentTerm');
                    }
                    if (!CancellationTermMap.isEmpty() && CancellationTermMap.get(cti.Product_Group__c) != NULL) {
                        cti.Cancellation_Term__c = CancellationTermMap.get(cti.Product_Group__c).get('CancellationTerm');
                    }
                    if (!PaymentTermMap.isEmpty() && PaymentTermMap.get(cti.Product_Group__c) != NULL) {
                        cti.Payment_Term__c = PaymentTermMap.get(cti.Product_Group__c).get('PaymentTerm');
                    }
                    //Customer care sign off fields
                    if (!customerCareTermMap.isEmpty() && customerCareTermMap.get(cti.Product_Group__c) != NULL) {
                        cti.Immediate_Credit__c = Boolean.valueOf(customerCareTermMap.get(cti.Product_Group__c).get('Immediate_Credit'));
                        cti.RTILBA__c = Boolean.valueOf(customerCareTermMap.get(cti.Product_Group__c).get('RTILBA'));
                        cti.Exemption_from_using_SE__c = Boolean.valueOf(customerCareTermMap.get(cti.Product_Group__c).get('Exemption_from_using_SE'));
                        cti.Whitelisted_Customers__c = Boolean.valueOf(customerCareTermMap.get(cti.Product_Group__c).get('Whitelisted_Customers'));
                        cti.Wait_Listed__c = Boolean.valueOf(customerCareTermMap.get(cti.Product_Group__c).get('Wait_Listed'));
                        cti.Exemption_for_specific_fees__c = Boolean.valueOf(customerCareTermMap.get(cti.Product_Group__c).get('Exemption_for_specific_fees'));
                        cti.Other__c = Boolean.valueOf(customerCareTermMap.get(cti.Product_Group__c).get('Has_Other_Non_Standard_Terms'));
                        cti.Other_Non_Standard_Term__c = String.valueOf(customerCareTermMap.get(cti.Product_Group__c).get('Other_Non_Standard_Term'));
                    }

                    updatingctInforec.add(cti);
                    //SFT-1395: Creating Non Standard term only if atleast one of the below 3 field is not empty.

                    if (cti.Commitment_Term__c != null || cti.Cancellation_Term__c != null || cti.Payment_Term__c != null ||
                            cti.Immediate_Credit__c || cti.RTILBA__c || cti.Exemption_from_using_SE__c || cti.Whitelisted_Customers__c ||
                            cti.Wait_Listed__c || cti.Exemption_for_specific_fees__c || cti.Other__c) {
                        set<Id> tempCTIIdSet = new set<Id>();
                        if (OppIdVsContTermInfoIdsMap.containsKey(op.Id)) {
                            tempCTIIdSet = OppIdVsContTermInfoIdsMap.get(op.Id);
                        }
                        tempCTIIdSet.add(cti.Id);
                        OppIdVsContTermInfoIdsMap.put(op.Id, tempCTIIdSet);
                    }
                }
            }
        }

        if (!updatingctInforec.isEmpty()) {
            update updatingctInforec;
        }

        if (!updatingctInforec.isEmpty() && actInforecs.isEmpty()) {
            //SFT-1395:Updated logic to insert Non standard terms to all associated accounts and parent account.   
            for (Opportunity op : [
                    SELECT Id, Associated_Account_Ids__c, accountid
                    FROM Opportunity
                    WHERE Id IN :OpportunitiesMap.keyset()
            ]) {
                set<String> accountIds = new set<String>();
                accountIds.add(op.accountId);
                if (op.Associated_Account_Ids__c != null && op.Associated_Account_Ids__c.trim() != '' && op.Associated_Account_Ids__c.contains(',')) {
                    accountIds.addAll(op.Associated_Account_Ids__c.trim().split(','));
                }
                else if (op.Associated_Account_Ids__c != null && op.Associated_Account_Ids__c.trim() != '') {
                    accountIds.add(op.Associated_Account_Ids__c);
                }

                for (String accountId : accountIds) {
                    if (OppIdVsContTermInfoIdsMap.containsKey(op.Id)) {
                        for (Id ctiId : OppIdVsContTermInfoIdsMap.get(op.Id)) {
                            AccountContractTermInfo__c acti = new AccountContractTermInfo__c();
                            acti.Contract_term_info_Master_Detail__c = ctiId;
                            acti.Account_Master_Detail__c = accountId;
                            //Usage of map will take care of any duplicates
                            AccountctInforecMapToInsert.put((String) ctiId + AccountId, acti);
                        }
                    }
                }
            }

            if (!AccountctInforecMapToInsert.isEmpty()) {
                insert AccountctInforecMapToInsert.values();
            }
        }
    }

    public static void createSKIContractTermInfoRecords(Map<Id, Contract> SKIcontractsList, SET<Id> FrameworkAgreements) {

        //Map<Id, List<ContractTermInfo__c>> contractTermInfoRecsList = new Map<Id, List<ContractTermInfo__c>>();
        LIST<ContractTermInfo__c> CTIList = new LIST<ContractTermInfo__c>();

        for (ContractTermInfo__c cti : [SELECT Id, Cancellation_Term__c, Commitment_Term__c, Payment_Term__c, Product_Group__c, Contract__c FROM ContractTermInfo__c WHERE Contract__c IN :FrameworkAgreements]) {
            for (Contract con : SKIcontractsList.values()) {
                if (con.Framework_Agreement__c == cti.Contract__c) {
                    ContractTermInfo__c cloneCTI = cti.clone(false, false, false, false);
                    cloneCTI.Contract__c = con.Id;
                    CTIList.add(cloneCTI);
                }
            }
        }

        if (!CTIList.isEmpty()) {
            insert CTIList;
        }

    }
}