/*
@author Chaitali Mistry
    Date    30/12/2024
    Purpose This class is Queueable class used to send email messages to contacts when customer opt In/out for Email.
*/
public class EmailProcessingQueueable implements Queueable {
    private Set<Id> contactIdsToProcess;
    private Boolean isChecked;
        
    public EmailProcessingQueueable(Set<Id> contactIds, Boolean checkboxState) {
        this.contactIdsToProcess = contactIds;
        this.isChecked = checkboxState;
    }

    public void execute(QueueableContext context) {
        List<Contact> contactsToProcess = [
            SELECT Id, Email FROM Contact WHERE Id IN :contactIdsToProcess AND Email != NULL AND EmailBouncedDate = NULL
        ];

        if (contactsToProcess.isEmpty()) {
            return;
        }

        List<Messaging.SingleEmailMessage> emailMessages = new List<Messaging.SingleEmailMessage>();
        List<EmailMessage> emailMessageRecords = new List<EmailMessage>();

        // Select appropriate email template
        Id templateId;
        if (isChecked) {
            templateId = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'Permission_Acceptance_Email' LIMIT 1].Id;
        } else {
            templateId = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'Permission_Disapproval_Email' LIMIT 1].Id;
        }

        Id orgWideEmailId = [SELECT Id FROM OrgWideEmailAddress WHERE Address = : System.Label.Erhverv_Default_Email_Sender_Address LIMIT 1].Id;
		

        for (Contact con : contactsToProcess) {
            // Create the email alert
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setTemplateId(templateId);
            email.setTargetObjectId(con.Id);
            //email.setSaveAsActivity(false);
            email.setOrgWideEmailAddressId(orgWideEmailId); // Ensure the organization-wide email address is used
            emailMessages.add(email);

            // Create the EmailMessage record
            EmailMessage emailMsg = new EmailMessage();
            emailMsg.ToAddress = con.Email;
            emailMsg.RelatedToId = con.Id;
            emailMsg.Status = '3'; // Draft status
            emailMessageRecords.add(emailMsg);
        }

        // Send Emails
        if (!emailMessages.isEmpty()) {
            try{
                Messaging.sendEmail(emailMessages);
            }catch (EmailException e) {
            // Handle the email exception
            System.debug('Failed to send email: ' + e.getMessage());
        }catch (Exception ex) {
            // Handle any other exceptions
            System.debug('An unexpected error occurred: ' + ex.getMessage());
        }
        }
    }
}