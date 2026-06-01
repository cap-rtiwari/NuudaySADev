/****************************************************************************************
* @author: Vishal Nayak
* @date: 5 March 2020
*
*@Jira Number: SFT-2855
*
*@test class: AssignmentToggler_SVL_Batch
*@purpose: This is a batch class is implemented for temporary fix for SFT-2855.
Issue is that when we are firing salesforce api to trigger assignment rules it doenst work during milestone actions.
Below batch will identify the ones which are not in the correct queues by SOQL & later toggle the assignment toggler to fire assignment rules.
*
* Modification Log : 
* ---------------------------------------------------------------------------------------
* Developer                     Date                Description
* -----------------------       -------------       ----------------
* Lars Østergaard				17-Dec-2020			SFT-4431: Used UtilityController.updateSObjectRecords to update Case records allowing partial success

****************************************************************************************/

global class AssignmentToggler_SVL_Batch implements Database.Batchable<sObject>
{ 
    //Param: BatchableContext
    global Database.QueryLocator start(Database.BatchableContext bc)
    {
        List<Id> prio2 = new List<id>();
        for(Group a : [SELECT Id FROM Group WHERE QueueRoutingConfigId IN (SELECT Id FROM QueueRoutingConfig WHERE RoutingPriority IN (40,20))]){
            prio2.add(a.id);
        }
        List<Id> prio3 = new List<id>();
        for(Group a : [SELECT Id FROM Group WHERE QueueRoutingConfigId IN (SELECT Id FROM QueueRoutingConfig WHERE RoutingPriority IN (40,30))]){
            prio3.add(a.id);
        }
        String query = 'SELECT Id, SVL__c, Assignment_Toggler__c FROM Case WHERE (SVL__C = \'WARNING\'  AND OwnerId IN :prio2) OR (SVL__C = \'VIOLATION\' AND OwnerId IN :prio3) ORDER BY CreatedDate ASC';
        return Database.getQueryLocator(query);
    }

    // Param: BatchableContext execute method
    global void execute(Database.BatchableContext BC, List<Case> scope)
    {   
        List<Case> caseList = new List<Case>();
        for(Case c: scope)
        {
            c.Assignment_Toggler__c = !c.Assignment_Toggler__c;
            caseList.add(c);        
        }
        UtilityController.updateSObjectRecords(caseList, 'AssignmentToggler_SVL_Batch.execute', false);
    }
    
    global void finish(Database.BatchableContext BC){
    }
}