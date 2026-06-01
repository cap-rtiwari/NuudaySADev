/***************************************************************************************************************
* Author    :Srinath Vallab
* Date      :7th May, 2019
* Purpose   :Contains helper methods to be called from Case Trigger.
* Test Class:CaseTriggerHelperTest (some tests done in CareAssignmentRulesTest)
* Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Srinath Vallab            16/May/2019         Original Version
* Lars Østergaard           12/Juli/2019        Added method reAssignOwnerForSecretAccount
* Vinay Tej                 25/July/2019        Added method changeOwnerOnCase
* Lars Østergaard           16/Oct/2019         SFT-2429: Cleaned up old commented out code
* Lars Østergaard           25/Feb/2020         SFT-2854: Added condition in changeOwnerOnCase fire assignment rule oncertain Account relation change
* Lars Østergaard           20/Apr/2020         SFT-3220: Added method: reAssignCaseUpdateAssignmentTogglerSetReadyForWork and cleaned up commented out code
* Vishal Nayak              02/Jun/2020         SFT-3395: Reserve_for_myself__c set to false in the gre
* Vishal Nayak              01/July/2020        SFT-3269: Removed  postChatteronUser() which will be supported via flows
* Vishal Nayak              21/July/2020        SFT-3139: Code Optimization & Implementation of Trigger framework for Case
* Lars Østergaard			21/Aug/2020			SFT-3876: Removed condition from changeOwnerOnCase method, which caused unwanted updates for Cases when changed from Waiting to Ready for Work
* Vishal Nayak              14/Jan/2021         SFT-3765: Added condition in method changeOwnerOnCase for assigning user in "Reserve for a user" field as Owner when the case status is waiting
* Vishal Nayak              28/Jan/2021         SFT-4570: Added method updateLIDOrBANForCaseList, valdiateLidBan & getFinalLIDOrBANValue 
* Vishal Nayak              04/Feb/2021         SFT-4627: Added method setSecureExternalIdforServiceCases for setting secure external id for service cases
* Carsten Stage				08/Feb/2021			SFT-4374: Technician in vain Part 1, added caseHandleTechnicianInVain(..) and two related private helper methods
* Vishal Nayak				24/Mar/2021			SFT-4909: Status change to Ready for work only when Account is changed by a regular user
* Lars Østergaard           09/June/2021        SFT-5182: Updated assignAccountByKisNumberOrCvrOrContactEmail, associateCaseWithAccountContactforKisNumber, and associateCaseWithAccountContactforCVR to work in before trigger context
* Carsten Stage				17/Sep/2021		    SFT-5553: Changed triggerAutoresponseWebInternalOutlook() to use Custom Metadata Type "Case Auto Response Origin"
* Lars Østergaard           05/Sep/2021         SFT-5650: Removed trigger bypassing from triggerAutoresponseWebInternalOutlook as it prevented case assignment to fire for related case in the same transaction
*
**********************************************************************************************************************/


public class CaseTriggerHelper extends TriggerHandler {
    
    /*
    *   Method      : executeAssignmentRules
    *   Purpose     : To execute the assignment rules if Assignment toggler is toggled and other conditions.
    *   @caseList   : List of cases to be processed
    */
    public static void executeAssignmentRules(List<Case> caseList){
        if(!caseList.isEmpty()){
            updateRecords(caseList);
         }
    }

    /*
    *   Method      : updateRecords
    *   Purpose     : API is called which will trigger assignmnet rules
    *   @caseList   : List of cases to be processed
    */
    private static void updateRecords(List<Case> casesToUpdateList){
        list<AssignmentRule>  ARList = [select id from AssignmentRule where SobjectType = 'Case' and Active = true limit 1];
        if(ARList!=null && !ARList.isEmpty()){
            Database.DMLOptions dmlOpts = new Database.DMLOptions();
            dmlOpts.assignmentRuleHeader.assignmentRuleId= ARList[0].id;
            Database.SaveResult[] srList = Database.update(casesToUpdateList,dmlOpts);
            Care_Util.processResults(srList,casesToUpdateList);
        }   
    }
    
    /*
    *   Method      : processPriorityOnReopen
    *   Purpose     : Reopened cases should have their priority reset to Normal, if reopened after a certain period of time
    *   @cases      : List of reopened cases to be processed
    */
    public static void processPriorityOnReopen(List<Case> cases) {
        //Get the threshold value from the custom metadata settings
        Customer_First_Service_Settings__mdt customerFirstSettings = [SELECT Reopen_Threshold__c, Default_Priority__c FROM Customer_First_Service_Settings__mdt WHERE DeveloperName = 'CF_Service_Settings_Default'];
        if (customerFirstSettings != null) {
            //For any cases that's not reopened before the threshold, reset the priority if it's not already the default value
            Map<Id, Boolean> caseThresholdResults = Care_Util.reopenedBeforeThreshold(cases, customerFirstSettings.Reopen_Threshold__c);
            for(Case c : cases) {
                if(!c.Priority.equalsIgnoreCase(customerFirstSettings.Default_Priority__c) && !caseThresholdResults.get(c.Id)) {
                    c.Priority = customerFirstSettings.Default_Priority__c;
                }
            }
        }
    }

    /*
    *   Method      : asignOwnerForAdministrativeCase
    *   Purpose     : To trigger the assignment rules when case is created for Administrative Case from ACM
    *   @newList    : List of cases to be processed
    */
    public static void asignOwnerForAdministrativeCase(List<Case> newList){
        List<Case> caseList= new List<Case>();
        for(Case c:newList){
            if(c.AccountCampaignMember__c != null && c.Assignment_Toggler__c && !c.Care_Optimization__c){
                Case updateCase =new case();
                updateCase.Id=c.id; 
                caseList.add(updateCase);
            }
        }
        if (!caseList.IsEmpty()){
           TriggerHandler.bypass('CaseTriggerHandler');
           updateRecords(caseList);
        }
    }

    /*
    *   Method         : reAssignOwnerForOutlookCases
    *   Purpose        : To trigger the assignment rules when a case is created from outlook.
    *   @newCaseIdset  : Set of cases to be processed
    */
    public static void reAssignOwnerForOutlookCases(set<Id> newCaseIdset){
        list<Case> casesToUpdate = new list<Case>();
        for(Case cRec: [Select id ,Assignment_Toggler__c,origin,Care_Optimization__c,RecordType.DeveloperName
                        FROM case 
                        WHERE Id IN :newCaseIdset]){
                            if((cRec.Care_Optimization__c || cRec.RecordType.DeveloperName == 'Solution_Designers_Request' ) && cRec.origin != null){
                                if(cRec.origin.equalsIgnoreCase('Outlook')){
                                cRec.Assignment_Toggler__c = !cRec.Assignment_Toggler__c;
                                casesToUpdate.add(cRec);
                                }
                            }
                        }
        if(!casesToUpdate.isEmpty()){
            TriggerHandler.bypass('CaseTriggerHandler'); // so that afterUpdate doesnt get called again during insert operation
            updateRecords(casesToUpdate);
        }
    }

    /*
    *   Method    : reAssignOwnerForChangedAccount
    *   Purpose   : To trigger the Case Assignment Rule when a Case has Account changed from non-secret to secret 
    *               OR if related Account was null before and Case was owned by Queue and Standard Inquiry
    */
    public static void reAssignOwnerForChangedAccount(List<Case> changedAccountCases, Map<Id,Case> caseOldMap){
        Set<Id> accountChangeSet = new Set<Id>();
        Set<Id> accountIdSet = New Set<Id>();
        for (Case c : changedAccountCases) {
            //populate Set with accountIds from Cases with updated Accounts
            accountIdSet.add(c.AccountId);    
            // Check if the Case is owned by a queue and there is a change of Account in the Case(including changing from no Account to an Account)
           // Check when the account is changed and it has a different Segment level 2 or 4 from the previous account 
            if((((c.AccountId != caseOldMap.get(c.Id).AccountId) && (c.Segment_Level2_Formula__c != caseOldMap.get(c.Id).Segment_Level2_Formula__c || c.Segment_Level4_Formula__c != caseOldMap.get(c.Id).Segment_Level4_Formula__c )) ||
                (caseOldMap.get(c.Id).AccountId == null && c.Type__c == Label.Case_Type_Inquiry && c.Sub_Type__c == Label.Case_Sub_Type_Standard_Inquiry)) &&
                 c.OwnerId.getSObjectType() != User.sObjectType){
                    accountChangeSet.add(c.Id);
            }
        }
        //populate Map with only secret Accounts which are also in above Account Set
        Map<Id,Account> secretAccounts = New Map<Id,Account>([SELECT Id
                                        FROM Account
                                        WHERE Id IN :accountIdSet AND Secret_Account__c = true]);
        List<Case> casesToUpdate = New List<Case>();
        //populate List with Cases which are related to secret Accounts 
        for (Case c : changedAccountCases) {
            if (secretAccounts.containsKey(c.AccountId) || accountChangeSet.contains(c.Id)) {
                Case updateCase =new Case();
                updateCase.id=c.id;//case id
                if(caseOldMap.get(c.Id).Status != System.Label.Status_Waiting){
                    updateCase.Assignment_Toggler__c = !(c.Assignment_Toggler__c); //toggle to enable Assignment Rule to run
                }
                updateCase.Status = System.Label.Status_Ready_for_Work; //update Status as Case will be assigned back to Queue
                updateCase.Reserve_for_myself__c = false; // System should set it back to false as the case owner is moved to the Queue.  Added to fix SFT-3395. 
                casesToUpdate.add(updateCase);
            }
        }
        //call method which runs Assignment Rule using DMLOptions
        if(!casesToUpdate.isEmpty()){
            TriggerHandler.bypass('CaseTriggerHandler'); // so that afterUpdate doesnt get called again during insert operation
            updateRecords(casesToUpdate);
        }
    }
    
    /*
    *   Method    : changeOwnerOnCase
    *   Purpose   : 1. Updated Status to 'Ready for Work', 
                    2. Validation rules for 'Reserve for myself' & 'Reserve for a User'
                    3. Assignment_Toggler toggled to fire assigment rules which gets triggered in the after trigger
                    Changes for for fixing incident SFT-3101
                    4. UI perspective : Methods are used for both tabs 'Change Case Owner' & 'Set to Waiting'. 
                       First 4 conditions are for 'Change Case Owner' tab and the last one for 'Set to Waiting'
                       a) 1 Condition is when only type and subtype are selected. Reserve for myself & Reserve for User is not selected
                       b) 2 Condition is when both Reserve for myself & Reserve for User are selected at the same time. System will throw an error
                       c) 3 condition is when Reserve for myself is checked 
                       d) 4 & 5 conditions are when 'Reserve for User' is specified from the corresponding tabs     
                       
    */
    public static void  changeOwnerOnCase(Case c, Map<Id,Case> caseOldMap){
        if(c.Care_Optimization__c==True && c.Reserve_for_a_User__c == null && c.Reserve_for_myself__c == false && c.Change_Owner_Toggler__c != caseOldMap.get(c.Id).Change_Owner_Toggler__c){
            // Modified the 2 condition to check if the previous Status is Waiting. 
            c.Assignment_Toggler__c = !(c.Assignment_Toggler__c); 
            c.Status = System.Label.Status_Ready_for_Work; //update Status as Case will be assigned back to Queue      
        }
        else if(c.Care_Optimization__c==True  && c.Reserve_for_myself__c == true && c.Reserve_for_a_User__c !=null ){
                c.addError(System.Label.Change_Owner_error);//throw error when both Reserve for myself and reserve for a User are checked.
        }
        else if(c.Care_Optimization__c==True && c.Reserve_for_myself__c == true && caseOldMap.get(c.Id).Reserve_for_myself__c == false && c.Change_Owner_Toggler__c != caseOldMap.get(c.Id).Change_Owner_Toggler__c ){
            c.ownerId=UserInfo.getUserId();//Assign current user as owner
            c.Reserve_for_myself__c=false;//reset Reserve for myself
            if(!(c.Status ==System.Label.Status_Waiting || c.status ==System.Label.Status_New)){ //executes when "Reserve for Myself" is checked
               c.Status = System.Label.Status_Ready_for_Work; // update case status to Waiting when status is not equal to waiting or New
            }
        }
        else if(c.Care_Optimization__c==True  && c.Reserve_for_a_User__c !=null && c.Change_Owner_Toggler__c != caseOldMap.get(c.Id).Change_Owner_Toggler__c ){ //executes when "Reserve for a User is filled"
            if (c.Secret_Case__c == true){
                //find out if user is part of secret user group
                List<GroupMember> groupMembers = new List<GroupMember>([SELECT Id FROM GroupMember where UserOrGroupId=:c.reserve_for_a_User__c and group.Name = 'Secret Accounts User Group']);
                if (groupMembers.size() < 1) { 
                    c.addError(System.Label.Cannot_reserve_when_user_is_not_member_of_the_secret_user_group); 
                }
            }
            c.ownerId=c.Reserve_for_a_User__c;//assign user in "Reserve for a user" field as Owner
            c.Reserve_for_a_User__c =null; //reset "Reserve for a User" field
            if(!(c.Status ==System.Label.Status_Waiting || c.status ==System.Label.Status_New)){
               c.Status = System.Label.Status_Ready_for_Work;// update case status to Waiting when status is not equal to waiting or New
            }

        } 
        else if (c.Care_Optimization__c==True  && c.Status == System.Label.Status_Waiting  && c.Reserve_for_a_User__c !=null){  
            // UI perspective 'Set to Waiting' Tab
            if (c.Secret_Case__c == true){
                //find out if user is part of secret user group
                List<GroupMember> groupMembers = new List<GroupMember>([SELECT Id FROM GroupMember where UserOrGroupId=:c.reserve_for_a_User__c and group.Name = 'Secret Accounts User Group']);
                if (groupMembers.size() < 1) { 
                    c.addError(System.Label.Cannot_reserve_when_user_is_not_member_of_the_secret_user_group); 
                }
            }
            //executes when "Reserve for a User" is filled & case status is waiting Added for SFT-3765    
            c.ownerId=c.Reserve_for_a_User__c; //assign user in "Reserve for a user" field as case owner
        }
    }
    
    /*
    *   Method    : assignAccountByKisNumberOrCvrOrContactEmail
    *   Purpose   : for customercare cases to assign Account to case based on Kis Number or CVR.
    *   @param    : caseList List of cases created.
    */
    public static void assignAccountByKisNumberOrCvrOrContactEmail(List<Case> caseList) {
        Map<String,Case> cvrCaseMap = new Map<string,Case>(); // Map storing CVR and Case.
        Map<String,Case> kisNoCaseMap = new Map<string,Case>(); // Map storing Kis Number and Case.
        List<String> webEmailList = new List<string>(); // List of Emails used for storing supplied emails.
        Map<string,Account> kisNoAccountMap = new Map<string,Account>(); // Map storing Kis Number and Account.
        Map<string,List<Account>> cvrAccountListMap = new Map<string,List<Account>>(); // Holds CVR and list of Accounts associated with the CVR    
    	Map<String,Contact> emailContactMap = new Map<String,Contact>(); // Map storing Supplied email and Contact.
        for(Case c:caseList){
            if ((c.AccountId == null || c.ContactId == null) && c.Care_Optimization__c) { 
                //Iterate on all the Service cases
                if(c.Web_KIS_Number__c !=null){ //Check if kis number from Self Service is blank.
                    kisNoCaseMap.put(c.Web_KIS_Number__c,c); // Map kis number and Case.
                } 
                else if(c.CVR_number__c != null){ // If kis number is blank or not available and CVR is avaiable on case.
                    cvrCaseMap.put(c.CVR_number__c,c); // Map CVR and Case
                }
                webEmailList.add(c.SuppliedEmail); // List of all the supplied emails (from Emails for email cases and Contact emails for Selfservice and openpages)
            }
        }
        //List<Case> updateCaseList = new List<Case>(); // Case list to hold case that needs updation
        // Contact Association with Case
        if(!webEmailList.isEmpty()){
            emailContactMap = UtilityController.getContactfromEmail(webEmailList); // Gets contact based on the web email send via Open Pages or Self Service
        }
        // Account Association with Case based on Kis Number
        if(kisNoCaseMap.size() > 0){
            kisNoAccountMap = UtilityController.getAccountforKisNumber(kisNoCaseMap); // Get Account for Kis Number
            if(kisNoAccountMap.size() > 0){
                associateCaseWithAccountContactforKisNumber(kisNoCaseMap, kisNoAccountMap, emailContactMap); 
            } 
        }    
        // Account Association with Case based on CVR Number
        else if(kisNoAccountMap.size() == 0 ){ // if Account is found based on Kis number them we dont need to look for CVR. Kis number has the highest priority. 
            cvrAccountListMap = UtilityController.getAccountsforCVR(cvrCaseMap);  // Get Account List for CVR
            associateCaseWithAccountContactforCVR(cvrAccountListMap, cvrCaseMap, emailContactMap);
        }
    }

    /*
    *   Method    : associateCaseWithAccountContactforKisNumber
    *   Purpose   : used to associate cases with Account and contact for given kiss number
    *   @param kisNoCaseMap Map storing Kis Number and Case.
    *   @param kisNoAccountMap Map storing Kis Number and Account.
    *   @param emailContactMap Map storing supplied email and Contact
    *   @return updateCaseList returns case list with Kis Number
    */
    public static void associateCaseWithAccountContactforKisNumber(Map<String,Case> kisNoCaseMap, Map<String,Account> kisNoAccountMap,
        Map<String,Contact> emailContactMap) {    
        for(String kisNo : kisNoCaseMap.KeySet()){
            //validate that an Account is found the the KIS Number on Case
            if(kisNoAccountMap.containsKey(kisNo)){
                //relate the Account matching KIS Number to the Case
                kisNoCaseMap.get(kisNo).AccountId = kisNoAccountMap.get(kisNo).id;
                //check if we need to update Sub-Type for specific scenario from Self Service 
                //SFT-8229 Enterprise removed
 				/*
    			//SFT-8229 valdiateSubTypeFromSimpleToEnterprise Enterprise logic removed
    			*/
                if(emailContactMap !=null && emailContactMap.containsKey(kisNoCaseMap.get(kisNo).SuppliedEmail) 
                    && emailContactMap.get(kisNoCaseMap.get(kisNo).SuppliedEmail) !=null){
                    //relate the Contact matching the SuppliedEmail
                    kisNoCaseMap.get(kisNo).ContactId = emailContactMap.get(kisNoCaseMap.get(kisNo).SuppliedEmail).Id;
                }
            } 
        } 
    }    

    /*
    *   Method    : associateCaseWithAccountContactforCVR
    *   Purpose   : this is a method used to associate Cases with Account & Contact for a given CVR Number
    *   @param cvrAccountListMap Map storing CVR and Account List
    *   @param cvrCaseMap Map storing CVR and Case
    *   @param emailContactMap Map storing supplied email and Contact
    *   @return updateCaseList returns case list with CVR Number
    */
    public static void associateCaseWithAccountContactforCVR(Map<String,List<Account>> cvrAccountListMap, Map<String,Case> cvrCaseMap,
        Map<String,Contact> emailContactMap) {    
        for(String cvr : cvrCaseMap.KeySet()){//Iterate through the CVR list
            //validate that only 1 Account is found the the CVR Number on Case
            if(cvrAccountListMap.containsKey(cvr) && cvrAccountListMap.get(cvr).size() ==1){//Filter on the CVR associated with a one account
                //relate the Account matching KIS Number to the Case
                cvrCaseMap.get(cvr).AccountId = cvrAccountListMap.get(cvr).get(0).id;
                //check if we need to update Sub-Type for specific scenario from Self Service 
				 /*
   				 //SFT-8229 valdiateSubTypeFromSimpleToEnterprise Enterprise logic removed
    			 */
                if(emailContactMap!=null && emailContactMap.containsKey(cvrCaseMap.get(cvr).SuppliedEmail) && emailContactMap.get(cvrCaseMap.get(cvr).SuppliedEmail) != null){
                    //relate the Contact matching the SuppliedEmail
                    cvrCaseMap.get(cvr).ContactId = emailContactMap.get(cvrCaseMap.get(cvr).SuppliedEmail).Id;
                }
            }else{
                //if 0 or more than 1 Account is found by CVR Number then find the Contact match from SuppliedEmail and use that Contact's Account to relate
                if(emailContactMap != null && emailContactMap.containsKey(cvrCaseMap.get(cvr).SuppliedEmail) && emailContactMap.get(cvrCaseMap.get(cvr).SuppliedEmail) != null){
                    cvrCaseMap.get(cvr).AccountId = emailContactMap.get(cvrCaseMap.get(cvr).SuppliedEmail).AccountId;
                    //check if we need to update Sub-Type for specific scenario from Self Service
 					/*
    				//SFT-8229 valdiateSubTypeFromSimpleToEnterprise Enterprise logic removed
    				*/
                    //relate the Contact matching the SuppliedEmail
                    cvrCaseMap.get(cvr).ContactId = emailContactMap.get(cvrCaseMap.get(cvr).SuppliedEmail).Id;
                }
            }
        }
    }

    /*
    *   Method    : triggerAutoresponseWebInternalOutlook
    *   Purpose   : Implemented for SFT-1720. To Trigger Auto response for email alerts when case origin Web, Internal & Outlook 
    *   @param    : caseList newly Inserted Cases 
    */
    public static void triggerAutoresponseWebInternalOutlook(List<Case> newlyInsertedCases){
        //fetch all case auto response origins
        List<Case_Auto_Response_Origin__mdt> originMetadata = [SELECT Label FROM Case_Auto_Response_Origin__mdt];
        List<String> origins = new List<String>{};
        for(Case_Auto_Response_Origin__mdt record : originMetadata){
               origins.add(record.Label); 
        }        
        
        List<Case> filteredCaseList = new List<Case>();
        Case newCase;
        for(Case c : newlyInsertedCases){
            if(c.Care_Optimization__c == true && origins.contains(c.origin)){
                 newCase = new Case();
                 newCase.id = c.id;
                 filteredCaseList.add(newCase);
            }
        }

        if(!filteredCaseList.isEmpty()){
            /*
            if(!Test.isRunningTest()){ // Added to Fix the issue in SFY 4685. When we switch the case origin to anyof the above mentioned origin the case trigger 
                //handler after update is not getting called.
                TriggerHandler.bypass('CaseTriggerHandler'); // so that afterUpdate doesnt get called again during insert operation
            }
            */
            triggerAutoResponse(filteredCaseList);
        }
    }
    
    /*
    *   Method    : triggerAutoResponse
    *   Purpose   : Purpose is to fix the issue wherein autoresponse are not triggered when case are created via API's i.e for case origin.
                    Purpose is to move email alerts from process builder to Auto response rule for case origin Web, Internal & Outlook
                    Implemented for SFT-1720
    *   @param    : caseList newly Inserted Cases
    */
    @InvocableMethod(label='TriggerAutoResponse' description='Trigger Auto-Response')
    public static void triggerAutoResponse(List<Case> newlyInsertedCases){
        if(!newlyInsertedCases.isEmpty()) {
             try{ 
                Database.DMLOptions autoResponseOptions = new Database.DMLOptions(); 
                autoResponseOptions.EmailHeader.triggerAutoResponseEmail = true; 
                Database.SaveResult[] results = Database.update(newlyInsertedCases, autoResponseOptions);
            }catch(Exception e){
                System.debug(' @@@@@@@@@@     Exception in Database.DMLOptions     @@@@@@@@@@ '+e.getMessage());             
            }   
        }
    }
    
    /*
    *   Method    : reAssignCaseUpdateAssignmentTogglerSetReadyForWork
    *   Purpose   : To trigger the Case Assignment Rule when a Case has Reason_for_missing_Account_Contact__c changed from None to another value
    *               AND the Case was in the Visitering List View
    *             : Implemented for Jira SFT-3220
    */
    public static void reAssignCaseUpdateAssignmentTogglerSetReadyForWork(List<Case> changedReasonOnVisiteringCases){
        List<Case> casesToUpdate = new List<Case>();
        for(Case c : changedReasonOnVisiteringCases){
            Case updateCase = new Case();
            updateCase.id = c.id;//case id
            updateCase.Assignment_Toggler__c = !(c.Assignment_Toggler__c); //toggle to enable Assignment Rule to run
            updateCase.Status = System.Label.Status_Ready_for_Work; //update Status as Case will be assigned back to Queue
            casesToUpdate.add(updateCase) ;
        }
        updateRecords(casesToUpdate);
    }

    /*
    *   Method    : updateLIDOrBANForCaseList
    *   Purpose   : Implemented for Jira SFT-4570. Add LIDs and Add BANs functionality to work both from UI, API
    */
    public static List<Case> updateLIDOrBANForCaseList(List<Case> caseListToBeUpdated){
        for(Case c : caseListToBeUpdated){
            // make sure it goes into the below condition when lid or ban value are present
            if(c.Add_LIDs__c != null || c.Add_Account_Numbers__c != null){ 
                if(c.Add_LIDs__c != null){ // Below condition is to handle when user edits existing LID to set to blank
                    c.All_LIDs__c = c.Add_LIDs__c == '' ? getFinalLIDOrBANValue(c.All_LIDs__c,'LID','', c) : 
                    getFinalLIDOrBANValue(c.Add_LIDs__c,'LID',c.All_LIDs__c, c);    // get final LID value with seperated in a new line character   
                    // get final LID value with seperated in a new line character   
                } 
                if(c.Add_Account_Numbers__c != null){ // Below condition is to handle when user edits existing LID to set to blank
                    c.All_Account_Numbers__c = c.Add_Account_Numbers__c == '' ? c.All_Account_Numbers__c : 
                        getFinalLIDOrBANValue( c.Add_Account_Numbers__c,System.Label.BANNumber,c.All_Account_Numbers__c,c); 
                        // get final BAN value with seperated in a new line character
                }
            }
        }
        // Validate if it is executing in LWC mode. if yes then update the records. Trigger context updates via before update.
        if(!Trigger.isExecuting){ 
            UtilityController.updateSObjectRecords(caseListToBeUpdated, 'Case LWC updateLIDOrBANForCaseList', false);
        }
        return caseListToBeUpdated;
    }
    
    // Validation to verify if the business rules are met for LID or Ban for a valid format
    // Length of the LID should be 8 & Ban should be 9. 
    // All characters should be numric for BAN. First 2 characters can be alphanumeric for LID & rest should be numeric.
    public static void valdiateLidBan(String addLidBan, String lidOrBan, Case caseObj){
        boolean isValid = false;
        if(lidOrBan.equals('LID') && addLidBan.length() == 8) { // Check for the length of the LID 
            if(addLidBan.subString(0,2).isAlphanumeric()  // Verify if the first 2 characters are alphanumeric
                && addLidBan.subString(2,8).isNumeric()) { // Verify rest of the characters are in digits
                isValid = true; 
            }
        }
        if(lidOrBan.equals(System.Label.BANNumber) && addLidBan.length() == 9  // Verify the length of the BAN 
                && addLidBan.isNumeric()) {   // Verify if BAN are in digits
                isValid = true;  
        }
        if(isValid == false &&  Trigger.isExecuting){ //){ // Verify if triggered from API call or from UI
            caseObj.addError(lidOrBan + ' ' + System.Label.ValidFormatLIDBAN+ ' ' +addLidBan);  
        }else if(isValid == false && Trigger.isExecuting == false){
            throw new AuraHandledException(lidOrBan + ' ' +  System.Label.ValidFormatLIDBAN+ ' ' +addLidBan); 
        } 
    }

    // Validation to verify if the business rules are met for LID or Ban for a valid format
    // Length of the LID should be 8 & Ban should be 9. 
    // All characters should be numric for BAN. First 2 characters can be alphanumeric for LID & rest should be numeric.
    private static String getFinalLIDOrBANValue(String addLidBan, String lidOrBan, String existingLidBan, Case caseObj){
        if(addLidBan == '' && existingLidBan == '') {
            return '';
        }
        String finalLIDOrBANValue = null; 
        addLidBan = addLidBan.replace('\n', ',').replace('\t', ','); //
        addLidBan = addLidBan.deleteWhitespace();  // remove space between characters 
        //Below REGEX Substitute the the line breaks like ; \n & special characters with a comma.
        addLidBan = addLidBan.replaceAll('[^a-zA-Z0-9]',','); 
        //Split all the new LIDs or BANs to a list. 
        List<String> lidorbanvaluelist = addLidBan.split(',');
        for(String currentLidOrBan :lidorbanvaluelist){
            // Validation is to handle the last item in the list when it has comma in the end. e.g 12345678,77345678,
            if(!String.isBlank(currentLidOrBan)){ 
                valdiateLidBan(currentLidOrBan,lidOrBan,caseObj); // valdiate LID or BAN
                // Below condition is to handle when the list has only one item. Else it will consider as null '\n' currentLidOrBan
                finalLIDOrBANValue = finalLIDOrBANValue == null ? currentLidOrBan : finalLIDOrBANValue + '\n' + currentLidOrBan;
            }    
        }
        // concatenate new list with the existing list. if existing list is empty then return only the new list
        if(existingLidBan != null) { 
            finalLIDOrBANValue = finalLIDOrBANValue == null ? finalLIDOrBANValue : finalLIDOrBANValue + '\n' + existingLidBan; 
        }
        // Below code is to avoid duplicates in the list. If user enters Lid or Ban which already exists in the system
        // than system will delete duplicate from the list and will show the newly added on the top of the list.
        // We are using Sets to handle duplicates. Below code will help to avoid looping to form a Set
        if(finalLIDOrBANValue != null){
            List<String> duplicateRemoveList = new List<String>(new Set<String>(finalLIDOrBANValue.split('\n')));
            finalLIDOrBANValue = String.join(duplicateRemoveList, '\n');
        } 
        return finalLIDOrBANValue;
    }

    /*
    //SFT-8229 valdiateSubTypeFromSimpleToEnterprise Enterprise logic removed
    */


    /*
    *   Method  : setSecureExternalIdforServiceCases
    *   Purpose : Assigns generated Salted Encrypted to Track & Trace External Id for all Service cases
    *   @param  : list of cases to assign external id to field Track_Trace_External_Id__c
    *   @return : void
    */
    public static void setSecureExternalIdforServiceCases(List<Case> newList){
        for(Case c : newList){
            if(c.Care_Optimization__c && c.Track_Trace_External_Id__c == null){
                c.Track_Trace_External_Id__c = UtilityController.generateSaltedEncryptedId();
            }
        }
    }

    /*
    *   Method  : toggleAssignmentTogglerSecretCase
    *   Purpose : Trigger assignment rule to assign the case to TOFO queue when secret case is checked
                  & also when secret case is unchecked then assign to the queue based on the case type & subtype.
    *   @param  : list of cases where Secret case is changed
    *   @return : case
    */
    public static Case toggleAssignmentTogglerSecretCase(Case c){
        Case updateCase = new Case();
        updateCase.Id = c.id;
        updateCase.Assignment_Toggler__c = !c.Assignment_Toggler__c; 
        if(!isRunningUserAPIUserORDataLoadUserORGDPRUser() ){
            updateCase.Status = System.Label.Status_Ready_for_Work; 
        }
        return updateCase;
    }

    /*
    *   Method  : toggleAssignmentTogglerUpdateSecretCase
    *   Purpose : Trigger assignment rule to assign the case to the queue based on the case type & subtype
                  when the account is changed from secret account to non secret account
    *   @param  : list of cases where account changed from secret to non secret account
    *   @return : case
    */
    public static Case toggleAssignmentTogglerUpdateSecretCase(Case c){
        Case updateCase = new Case();
        updateCase.Id = c.id;
        updateCase.Assignment_Toggler__c = !c.Assignment_Toggler__c; 
        updateCase.Secret_Case__c = false; 
        updateCase.Status = System.Label.Status_Ready_for_Work;   
        return updateCase;
    }

     /*
    *   Method  : isRunningUserAPIUserORDataLoadUserORGDPRUser
    *   Purpose : Validate if the running user is API user or DataLoad User or GDPR user
    *   @return : boolean
    */
    public static Boolean isRunningUserAPIUserORDataLoadUserORGDPRUser(){
        List<String> userNames = UserService.getApiUserNames();
        userNames.addAll(UserService.getDataLoadUserNames());
        userNames.add(System.Label.GDPR_username);
        userNames.add(System.Label.GDPR_username);
        String currentUsername = UserInfo.getUserName();
        for(String caseUpdateApiUser : userNames){
            if(currentUsername.startsWithIgnoreCase(caseUpdateApiUser)){
                return true;
            }
        }
        return false;
    }

    /*
    *   Method  : isRunningUserAPIUserORDataLoadUserORGDPRUser
    *   Purpose : Validate if the running user is API user or Test Automation User
    *   @return : boolean
    */
    public static Boolean isRunningUserApiUserORTestAutomationUser(){
        List<String> userNames = UserService.getApiUserNames();
        userNames.add(System.Label.Standard_Test_Automation_Username);
        String currentUsername = UserInfo.getUserName();
        for(String caseUpdateApiUser : userNames){
            if(currentUsername.startsWithIgnoreCase(caseUpdateApiUser)){
                return true;
            }
        }
        return false;
    }
}