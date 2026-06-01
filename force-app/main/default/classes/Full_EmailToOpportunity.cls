/*
*   @author Srinath Vallab(Accenture)
*   Date    27/7/2019
*   Purpose This is an email service to handle emails from whole sale to Salesforce.
*/
global with sharing class Full_EmailToOpportunity implements Messaging.InboundEmailHandler{
    
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.inboundEmail email, 
                                                        Messaging.InboundEnvelope env){

        // Create an InboundEmailResult object for returning the result of the 
        // Apex Email Service
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();

        String myPlainText= '';

        // Add the email plain text into the local variable 
        myPlainText = email.plainTextBody;
        system.debug('myPlainText:::'+myPlainText);
        system.debug('email:::'+email);
        try{
            Integer threadIdStartIndex = email.plainTextBody.lastIndexOf('ref_:');
            system.debug('threadIdStartIndex :::::'+threadIdStartIndex );
            String threadId = email.plainTextBody.subString(threadIdStartIndex ,threadIdStartIndex +41); 
            system.debug('threadId :::::'+threadId );
            pattern myPattern = pattern.compile('ref_:([a-zA-Z0-9]{15})\\.([a-zA-Z0-9]{15}):_ref'); 
            matcher myMatcher = myPattern.matcher(threadId );

            if(myMatcher.matches()){  
                String orgId = Id.valueOf(myMatcher.group(1));
                
                String oppId = Id.valueOf(myMatcher.group(2));
                system.debug('orgId::::'+orgId);
                system.debug('oppId ::::'+oppId);
                system.debug('UserInfo.getOrganizationId::::'+UserInfo.getOrganizationId());
                //Verifying if the org id is matching
                if(UserInfo.getOrganizationId().equals(orgId)){
                    //Org id matched
                    EmailMessage emailMsg = new EmailMessage(FromAddress = email.fromAddress,
                        FromName = email.fromName,//'Inter Quotes',
                        ToAddress = 'nordicsales@tdc.dk',//email.toAddresses[0],
                        Subject = email.subject,
                        TextBody = email.plainTextBody,
                        HtmlBody = email.htmlBody,
                        relatedToId = oppId,
                        status = '3'
                    ); 
                    insert emailMsg;
                    system.debug('emailMsg Id:::'+emailMsg.Id);
                    //Handling the Attachments on the email
                    list<ContentVersion> conVersionList = new list<ContentVersion>();
                    
                    //Handling the binary Attachments on the email
                    if(email.binaryAttachments != null){
                        for (Messaging.Inboundemail.BinaryAttachment bAttachment : email.binaryAttachments) {
                            system.debug('bAttachment.fileName:::'+bAttachment.fileName);
                            ContentVersion conVer = new ContentVersion();
                            conVer.ContentLocation = 'S'; // S specify this document is in SF, use E for external files
                            conVer.PathOnClient = bAttachment.fileName; // The files name, extension is very important here which will help the file in preview.
                            conVer.Title = bAttachment.fileName; // Display name of the files
                            conVer.VersionData = bAttachment.body; // converting your binary string to Blog
                            conVersionList.add(conVer);
                        }
                    }
                    if(email.textAttachments !=null){
                        for (Messaging.Inboundemail.TextAttachment tAttachment : email.textAttachments) {
                            system.debug('tAttachment.fileName:::'+tAttachment.fileName);
                            ContentVersion conVer = new ContentVersion();
                            conVer.ContentLocation = 'S'; // S specify this document is in SF, use E for external files
                            conVer.PathOnClient = tAttachment.fileName; // The files name, extension is very important here which will help the file in preview.
                            conVer.Title = tAttachment.fileName; // Display name of the files
                            conVer.VersionData = Blob.valueOf(tAttachment.body); // converting your binary string to Blog
                            conVersionList.add(conVer);
                        }
                    }
                    if(!conVersionList.isEmpty()){
                        insert conVersionList;
                    }

                    // First get the content document Id from ContentVersion
                    list<ContentVersion> insertedConversionList = [SELECT ContentDocumentId FROM ContentVersion WHERE Id IN :conVersionList];
                    list<ContentDocumentLink> contentDocsToInsert = new list<ContentDocumentLink>();
                    for(ContentVersion conVersion: insertedConversionList){
                        ContentDocumentLink cDe = new ContentDocumentLink();
                        cDe.ContentDocumentId = conVersion.ContentDocumentId;
                        cDe.LinkedEntityId = oppId; // you can use objectId,GroupId etc
                        cDe.ShareType = 'V'; // Inferred permission, checkout description of ContentDocumentLink object for more details
                        //cDe.Visibility = 'InternalUsers';
                        contentDocsToInsert.add(cDe);

                        ContentDocumentLink cDe2 = new ContentDocumentLink();
                        cDe2.ContentDocumentId = conVersion.ContentDocumentId;
                        cDe2.LinkedEntityId = emailMsg.Id; // you can use objectId,GroupId etc
                        cDe2.ShareType = 'V'; // Inferred permission, checkout description of ContentDocumentLink object for more details
                        //cDe2.Visibility = 'InternalUsers';
                        contentDocsToInsert.add(cDe2);
                    }
                    if(!contentDocsToInsert.isEmpty()){
                        insert contentDocsToInsert;
                    }
                    
                    list<Opportunity> currentOpportunity = [SELECT Id,ownerId,Opportunity_Number__c
                                                            FROM Opportunity
                                                            WHERE Id =:oppId];
                    //Creating chatter message for the owner of the opportunity.
                    ConnectApi.FeedItemInput feedItemInput = new ConnectApi.FeedItemInput();
                    ConnectApi.MentionSegmentInput mentionSegmentInput = new ConnectApi.MentionSegmentInput();
                    ConnectApi.MessageBodyInput messageBodyInput = new ConnectApi.MessageBodyInput();
                    ConnectApi.TextSegmentInput textSegmentInput = new ConnectApi.TextSegmentInput();

                    messageBodyInput.messageSegments = new List<ConnectApi.MessageSegmentInput>();
                    textSegmentInput.text = 'There is a new email with subject "'+email.subject+'" on your Opportunity "'+currentOpportunity[0].Opportunity_Number__c+'"';
                    messageBodyInput.messageSegments.add(textSegmentInput);
                    feedItemInput.body = messageBodyInput;
                    feedItemInput.feedElementType = ConnectApi.FeedElementType.FeedItem;
                    feedItemInput.subjectId = currentOpportunity[0].ownerId;//oppId;
                    if(!Test.isRunningTest()){
                        ConnectApi.FeedElement feedElement = ConnectApi.ChatterFeeds.postFeedElement(Network.getNetworkId(), feedItemInput);
                    }
                    
                }
            }
        }
        catch (QueryException e) {
            System.debug('Query Issue: ' + e);
        }

        // Set the result to true. No need to send an email back to the user 
        // with an error message
        result.success = true;

        // Return the result for the Apex Email Service
        return result;
    }
}