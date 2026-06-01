public class CDLNotificationHandler {
    // 5G & Advanced Services (SFT-8665)

    public static void handle5GAdvanceDocs(Map < Id, Id > quoteDocMap) {
        String X5GAdvanceDoc = Label.X5GAdvanceServicesName;
        String X5GAdvanceDocWild = '%'+X5GAdvanceDoc+'%';
        String owa = Label.Erhverv_Default_Email_Sender_Address;
        String emailTemplateDeveloperName = Label.X5gAdvanceEmailTemplate;
        String userIdsLabel = Label.X5GAndvanceToAddress;
        String userCCIdsLabel = Label.X5GAndvanceCCAddress;

        try {
            EmailTemplate et = [
                SELECT Id, DeveloperName
                FROM EmailTemplate
                WHERE DeveloperName =: emailTemplateDeveloperName
                LIMIT 1
            ];

            OrgWideEmailAddress owea = [
                SELECT Id, Address
                FROM OrgWideEmailAddress
                WHERE Address =: owa
                LIMIT 1
            ];
            // --- Pull Quotes (1 query) ---
            List < SBQQ__Quote__c > quotes = [
                SELECT Id, Primary_Contact__c
                FROM SBQQ__Quote__c
                WHERE Id IN: quoteDocMap.keySet()
            ];
            System.debug('Quotes size: ' + quotes.size());

            //String owea = Label.Erhverv_Default_Email_Sender_Address;
            String emailTemplate = Label.X5gAdvanceEmailTemplate;
            String userIds = Label.X5GAndvanceToAddress;
            String trimUser = null;
            String trimUserCC = null;

            List < String > recipientsList = new List < String > ();
            List < String > ccRecipientsList = new List < String > ();
            if (userIds.contains(',')) {
                recipientsList = userIds.split(',');
            } else {
                trimUser = userIds.trim();
                recipientsList.add(trimUser);
            }
            System.debug('recipientsList' + recipientsList);
            // --- Fetch all latest ContentVersion records in one go ---
            // quoteDocMap holds QuoteId -> ContentDocumentId
            // 
            
            if (userCCIdsLabel.contains(',')) {
                ccRecipientsList = userCCIdsLabel.split(',');
            } else {
                trimUserCC = userCCIdsLabel.trim();
                ccRecipientsList.add(trimUserCC);
            }
            System.debug('recipientsList' + recipientsList);
            Set < Id > contentDocumentIds = new Set < Id > (quoteDocMap.values());
            Map < Id, ContentVersion > docIdToLatestVersion = new Map < Id, ContentVersion > ();
            if (!contentDocumentIds.isEmpty()) {
                for (ContentVersion cv: [
                        SELECT ContentDocumentId, Title, FileExtension, VersionData, IsLatest
                        FROM ContentVersion
                        WHERE ContentDocumentId IN: contentDocumentIds
                        AND Title like : X5GAdvanceDocWild
                    ]) {
                    // Keep the latest version per ContentDocumentId
                    docIdToLatestVersion.put(cv.ContentDocumentId, cv);
                }
            }
            System.debug(docIdToLatestVersion);
            // --- Construct emails (no SOQL in loop) ---
            List < Messaging.SingleEmailMessage > emailList = new List < Messaging.SingleEmailMessage > ();

            for (SBQQ__Quote__c quote: quotes) {
                Id contentDocumentId = quoteDocMap.get(quote.Id);

                ContentVersion cv = docIdToLatestVersion.get(contentDocumentId);


                // Build attachment
                Messaging.EmailFileAttachment att = new Messaging.EmailFileAttachment();
                String fileName = cv.Title + (cv.FileExtension != null ? '.' + cv.FileExtension : '');
                att.setFileName(fileName);
                att.setBody(cv.VersionData);

                // Build email
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setTemplateId(et.Id);
                mail.setWhatId(quote.Id);
                mail.setTargetObjectId(quote.Primary_Contact__c);
                mail.setTreatTargetObjectAsRecipient(false); // use ToAddresses instead
                mail.setOrgWideEmailAddressId(owea.Id);
                mail.setToAddresses(recipientsList);
                mail.setccAddresses(ccRecipientsList);
                mail.setSaveAsActivity(true);
                mail.setFileAttachments(new List < Messaging.EmailFileAttachment > {
                    att
                });

                emailList.add(mail);
                System.debug('emailList' + emailList);
            }

            if (!emailList.isEmpty()) {
                Messaging.sendEmail(emailList);
            } else {
                System.debug('emailList is empty. Nothing to send.');
            }

        } catch (Exception e) {
            insert UtilityController.createProcessTransactionRecord(
                '5g Advanced Email Notification Error - CDLNotificationHandler',
                e.getMessage(),
                String.valueOf(e.getLineNumber()),
                null
            );
        }
    }



    public static void handleMSProductsDocs(List < Id > quoteIds) {
        // Step 1: Query all Quotes with the checkbox true
        List < SBQQ__Quote__c > quotes = [
            SELECT Id, SBQQ__Opportunity2__c, MSProductQuote__c
            FROM SBQQ__Quote__c
            WHERE Id IN: quoteIds AND MSProductQuote__c = true
        ];
        List < Id > oppIds = new List < Id > ();
        for (SBQQ__Quote__c q: quotes) {
            oppIds.add(q.SBQQ__Opportunity2__c);
        }
        List < Opportunity > opps = new List < Opportunity > ();
        for (Opportunity opp: [
                SELECT id, OwnerId
                FROM Opportunity
                WHERE Id IN: oppIds
            ]) {
            opps.add(opp);
        }
        CustomNotificationType type = [Select Id from CustomNotificationType where DeveloperName = 'Standard_Desktop_And_Mobile_Custom_Notification'];
        String userIds = Label.MsNotificationUsers; 

        List < String > userIdList = userIds.split(',');
        Set < String > userIdSet = new Set < String > (userIdList);

        for (Opportunity o: opps) {
            userIdSet.add(o.ownerId);
            Messaging.CustomNotification customNotificationObj = new Messaging.CustomNotification();
            customNotificationObj.setBody(Label.MsNotificationBody);
            customNotificationObj.setTitle(Label.MsNotificationTitle);
            customNotificationObj.setNotificationTypeId(type.Id);
            customNotificationObj.setsenderId(UserInfo.getUserId());
            customNotificationObj.setTargetId(o.Id);
            customNotificationObj.send(userIdSet);
        }
    }
}