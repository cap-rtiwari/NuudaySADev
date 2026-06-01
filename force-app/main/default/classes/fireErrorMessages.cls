/*************************************************************************************************************
* @Author: Shakti Prasanna Mohanty, Consultant, TCS
* @purporse: Captures andprovides details of :
                Cases for which case handling histories were not created
                Cases which do not have an active case handling history
                Cases without type or sub-type or entitlement or with inactive SLAprocess 
                Cases in waiting state with 'expected date to continue' earlier than today
                Cases in new state assigned to users
* @Created: 26 November 2019

* @JIRA ref#: SFT-2339 

***************************************************************************************************************/

global class fireErrorMessages implements Database.Batchable<sObject>, database.stateful {   //{}

    global set<id> faultycases = new set<id>();
    global set<Id> CaseIds = new set<Id>();
    global set<Id> CaseHandCaseIds = new set<Id>();

    global Database.QueryLocator start(Database.BatchableContext BC) {
        // collect the batches of records or objects to be passed to execute
        String query = 'select Id,owner.name,status,Expected_date_to_continue__c,type__c,sub_type__c,CaseNumber,EntitlementId,Entitlement.SlaProcess.isactive from Case where Care_Optimization__c = true';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Case> caselist) {

        for (Case item : caselist) {
            CaseIds.add(item.id);
            if (item.Type__c == null
                    || item.sub_type__c == null
                    || item.Entitlement.SlaProcess.isactive == false
                    || (item.Expected_date_to_continue__c < System.now() && item.Expected_date_to_continue__c != null && item.Status == 'waiting')
                    || (string.valueOf(item.OwnerId).startsWith('005') && item.Status == 'New')
                    || item.EntitlementId == null) {
                faultycases.add(item.id);
            }
        }
        List<Case_Handling_History__c> CaseHandHist = [select Case__c from Case_Handling_History__c where Case__c IN :CaseIds];
        for (Case_Handling_History__c item : CaseHandHist) {
            CaseHandCaseIds.add(item.Case__c);
        }

        for (Case item : caselist) {
            if (!CaseHandCaseIds.contains(item.Id)) {
                faultycases.add(item.Id);
            }
        }

    }

    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations
        system.debug('inside finish method------>>>');
        List<Case> caselist = [Select id, Owner.Name, Status, Expected_date_to_continue__c, Type__c, Sub_type__c, Casenumber, EntitlementId, Entitlement.SlaProcess.isactive, (select id from Case_Handling_Histories__r where Active__c = true) from Case where id in :faultycases];
        string header = 'Record Id, Owner Name,Casenumber, Status,Expected_date_to_continue__c,Type__c,Sub_type__c,CaseNumber,EntitlementId,Entitlement SlaProcess isActive \n';
        string finalstr = header ;
        for (Case item : caselist) {
            string recordString = '"' + item.id + '","' + item.Owner.Name + '","' + item.CaseNumber + '","' + item.Status + '","' + item.Expected_date_to_continue__c + '","' + item.Type__c + '","' + item.Sub_type__c + '","' + item.Casenumber + '","' + item.EntitlementId + '","' + item.Entitlement.SlaProcess.isactive + '"\n';
            finalstr = finalstr + recordString;
        }
        Messaging.EmailFileAttachment csvAttc = new Messaging.EmailFileAttachment();
        blob csvBlob = Blob.valueOf(finalstr);
        string csvname = 'Case.csv';
        csvAttc.setFileName(csvname);
        csvAttc.setBody(csvBlob);
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        String[] toAddresses = new list<string>{
                'smoh@nuuday.dk'
        };
        String subject = 'Case CSV';
        email.setSubject(subject);
        email.setToAddresses(toAddresses);
        email.setPlainTextBody('Case CSV ');
        email.setFileAttachments(new Messaging.EmailFileAttachment[]{
                csvAttc
        });
        if(!Test.isRunningTest()) {
            Messaging.SendEmailResult [] r = Messaging.sendEmail(new Messaging.SingleEmailMessage[]{
                    email
            });
        }
    }
}