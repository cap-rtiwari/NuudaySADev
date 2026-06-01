/*********************************************************************************************************************
* Author    :  Mads Dupont Heidemann - Sales Fulfillment
* Date      :  12-12-2019
* Purpose   : Controller for relate accounts to a product agreement
********************************************************************************************************************/

public without sharing class AccountsAssociationController {

    @AuraEnabled
    public static List<accountListWrapper> fetchAccountWrapper(string recordId) {

        Id recId = (Id) recordId;
        List<accountListWrapper> lstaccountListWrapper = new List<accountListWrapper>();

        //SFT-1395:Reusing the AccountsAssociationcmp

        if (recId.getsobjecttype().getDescribe().getName().equalsIgnoreCase('Opportunity')) {
            system.debug('Opportunity context...');
            list<Opportunity> CurrentOpportunity = [SELECT Id, account.UltimateMotherKIS__c, Associated_Account_Ids__c FROM Opportunity WHERE Id = :recId];
            system.debug('[0].account.UltimateMotherKIS__crtunity;:::' + CurrentOpportunity[0].account.UltimateMotherKIS__c);
            //SFT-1395: Account list population for opportunity scenario
            if (CurrentOpportunity != null && !CurrentOpportunity.isEmpty()) {
                for (Account acc : [Select id, Name, CVR__c, Parent.Name from Account where Inactive__c = false and UltimateMotherKIS__c = :CurrentOpportunity[0].account.UltimateMotherKIS__c and UltimateMotherKIS__c != '' Order by Name ASC]) {
                    if (CurrentOpportunity[0].Associated_Account_Ids__c != null && CurrentOpportunity[0].Associated_Account_Ids__c != '' && CurrentOpportunity[0].Associated_Account_Ids__c.contains(acc.Id)) {
                        lstaccountListWrapper.add(new accountListWrapper(true, acc, false, null));
                    }
                    else if (acc.Id != CurrentOpportunity[0].accountId) {
                        lstaccountListWrapper.add(new accountListWrapper(false, acc, false, null));
                    }
                }
            }
            return lstaccountListWrapper;

        }
        else if (recId.getsobjecttype().getDescribe().getName().equalsIgnoreCase('Contract')) {

            List<Contract> SelContract = new List<Contract>();
            List<Opportunity> CurrentOpportunity = new List<Opportunity>();
            SelContract = [Select Id, SourceOpportunity__c From Contract WHERE SourceOpportunity__c != null AND Id = :recId LIMIT 1];
            if (!SelContract.isEmpty()) {
                CurrentOpportunity = [SELECT Id, account.UltimateMotherKIS__c, Associated_Account_Ids__c FROM Opportunity WHERE Opportunity_Number__c = :SelContract[0].SourceOpportunity__c];
            }
            //SFT-1395: Account list population for opportunity scenario
            if (CurrentOpportunity != null && !CurrentOpportunity.isEmpty()) {
                for (Account acc : [Select id, Name, CVR__c, Parent.Name from Account where Inactive__c = false and UltimateMotherKIS__c = :CurrentOpportunity[0].account.UltimateMotherKIS__c and UltimateMotherKIS__c != '' Order by Name ASC]) {
                    if (CurrentOpportunity[0].Associated_Account_Ids__c != null && CurrentOpportunity[0].Associated_Account_Ids__c != '' && CurrentOpportunity[0].Associated_Account_Ids__c.contains(acc.Id)) {
                        lstaccountListWrapper.add(new accountListWrapper(true, acc, false, null));
                    }
                    else if (acc.Id != CurrentOpportunity[0].accountId) {
                        lstaccountListWrapper.add(new accountListWrapper(false, acc, false, null));
                    }
                }
            }
            return lstaccountListWrapper;

        }
        else if (recId.getsobjecttype().getDescribe().getName().equalsIgnoreCase('ABSplan_Product__c')) {

            Map<Id, AccountwithABSProduct__c> AccountwithABSProductMap = new Map<Id, AccountwithABSProduct__c>();

            try {
                ABSplan_Product__c ABSPlanRecordPrimaryAccount = [Select Account__c, Account__r.UltimateMotherKIS__c from ABSplan_Product__c where id = :recordId LIMIT 1];
                system.debug('ABSPlanRecordPrimaryAccount:::' + ABSPlanRecordPrimaryAccount);
                for (AccountwithABSProduct__c rec : [Select Id, ABSplan_Product__c, ABSPlanPrimaryAccount__c, Account__c from AccountwithABSProduct__c where ABSplan_Product__c = :recordId]) {
                    AccountwithABSProductMap.put(rec.Account__c, rec);
                }
                system.debug('AccountwithABSProductMap:::' + AccountwithABSProductMap);
                for (Account acc : [Select id, Name, CVR__c, Parent.Name from Account where Inactive__c = false and UltimateMotherKIS__c = :ABSPlanRecordPrimaryAccount.Account__r.UltimateMotherKIS__c and UltimateMotherKIS__c != '' and Id != :ABSPlanRecordPrimaryAccount.Account__c Order by Name ASC]) {
                    if (AccountwithABSProductMap.containsKey(acc.id)) {
                        lstaccountListWrapper.add(new accountListWrapper(true, acc, false, null));
                    }
                    else if (ABSPlanRecordPrimaryAccount.Account__c != String.valueOf(acc.id)) {
                        lstaccountListWrapper.add(new accountListWrapper(false, acc, false, null));
                    }
                }
                return lstaccountListWrapper;
            } catch (exception e) {
                return NULL;
            }

            // SFT-2504: Reusing for Account -Order Entitlement Token
        }
        else if (recId.getsobjecttype().getDescribe().getName().equalsIgnoreCase('Account')) {

            system.debug('Record ID: ' + recId);
            system.debug('Hest.recId.getsobjecttype()..' + recId.getsobjecttype());

            Map<Id, AccountwithABSProduct__c> AccountwithABSProductMap = new Map<Id, AccountwithABSProduct__c>();

            // Get UltimateMotherKIS from the current account id: recId
            String UltimateMotherKISNumber = [Select UltimateMotherKIS__c from Account where id = :recId LIMIT 1].UltimateMotherKIS__c;
            system.debug('UltimateMother Number: ' + UltimateMotherKISNumber);

            if (UltimateMotherKISNumber != null) {
                for (Account acc : [Select id, Name, CVR__c, Parent.Name, Order_Entitlement_Token__c from Account where Inactive__c = false and UltimateMotherKIS__c = :UltimateMotherKISNumber and UltimateMotherKIS__c != '' Order by Name ASC]) {

                    system.debug('Token: ' + acc.Order_Entitlement_Token__c);
                    lstaccountListWrapper.add(new accountListWrapper(false, acc, false, acc.Order_Entitlement_Token__c));

                }
            }

            return lstaccountListWrapper;

        }

        else {
            //For future implementations 
            return lstaccountListWrapper;
        }
    }

    /* wrapper class */
    public class accountListWrapper {
        @AuraEnabled public boolean isChecked { get; set; }
        @AuraEnabled public boolean isAlreadyChecked { get; set; }
        @AuraEnabled public account objAccount { get; set; }
        @AuraEnabled public string token { get; set; }

        public accountListWrapper(boolean isChecked, account objAccount, boolean isAlreadyChecked, string token) {
            this.isChecked = isChecked;
            this.objAccount = objAccount;
            this.isAlreadyChecked = isAlreadyChecked;
            this.token = token;
        }
    }
    /*
*@Author    :Srinath Vallab - Accenture
*@Purpose   :SFT-1395: Method to handle disabled of SAVE button. Method return false if opp is closed else return true.
*           Also, this method may be used for future implementations based on the object type.
*/
    @AuraEnabled
    public static Boolean getShowButtonVisibility(String recordId) {
        Id recId = (Id) recordId;

        if (recId.getsobjecttype().getDescribe().getName().equalsIgnoreCase('Opportunity')) {
            list<Opportunity> opplist = [SELECT stageName FROM Opportunity WHERE Id = :recId];
            if (opplist != null && !opplist.isEmpty()) {
                if (opplist[0].stageName.equalsIgnoreCase('Closed Won') || opplist[0].stageName.equalsIgnoreCase('Closed Lost')) {
                    return false;
                }
                else {
                    return true;
                }
            }
            else {
                return false;
            }
        }
        else {
            //For other objects. To Do for future
            return true;
        }
    }

    //
    // SFT-2504: Insert/update Token on selected accounts
    //

    @AuraEnabled
    public static Boolean UpsertTokenOnAccounts(String records, String newToken) {

        List<accountListWrapper> lstaccountListWrapper = new List<accountListWrapper>();
        lstaccountListWrapper = (List<accountListWrapper>) System.JSON.deserialize(records, List<accountListWrapper>.class);
        system.debug('lstaccountListWrapper:::' + lstaccountListWrapper);

        if (!lstaccountListWrapper.isEmpty()) {
            list<account> accsToUpdate = new List<account>();
            for (accountListWrapper accwrapperrec : lstaccountListWrapper) {
                accsToUpdate.add(new account(id = accwrapperrec.objAccount.Id, Order_Entitlement_Token__c = newToken));

            }

            try {
                update accsToUpdate;
            } catch (Exception err) {
            }

        }

        return true;

    }


    @AuraEnabled
    public static Boolean CreateRelatedAccounts(String records, String recordId) {
        //Handling for component on Opportunity page.
        Id recId = (Id) recordId;

        //SFT-1395: Handling account association seperately for Opportunity scenario.
        if (recId.getsobjecttype().getDescribe().getName().equalsIgnoreCase('Opportunity')) {
            return insertAssociatedAccountIds(records, recordId);
        }
        else if (recId.getsobjecttype().getDescribe().getName().equalsIgnoreCase('Contract')) {
            Id Oppy = [Select Id from Opportunity where ContractId = :recordId].Id;
            return insertAssociatedAccountIds(records, Oppy);
        }
        else {
            Id AccId = [Select Account__c from ABSplan_Product__c where id = :recordId].Account__c;
            List<AccountwithABSProduct__c> AccountwithABSProductList = new List<AccountwithABSProduct__c>();
            Map<Id, AccountwithABSProduct__c> AccountwithABSProductMap = new Map<Id, AccountwithABSProduct__c>();
            List<accountListWrapper> lstaccountListWrapper = new List<accountListWrapper>();
            for (AccountwithABSProduct__c rec : [Select Id, ABSplan_Product__c, ABSPlanPrimaryAccount__c, Account__c from AccountwithABSProduct__c where ABSplan_Product__c = :recordId and Account__c != :AccId]) {
                AccountwithABSProductMap.put(rec.Account__c, rec);
            }
            if (!AccountwithABSProductMap.isEmpty()) {
                Delete AccountwithABSProductMap.values();
            }

            if (records == '' || records == '[]') {
                return true;
            }
            else {

                lstaccountListWrapper = (List<accountListWrapper>) System.JSON.deserialize(records, List<accountListWrapper>.class);
            }

            if (!lstaccountListWrapper.isEmpty()) {
                for (accountListWrapper accwrapperrec : lstaccountListWrapper) {
                    AccountwithABSProduct__c accABSProduct = new AccountwithABSProduct__c(ABSPlanPrimaryAccount__c = AccId, Account__c = accwrapperrec.objAccount.Id, ABSplan_Product__c = recordId);
                    AccountwithABSProductList.add(accABSProduct);
                }

                if (!AccountwithABSProductList.isEmpty()) {
                    Insert AccountwithABSProductList;
                }
                return true;

            }
            else {
                return false;
            }

        }
    }

    /*
*@Author    :Srinath Vallab - Accenture
*@Purpose   :SFT-1395 - Populates field in opportunity named "Associated Account Ids" with account ids selected in "Associate Accounts" tab on Opportunity.
*/
    @AuraEnabled
    public static Boolean insertAssociatedAccountIds(String records, String recordId) {

        Opportunity CurrentOpportunity = new Opportunity(Id = recordId);
        List<accountListWrapper> lstaccountListWrapper = new List<accountListWrapper>();
        lstaccountListWrapper = (List<accountListWrapper>) System.JSON.deserialize(records, List<accountListWrapper>.class);

        if (!lstaccountListWrapper.isEmpty()) {
            set<String> accIdSet = new set<String>();
            for (accountListWrapper accwrapperrec : lstaccountListWrapper) {
                accIdSet.add((String) accwrapperrec.objAccount.Id);
            }
            //creating string of Ids seperated by ','
            CurrentOpportunity.Associated_Account_Ids__c = String.join(new List<String>(accIdSet), ',');
        }


        try {
            update CurrentOpportunity;
        } catch (Exception err) {
            // Add the error transaction as a ProcessTransaction record
            ProcessTransaction__c pt = UtilityController.createProcessTransactionRecord('Salesforce Fulfillment', err.getMessage(), null, recordId);
            Insert pt;
            return false;
        }
        return true;

    }

    //Validating user has permission for creating and editing the Customer Agreements
    @AuraEnabled(cacheable=true)
    public static Boolean validateUserAccess() {
        Map<Id, GroupMember> UserOrGroupMaps = new Map<Id, GroupMember>();
        //SOQL to get all the users list from SPOC and Secret account group users.

        Map<Id, Profile> Profiles = new Map<Id, Profile>([Select id, Name from Profile where Name IN ('TDC IT Administrator', 'Project  - Administrator', 'System Administrator', 'Systemadministrator')]);

        if (Profiles.containsKey(UserInfo.getProfileId())) {
            return true;
        }
        else {
            for (GroupMember gm : [
                    Select Group.Name, Group.DeveloperName, UserOrGroupId
                    from GroupMember
                    where Group.DeveloperName = 'SPOC_Users_Group' OR
                    Group.DeveloperName = 'Secret_Accounts_User_Group'
            ]) {

                UserOrGroupMaps.put(gm.UserOrGroupId, gm);
            }
            if (UserOrGroupMaps.containsKey(UserInfo.getUserId())) {
                return true;
            }
            else {
                return false;
            }
        }
    }

}