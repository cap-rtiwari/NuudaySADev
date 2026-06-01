/*********************************************************************************************************************
* Author            : Vishal Nayak.
* Date              : 11 Oct 2020.
* Purpose           : Handler was introduced to implement trigger framework for Lead
                      We also have done some code optimization as a part of SFT-4174

* Modification Log  : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Marco Parisi              12 May 2026        Apex Sharing Partner Leads
**********************************************************************************************************************/

public class LeadTriggerHandler extends TriggerHandler{
    
    // The variables of the records in the trigger context
    private List<Lead> newList;
    private Map<Id, Lead>  oldMap;
    
    // In the constructor you populate the variables with the records
    public LeadTriggerHandler() {
        this.newList = (List<Lead>) Trigger.new;
        this.oldMap = (Map<Id, Lead>) Trigger.oldMap;
    }
   
    public override void beforeInsert() {
        // Sets Contact/Account information to Lead during Manual Lead creation. 
        LeadTriggerHelper.setContactAccountInformationtoLeadRecords(newList);
        LeadTriggerHelper.assignAccountByKisNumberOrCvrOrContactEmail(newList);        
        LeadTriggerHelper.linkNewContactAfterCreate(newList);
    } 

    public override void afterInsert() {
       
        // Assign Account & Contact based on Kiss Number Or CVR or Contact
        //LeadTriggerHelper.assignAccountByKisNumberOrCvrOrContactEmail(newList);
        // Used to Trigger Assignment Rules for assigning lead owner to relevant queue based on assignment rules
        LeadTriggerHelper.triggerAssignmentRules(newList);   
        // Used to Trigger AutoResponse Rules for sending out mails
        LeadTriggerHelper.triggerAutoResponse(newList);
        
        // Used for setting lead to secret when the linked account is secret
        LeadTriggerHelper.setSecretLeadforSecretAccounts(new Set<Id>(new Map<Id, Lead>(newList).keySet()));
    }

    public override void afterUpdate() {
        //all leads where account (previously leadtype was also triggering assignment rules but that's not the case in the updated lead setup)
        List<Lead> accountChanged = LeadTriggerHelper.accountChanged(newList, oldMap);
        if(!accountChanged.isEmpty()){
            LeadTriggerHelper.triggerAssignmentRules(accountChanged);
        }
        //all leads where related Account was changed fomr non-secret to secret 
        List<Lead> accountChangedToSecret = LeadTriggerHelper.accountChangedNonSecretToSecret(newList, oldMap);
        if(!accountChangedToSecret.isEmpty()){
            LeadTriggerHelper.setLeadsSecret(accountChangedToSecret);
            LeadTriggerHelper.triggerAssignmentRules(accountChangedToSecret);
        }
        //all partner leads where owner is changed from original partner user must be shared with partner user
        List <Lead> ownerChanged = LeadTriggerHelper.ownerChanged(newList, oldMap);
        if(!ownerChanged.isEmpty()){       
            LeadTriggerHelper.shareSubmittedLeadWithPartnerUser(ownerChanged);
        }
    } 
    
   
}