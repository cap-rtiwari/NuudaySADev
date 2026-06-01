public without sharing class ContactTriggerHandler extends TriggerHandler {

    // The variables of the records in the trigger context
    private List<Contact> oldList;
    private List<Contact> newList;
    private Map<Id, Contact> oldMap; 

    // In the constructor you populate the variables with the records
    public ContactTriggerHandler() {
        this.newList = (List<Contact>) Trigger.new;
        this.oldList = (List<Contact>) Trigger.old;
        this.oldMap = (Map<Id, Contact>) Trigger.oldMap; // Added old map for before delete trigger
    }

    public override void afterInsert() {
        updateACMWithNewContact(newList);
        optInOutEmailAlerts(null,newList); //SFT-8406 
    }
    
    public override void afterUpdate() {
        optInOutEmailAlerts(oldMap,newList);//SFT-8406 
    }

    // Here you write, which methods will be used and in which order
    // The content of the methods are written below
    // In here you also specify the order of execution of logic
    public override void afterDelete() {
        
    }

    //SFT-4672 - removing the dummy contact info from the Task so that TASk will not get deteleted once the dummy contact is deleted
    public override void beforeDelete() {
        cannotDeleteGDPRContacts(oldMap); // Added comment to get correct values moved
    }
    // When a new Contact is created from the New contact option in the Confirm contact custom component on
    // ACM record page, a tnps survey record is created to confirm contact and that contact is associated to ACM.
    public static void updateACMWithNewContact(List<Contact> newContacts) {
        Map<Id, Id> ACMContactMap = new Map<Id, Id>();
        List<tNPS_Survey__c> tnpsList = new List<tNPS_Survey__c>();
        for (Contact con : newContacts) {
            if (con.ACM_Record_Id__c != null && con.ACM_Record_Id__c != '') {
                ACMContactMap.put(Id.valueOf(con.ACM_Record_Id__c), con.Id);
            }
        }
        if (ACMContactMap.size() > 0) {
            List<Account_Campaign_Member__c> ACMList = [
                    Select Id
                    from Account_Campaign_Member__c
                    Where Id IN :ACMContactMap.keySet()
            ];
            for (Account_Campaign_Member__c acm : ACMList) {
                acm.Contact__c = ACMContactMap.get(acm.Id);
                acm.IsOverTime__c = false;
                // Create tnps record for the new Contact associated to the ACM record.
                tNPS_Survey__c tnpsObj = new tNPS_Survey__c();
                tnpsObj.Account_Campaign_Member__c = acm.Id;
                tnpsObj.Contact__c = ACMContactMap.get(acm.Id);
                tnpsList.add(tnpsObj);
            }
            UtilityController.updateSObjectRecords(ACMList, 'tnps Confirm Contact Process', false);
            UtilityController.insertSObjectRecords(tnpsList, 'tnps Confirm Contact Process', false);
        }
    }
    /**
     * @author David Wiklund
     * @param oldMap - Map<Id, Contact> from trigger.oldMap
     *
     * @description Will check if any contractContactRoles with role 'GDPR Contact' exists for contacts from trigger
     */
    public static void cannotDeleteGDPRContacts(Map<Id, Contact> oldMap) {
        for (ContractContactRole CCR : [SELECT Id, Role, ContactId FROM ContractContactRole WHERE ContactId IN :oldMap.keySet() AND Role = 'GDPR Contact' ]) {            
            oldMap.get(CCR.ContactId).addError(Label.GDPR_Contact_Deletion_Error_Message);
        }
    }
    /**
     * @author -  Chaitali Mistry.
     * @param oldMap - Map<Id, Contact> from trigger.oldMap , List<Contact> from trigger.newList
     * @description SFT-8406 - Migrated functionality of email alerts to contact from Process/ Flow to avoid CPU timelimit error and also to fixed EmailMessage issue (ref SFT-8406).
     */
    public static void optInOutEmailAlerts(Map<Id, Contact> oldMap, List<Contact> newContacts){
    Set<Id> checkedContactIds = new Set<Id>();
    Set<Id> uncheckedContactIds = new Set<Id>();
    for(Contact c : newContacts){
    if(c.Email_Opt_In__c && (( oldmap == null || oldMap.get(c.Id).Email_Opt_In__c!= c.Email_Opt_In__c)) && c.LastModifiedBy.Profile.Name != System.Label.TDC_BI_Read_Only_User && c.LastModifiedBy.Profile.Name != System.Label.Project_Administrator && c.LastModifiedBy.Profile.Name != System.Label.Analytics_Cloud_Integration_User){
    checkedContactIds.add(c.Id);
    }else if(oldmap != null && !c.Email_Opt_In__c && oldMap.get(c.Id).Email_Opt_In__c!= c.Email_Opt_In__c && oldMap.get(c.Id).EmailOptOut_Toggler__c== c.EmailOptOut_Toggler__c ){
    uncheckedContactIds.add(c.Id);
    }
    }
    
    if (!checkedContactIds.isEmpty()) {
        System.enqueueJob(new EmailProcessingQueueable(checkedContactIds, true));
        // true boolean indicates email alert should be sent for opting in for Emails and use respective template.
    }

    if (!uncheckedContactIds.isEmpty()) {
        System.enqueueJob(new EmailProcessingQueueable(uncheckedContactIds, false));
        // false boolean indicates email alert should be sent for opting out for Emails and use respective template.
    }
    
    }
}