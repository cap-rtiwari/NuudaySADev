/**************************************************************
Author: Uday Kumar Karekallu
Date: 07 Oct 2020
Release: SFSC - Sprint 10
Version 1: Sprint-24 Abhilash P G
Description: Controller class to send the email notification on the renegotiation Opportunity creation to the Account manager
             and Netdesign acc manager when it is a Netdesign Contract.
**************************************************************/

public class RenegotiationOpportunityNotificationCtrl {
    
    @InvocableMethod
    public static void sendRenegotiationOpportunityNotification(List<String> OpportunityId){
        
        // get more Opportunity detail from the Id coming from the flow Create negotiation Opportunity
        List<Opportunity> oppList= [SELECT Id,Account.Name,AccountId,Account.Owner.Email,Account.OwnerId, Contract_Number__c 
                                    FROM OPPORTUNITY 
                                    WHERE Id =: OpportunityId[0] LIMIT 1];   
        
        if(!oppList.isEmpty()){

            List<String> netdesignManagerEmails = new List<String>();
            Opportunity RenegotiationOpp = oppList[0];
            String contractNumber = '00'+ RenegotiationOpp.Contract_Number__c;
            // Check if the contract is a Netdesign Contract.
            List<Contract> contractList = [Select Id, Recordtype.DeveloperName,AccountId
                                           From Contract 
                                           Where ContractNumber = :contractNumber
                                           AND Recordtype.DeveloperName = 'NetDesign_Contracts'];
            // if the contract is a Netdesign Contract, then get the Netdesign account manager from the Account team.
            if(!contractList.isEmpty()){
		        List<AccountTeamMember> accTeamMemList = [Select Id,TeamMemberRole,User.Email From AccountTeamMember 
                                                          Where AccountId = :contractList[0].AccountId and TeamMemberRole = 'Netdesign Account Manager'];
                for(AccountTeamMember atm :accTeamMemList){
                    netdesignManagerEmails.add(atm.User.Email);
                }
            }       
                       
            try{
                EmailTemplate template=  [SELECT Id FROM EmailTemplate WHERE DeveloperName='Renegotiation_Opportunity_from_expiry_Contract'];
                List<OrgWideEmailAddress> oweaList = [Select Id,Address 
                                                      From OrgWideEmailAddress 
                                                      Where Address = 'tdcerhverv@tdc.dk' LIMIT 1];
                
                //Getting contact record as it is mandatory while using template to send Mailmessage
                Contact c = [Select Id from Contact where Email <> null AND AccountId =: oppList[0].AccountId LIMIT 1];
                
                // Send the email notification to the Account manager and netdesign account manager if any.
                Messaging.SingleEmailMessage semail = new Messaging.SingleEmailMessage();
                List<String> sendEmailList = new List<String>{oppList[0].Account.Owner.Email};
                if(!netdesignManagerEmails.isEmpty()){
                    sendEmailList.addAll(netdesignManagerEmails);
                }
                semail.setToAddresses(sendEmailList);  
                semail.setTemplateId(template.Id);
                if (oweaList.size() > 0){
                    semail.setOrgWideEmailAddressId(oweaList[0].Id); 
                }
                semail.setWhatId(oppList[0].Id);
                semail.setTreatTargetObjectAsRecipient(false);
                semail.setTargetObjectId(c.Id);
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] {semail}); 
                
            }catch(exception e){
                ProcessTransaction__c  pt = UtilityController.createProcessTransactionRecord('Renegotiation Email not triggered',e.getMessage(),String.valueOf(e.getLineNumber()),null);
                Insert pt;
            }
        }
        
    } 
}