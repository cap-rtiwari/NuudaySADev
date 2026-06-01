/****************************************************************************************
* @author: Vishal Nayak
* @date: 5 March 2020
*
*@Jira Number: SFT-2855
*
*@test class: AssigmentToggler_SVL_Scheduler
*@purpose: This scheduler class will call the batch class 'AssignmentToggler_SVL_Batch'. 
*
* Modification Log : 
* ---------------------------------------------------------------------------------------
* Developer                     Date                Description
* -----------------------       -------------       ----------------
* Lars Østergaard				17-Dec-2020			SFT-4431: Lowered batch size from 50 to 35

****************************************************************************************/

global without Sharing class AssigmentToggler_SVL_Scheduler implements Schedulable {
    
    global void execute(SchedulableContext ctx){
        Database.executeBatch(new AssignmentToggler_SVL_Batch(), 35);
    }
}