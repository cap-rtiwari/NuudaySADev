/**
*  Apex class used to submit a record for approval.
*  Created as part of the Lightning Migration, where existing custom Javascript buttons submitted records for approval using Javascript, which is not an option in LEX
*/
/**********************************************************************************************************************
* @author Kristian Hede
* @date 18-Jul-2018
* @description - Submit a record for approval. Can be used from a Lightning Component 
**********************************************************************************************************************/
public class SubmitForApproval {
    @AuraEnabled
    public static void submitForApproval (Id recordId) {
        //Create the submission request and populate the record id and user id of the submitter
        Approval.ProcessSubmitRequest approvalRequest = new Approval.ProcessSubmitRequest();
        approvalRequest.setObjectId(recordId);
        approvalRequest.setSubmitterId(UserInfo.getUserId());
        //Submit the record for approval
        Approval.process(approvalRequest);
    }
}