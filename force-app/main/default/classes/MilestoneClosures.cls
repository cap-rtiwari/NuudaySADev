/**
* @author Vinay Tej
* @date 06-12-2018
*Jira number # SFT-923
* @description this class contains a invocable method which helps in closing entitlements on the case based on Case status.
*test class:CaseEntitlementandMilestoneClassTest


Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Vinay Tej                 06/Dec/2018          Original Version, SFT-923
* Vinay Tej                 03/July/2019         Close all Casemilestones on the case when case status is closed.
* Lars Østergaard           23/July/2020         Updated to use CaseEntitlementHandler.completeMilestones to close the Milestones
*                                                as that is generic and reports error to Process Transaction Object
**********************************************************************************************************************/

public class MilestoneClosures{

    /*
    * @description this is a invocable method called from process builder for customercare cases for assigning Account Entitlement's to case.
    * @param complaintCaseList List of cases with milestones which should be closed.
    * @return void nothing returned as update is happening inside the method
    */
    @InvocableMethod(label='Complete Milestone' description='Complete milestones at System.now()')
    public static void completeMilestone(List<Case> complaintCaseList) {
        
        Set<Id> caseIds = new set<Id>((new Map<Id,Case>(complaintCaseList)).keyset()); //set the caseids to a set.
        if(!caseIds.isEmpty()){
            CaseEntitlementHandler.completeMilestones(caseIds, System.now());
        }
    }
}