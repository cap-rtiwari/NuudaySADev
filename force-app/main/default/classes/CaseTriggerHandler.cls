/*********************************************************************************************************************
* Author            : Vishal Nayak
* Date              : 21 July 2020 
* Purpose           : Handler was introduced to implement trigger framework for case
                      We also have done some code optimization as a part of SFT-3139

* Modification Log  : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Vishal Nayak              14/Jan/2021         SFT-3765: SFT-3765 - Added condition  c.Reserve_for_a_User__c == null so that assignment toggler should not fire when the reserve for user is set
* Vishal Nayak              28/Jan/2021         SFT-4570: Added method 'updateLIDOrBANForCaseList' in the before insert  to support LID and BAN from both UI & API solution
* Vishal Nayak              04/Feb/2021         SFT-4627: Added method setSecureExternalIdforServiceCases in the before trigger for setting secure external id for service cases
* Carsten Stage             08/Feb/2021         SFT-4374: Technician in vain Part 1, added section in afterInsert()
* Lars Østergaard           09/June/2021        SFT-5182: Moved assignAccountByKisNumberOrCvrOrContactEmail from after trigger to before trigger on insert and added conditional logic for assignAccountByKisNumberOrCvrOrContactEmail on before update

**********************************************************************************************************************/

public class CaseTriggerHandler extends TriggerHandler{

    // The variables of the records in the trigger context
    private List<Case> newList;
    private Map<Id, Case>  oldMap;
    private Map<Id, Case>  newMap;

    // In the constructor you populate the variables with the records
    public CaseTriggerHandler() {
        this.newList = (List<Case>) Trigger.new;
        this.oldMap = (Map<Id, Case>) Trigger.oldMap;
        this.newMap = (Map<Id, Case>) Trigger.newMap;
    }
    public override void beforeDelete() {
    }
    public override void beforeInsert() {
    try{
        CaseSpamStop.SpamEmails(Trigger.new);                    
        }
        catch(Exception Error)
        {
        system.debug('Error--->'+Error.getmessage());
        }
        // Implemented for Jira SFT-4570.  Add LIDs and Add BANs functionality to work both from UI, API
        CaseTriggerHelper.updateLIDOrBANForCaseList(newList);
        // SFT-4627 Generate unique track & trace external id for service cases.
        CaseTriggerHelper.setSecureExternalIdforServiceCases(newList);
        // assigning Account to case based on Kiss Number or CVR.
        CaseTriggerHelper.assignAccountByKisNumberOrCvrOrContactEmail(newList);
    }

    public override void beforeUpdate() {
        List<Case> milestoneClosureCases=new List<Case>();
        List<Case> reopenedCases = new List<Case>();
        List<Case> relateAccountOnApiUpdate = new List<Case>();
        //Go through all cases in the Trigger
        for(Case c:newList){
            if(c.Care_Optimization__c == True && c.Status== Label.Status_Closed && c.Status != oldMap.get(c.Id).Status){
                milestoneClosureCases.add(c);
            }
            //Find the reopened cases
            if(c.Care_Optimization__c == True && c.Status == Label.Status_Re_opened && oldMap.get(c.Id).Status == Label.Status_Closed){
                reopenedCases.add(c);
            }
            // Added by for SFT-3101 Intention is to update the status to 'Ready for Work' & fire validation rules for 'Ready for Work'
            CaseTriggerHelper.changeOwnerOnCase(c,oldMap);
            // For Blue Prism, Open Pages API users: If they update the Case with KIS Number, CVR Number or Supplied email, then try to relate the matching Account
            if(c.Care_Optimization__c == true  && CaseTriggerHelper.isRunningUserApiUserORTestAutomationUser()
                    && String.isBlank(oldMap.get(c.Id).AccountId) &&
                    (!String.isBlank(c.Web_KIS_Number__c) || !String.isBlank(c.CVR_Number__c) || !String.isBlank(c.SuppliedEmail))){
                relateAccountOnApiUpdate.add(c);
            }
        }
        if(!milestoneClosureCases.isEmpty()){
            MilestoneClosures.completeMilestone(milestoneClosureCases);
        }
        //Reset priority on reopened, if threshold is passed
        if(!reopenedCases.isEmpty()){
            CaseTriggerHelper.processPriorityOnReopen(reopenedCases);
        }
        if(!relateAccountOnApiUpdate.isEmpty()){
            CaseTriggerHelper.assignAccountByKisNumberOrCvrOrContactEmail(relateAccountOnApiUpdate);
        }

    }
    public override void afterInsert() {
        // To trigger the assignment rules when a case is created from outlook
        CaseTriggerHelper.reAssignOwnerForOutlookCases(newMap.keyset());

        // assigning Account to case based on Kiss Number or CVR.
        //CaseTriggerHelper.assignAccountByKisNumberOrCvrOrContactEmail(newList);

        //To trigger the assignment rules when case is created for Administrative Case from ACM
        CaseTriggerHelper.asignOwnerForAdministrativeCase(newList);
        // requirement implemented for SFT-1720
        // Purpose is to fix the issue wherein autoresponse are not triggered when case are created via API's i.e for case origin.
        // & also to move email alerts from process builder to Auto response rule for Internal & Outlook case origin
        CaseTriggerHelper.triggerAutoresponseWebInternalOutlook(newList);
        
    }

    public override void afterUpdate() {
        List<Case> caseAssignmentList=new List<Case>();
        Map<Id,Case> caseMap=new Map<Id,Case>();
        List<Case> changedAccountCases = new List<Case>();
        List<Case> changedReasonOnVisiteringCases = new List<Case>();
        List<Case> changedSecretCasesList=new List<Case>();

        for(Case c:newList){
            // SFT-4406 - Added condition isSecretCaseChanged. Trigger assignment rule to assign the case to TOFO queue when secret case is checked
            // & also when secret case is unchecked then assign to the queue based on the case type & subtype.
            if(c.Care_Optimization__c == true && (c.Secret_Case__c != oldMap.get(c.Id).Secret_Case__c)){
                changedSecretCasesList.add(CaseTriggerHelper.toggleAssignmentTogglerSecretCase(c));
            }else if (c.Secret_Account_Formula__c == false && c.AccountId != oldMap.get(c.Id).AccountId && c.Secret_Case__c == true){
                changedSecretCasesList.add(CaseTriggerHelper.toggleAssignmentTogglerUpdateSecretCase(c));
            }
            // Used for firing assignment rules when the assignment togler is changed and Reserve for myself is not checked
            // SFT-3765 - Added condition  c.Reserve_for_a_User__c == null so that assignment toggler should not fire when the reserve for user is set
            if(c.Assignment_Toggler__c != oldMap.get(c.id).Assignment_Toggler__c && !c.Reserve_for_myself__c && c.Reserve_for_a_User__c == null){
                Case updateCase =new case();
                updateCase.Id=c.id;
                caseAssignmentList.add(updateCase);
            }

            //Find Cases where Account is changed to not null by a regular user
            if(c.Care_Optimization__c==True && c.AccountId!=null && c.AccountId != oldMap.get(c.Id).AccountId &&
                    !CaseTriggerHelper.isRunningUserAPIUserORDataLoadUserORGDPRUser() && !oldMap.get(c.Id).Secret_Case__c){
                changedAccountCases.add(c);
            }
            //Find Inquiry Cases without Account relation where Reason for missing Account/Contact is change away from None and Owner is not a User
            if(c.Care_Optimization__c == true && oldmap.get(c.id).Reason_for_missing_Account_Contact__c == 'None' &&
                    c.Reason_for_missing_Account_Contact__c != 'None' && c.Type__c == Label.Case_Type_Inquiry &&
                    c.Sub_Type__c == Label.Case_Sub_Type_Standard_Inquiry && oldmap.get(c.id).AccountId == null &&
                    c.AccountId == null && c.OwnerId.getSObjectType() != User.sObjectType){
                changedReasonOnVisiteringCases.add(c);
            }
        }
        // Used for firing assignment rules when field Secret Case is changed
        if(!changedSecretCasesList.isEmpty()){
            TriggerHandler.bypass('CaseTriggerHandler');
            CaseTriggerHelper.executeAssignmentRules(changedSecretCasesList);
        }

        // Used for firing assignment rules 
        if(!caseAssignmentList.isEmpty()){
            
            CaseTriggerHelper.executeAssignmentRules(caseAssignmentList);
        }

        // added to fix the production issue.
         if(!CheckRecursiveTrigger.afterUpdateCaseRecursion || !changedSecretCasesList.isEmpty()){
            CheckRecursiveTrigger.afterUpdateCaseRecursion=true;
            CaseTriggerHelper.triggerAutoresponseWebInternalOutlook(newList);
        }

        //Run Assignment Rule for Cases where Account is changed to a secret one
        if(!changedAccountCases.isEmpty() ){
            CaseTriggerHelper.reAssignOwnerForChangedAccount(changedAccountCases, oldMap);
        }
        //Run Assignment Rule for Visitering Cases where Rasong for missing Account is changed from None to another value
        if(!changedReasonOnVisiteringCases.isEmpty()){
            CaseTriggerHelper.reAssignCaseUpdateAssignmentTogglerSetReadyForWork(changedReasonOnVisiteringCases);
        }
    }
    public override void afterDelete() {
        // Method to handle GDPR process from Trigger
    }
}