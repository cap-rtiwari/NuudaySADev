/***********************************************************************************************************************
*   Author  :Kiran Kumar Perla.
    Date     :28/July/2025..
*   Purpose :Called from deactivate docusign user flow to deactivate user in docusign.
*   Modification Log : 
**********************************************************************************************************************/
public without sharing class DeactivateDocusignUserAPIController {

    // Defines input structure for Flow invocation
    public class DeactivateUserInput {
        @InvocableVariable(required=true) // DocuSign user ID passed from Flow
        public String docuSignUserId;

        @InvocableVariable(required=true) // DocuSign user's email passed from Flow
        public String userEmail;
    }

    // Stores account ID from custom label
    public static String docusignAccountId = System.label.docusignAccountID;

    /*
	 *   Method      :deactivateDocuSignUser
	 *   Purpose     :Invocable method triggered by Flow to process deactivation.
	 */
    @InvocableMethod(label='Deactivate DocuSign User' description='Deactivates a user in DocuSign via the Admin API, if they dont have envelopes.')
    public static void deactivateDocuSignUser(List<DeactivateUserInput> inputs) {
        // List to collect transaction records that will be inserted
        List<ProcessTransaction__c> transactionsToInsert = new List<ProcessTransaction__c>();

        try {
            // Skip processing if no inputs provided
            if (inputs == null || inputs.isEmpty()) {
                System.debug('No input provided.');
                return;
            }

            // Iterate over each input record
            for (DeactivateUserInput input : inputs) {
                String docuSignUserId = input.docuSignUserId; // Extract DocuSign ID
                String userEmail = input.userEmail; // Extract Email

                // Skip processing if either ID or Email is missing
                if (String.isBlank(docuSignUserId) && String.isBlank(userEmail)) {
                    System.debug(' Missing DocuSign User ID or Email. Skipping.');
                    continue;
                }

                // Check if the user has active envelopes (not completed)
                Boolean hasEnvelopes = checkUserHasEnvelopes(docusignAccountId, userEmail,docuSignUserId);

                if (!hasEnvelopes) {
                    // Call deletion API since no active envelopes found
                    callDeleteUserAPI(docusignAccountId, docuSignUserId);
                } else {
                    // Create transaction record to notify envelope transfer is needed
                    String message = system.label.Docusign_Custom_message+docuSignUserId+', Email-'+userEmail;
                    ProcessTransaction__c pt = UtilityController.createProcessTransactionRecord(
                        'Docusign User deactivation', null, 'Transfer Docusign Envelops', null);
                    pt.Solution__c = message;   
                    transactionsToInsert.add(pt); // Add to list for bulk insert
                }
            }

            // Insert transaction records if allowed and not empty
            if (!transactionsToInsert.isEmpty()) {
                 insert Security.stripInaccessible(AccessType.CREATABLE,transactionsToInsert).getRecords();
            }

        } catch (Exception e) {
            // Log any unexpected exception
            System.debug('Exception during deactivation for user ' + e.getMessage());
        }
    }
    /*
	 *   Method      :checkUserHasEnvelopes
	 *   Purpose     :Checks whether user has envelopes with status other than "completed".
	 */
    private static Boolean checkUserHasEnvelopes(String accountId, String userEmail, String userId) {
        // Calculate date 46 days ago
        DateTime fortysixDaysAgo = System.now().addDays(-46);
        String fromDate = fortysixDaysAgo.formatGmt('yyyy-MM-dd');
        List<ProcessTransaction__c> transactionsToInsert = new List<ProcessTransaction__c>();
         String endpointUrl ='callout:DocuSignBF/restapi/v2.1/accounts/' + accountId +
         '/envelopes?from_date=' + fromDate + '&user_id='+userId;
        
        // Prepare GET request
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpointUrl);
        req.setMethod('GET');

        Http http = new Http();
        try {
            // Send request and receive response
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                // Parse response to extract envelope data
                Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                 System.debug('result: ' + result + res.getBody());
                List<Object> envelopes = (List<Object>) result.get('envelopes');

                // No envelopes found
                if (envelopes == null || envelopes.isEmpty()) {
                    return false;
                }

                Integer activeEnvelopeCount = 0;

                // Loop through envelopes and count non-completed ones
                for (Object obj : envelopes) {
                        activeEnvelopeCount++;
                }
                system.debug('activeEnvelopeCount'+activeEnvelopeCount);
                // Return true if at least one active envelope exists
                return activeEnvelopeCount > 0;
            }else{              
                return true;
            }
        } catch (Exception e) {
            // Log envelope retrieval failure
             transactionsToInsert.add(UtilityController.createProcessTransactionRecord(
                        'Docusign User deactivation', e.getMessage(), null, null));   
             insert Security.stripInaccessible(AccessType.CREATABLE,transactionsToInsert).getRecords();
            System.debug('Error retrieving envelopes for ' + userEmail + ': ' + e.getMessage());
        }

        // Return false if error or no active envelopes
        return false;
    }
    /*
	 *   Method      :callDeleteUserAPI
	 *   Purpose     :Deletes a user from DocuSign using Admin API.
	 */
    private static void callDeleteUserAPI(String accountId, String userId) {
        List<ProcessTransaction__c> transactionsToInsert = new List<ProcessTransaction__c>();
        // Construct DELETE endpoint URL
        String endpointUrl = 'callout:DocuSignBF/restapi/v2.1/accounts/' + accountId + '/users';

        // Create payload to specify user to delete
        List<Map<String, String>> usersToClose = new List<Map<String, String>>();
        usersToClose.add(new Map<String, String>{ 'userId' => userId });

        // Wrap payload in request body
        Map<String, Object> requestBodyMap = new Map<String, Object>{ 'users' => usersToClose };
        String requestBody = JSON.serialize(requestBodyMap);

        // Setup DELETE request
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpointUrl);
        req.setMethod('DELETE');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(requestBody);

        Http http = new Http();
        try {
            // Send deletion request
            HttpResponse res = http.send(req);
            Integer statusCode = res.getStatusCode();

            // Confirm deletion success or log failure
            if (statusCode == 200 || statusCode == 204) {
                System.debug('User ' + userId + ' deactivated successfully.');
            } else {
                System.debug('Failed to deactivate user ' + userId + '. Status: ' + statusCode + ', Response: ' + res.getBody());
            }
        } catch (Exception e) {
             transactionsToInsert.add(UtilityController.createProcessTransactionRecord(
                        'Docusign User deactivation', e.getMessage(), null, null));   
             insert Security.stripInaccessible(AccessType.CREATABLE,transactionsToInsert).getRecords();
            // Log any exception during deletion
            System.debug('Exception during deactivation for user ' + userId + ': ' + e.getMessage());
        }
    }
}