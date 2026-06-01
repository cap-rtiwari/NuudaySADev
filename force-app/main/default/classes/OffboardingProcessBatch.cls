/**********************************************************
Author: Abhilash P G
Date: 31 Jan 2022
Description: This batch class sends the chatter message to Account manager 45 days
			 before Contract enddate and an Offboarding letter 30 days before enddate.
**********************************************************/
public class OffboardingProcessBatch implements Database.Batchable<sObject>{
    
    Date endDate45Days = Date.today().addDays(45);    
    Date endDate30Days = Date.today().addDays(30);
	
    // start() : Get all the Contract records 30 days/45 days before Contract Enddate date and having the below mentioned 
    // 			 filter criteria.
    public Database.QueryLocator start(Database.BatchableContext bc){
        // Recordtype of Contract should be an Operator Contract-
        Id contractRecType = Schema.SObjectType.Contract.getRecordTypeInfosByDeveloperName().get('Operator_Contract_Type').getRecordTypeId();
        // Status of Contract should be Active,Expired or Terminated.
        List<String> statusList = new List<String>{'Active','Terminated','Expired'};
        // Segment Level 2 value of the Account should be Enterprise.
        String enterpriseSegmentLevel2 = 'KA';
        // Construct the query.
        String query;
        Date OffboardingEndDateStart = Date.valueOf(Label.OffboardingBatchDate);
        query = 'SELECT Id,Name,ContractNumber,EndDate,Account.OwnerId,Account.Owner.FirstName,Account.Owner.LastName,Account.Name,Offboarding_chatter_message_posted__c FROM Contract WHERE Account.Segment_Level2__c =:enterpriseSegmentLevel2 AND RecordtypeId =:contractRecType AND Total_Contract_Value__c > 10 AND Status IN :statusList AND Offboarding_letter_Suppressed__c = false AND Offboarding_letter_send_to_Customer__c = false AND EndDate <=:endDate45Days AND EndDate > :OffboardingEndDateStart';
        
        return Database.getQueryLocator(query);
    }
    
    // execute() : Perform the different actions on the Contract record that are filtered in the start method.
    
	public void execute(Database.BatchableContext BC, List<Contract> scope){
        List<Contract> contract45DaysBeforeExpiry = new List<Contract>();
        List<Contract> contract30DaysBeforeExpiry = new List<Contract>();
        // Filter the Contract record that are 30 days and 45 days before Enddate.
        for(Contract c :scope){
            if(c.EndDate <= endDate45Days && !c.Offboarding_chatter_message_posted__c){
                contract45DaysBeforeExpiry.add(c);
            } 
            if(c.EndDate <= endDate30Days){
                contract30DaysBeforeExpiry.add(c);
            }
        }
        // Call the method to perform action on records 45 days before enddate.
        if(contract45DaysBeforeExpiry.size() > 0){
           performAction45DaysBeforeExpiry(contract45DaysBeforeExpiry); 
        }
        // Call the method to perform action on records 30 days before enddate.
        if(contract30DaysBeforeExpiry.size() > 0){
           performAction30DaysBeforeExpiry(contract30DaysBeforeExpiry);   
        }
    } 
    
    // finish() : No action.
    public void finish(Database.BatchableContext BC){
    }
    
    
    // Method to perform action on Contract records 45 days before Enddate.
    // Action: A chatter message to the Account owner alerting him that the Contract is going to expire in 6 weeks.
    public void performAction45DaysBeforeExpiry(List<Contract> contract45DaysList){
        List<FeedItem> fiList = new List<FeedItem>();
        List<Contract> updateContractList = new List<Contract>();
        for(Contract c :contract45DaysList){
             // Construct the chatter message.
            // String body = 'Hej ' + c.Account.Owner.FirstName + ' '+ c.Account.Owner.LastName + ', din kunde '+ c.Account.Name +' kontrakt ' + c.Name + '(' +c.ContractNumber + ') udløber om 6 uger. Om 2 uger vil ' + c.Account.Name + ' modtage et varslingsbrev om, at deres kontraktforhold ophører. Du vil blive kontaktet af BCM inden offboarding sættes i gang. Hvis ny kontrakt ER vundet OG underskrevet, kan du undertrykke brevet via Kontraktsiden.';
           // NPSW-13423  
            String body = 'Hej ' + c.Account.Owner.FirstName + ' '+ c.Account.Owner.LastName + ', din kunde '+ c.Account.Name +' kontrakt ' + c.Name + '(' +c.ContractNumber + ') udløber om 6 uger. Om 2 uger vil ' + c.Account.Name + ' modtage et varslingsbrev om, at deres kontraktforhold ophører. Hvis ny kontrakt ER vundet OG underskrevet, kan du undertrykke brevet via Kontraktsiden.';
            FeedItem post = new FeedItem();
            post.ParentId = c.Account.OwnerId;
            post.Body = body;
            fiList.add(post);
            
            // Check the field 'Offboarding letter send to Customer' on these Contract records.
            c.Offboarding_chatter_message_posted__c = true;
            updateContractList.add(c);
        }
        UtilityController.insertSObjectRecords(fiList,'Offboarding Chatter 45 days', false);
        
        //Update the Contract records.
        UtilityController.updateSObjectRecords(updateContractList,'Offboarding Contract update 45 days', false);
    }
    
    // Method to perform action on Contract records 30 days before Enddate.
    // Actions: 1) Chatter message to Account manager that an Offboarding letter is sent to Customer.
    // 			2) Offboarding letter sent to common mailbox(prints them and send to customer) and the letter is attached as pdf under Contract.
    // 			3) Update the Contract record. Set the field 'Offboarding letter send to Customer' to true.
    public void performAction30DaysBeforeExpiry(List<Contract> contract30DaysList){
        List<FeedItem> fiList = new List<FeedItem>();
        List<Id> contractIdList = new List<Id>();
        List<Contract> updateContractList = new List<Contract>();
        for(Contract c :contract30DaysList){
            contractIdList.add(c.Id);
            // Construct the chatter message
          /*  String body = 'Hej ' + c.Account.Owner.FirstName + ' ' + c.Account.Owner.LastName +
                    ' , din kunde ' + c.Account.Name + ' kontrakt ' + c.Name + '(' + c.ContractNumber +
                    ') udløber om 4 uger. Vi afsender derfor et varslingsbrev om, at deres kontraktlige forhold ophører.\n' +
                    'Kan offboardingen sættes igang eller er der igangværende genforhandlinger? Hvis genforhandlinger pågår, kom gerne med en dato på, hvornår disse forventes afsluttet.\n' +
                    'Hvis I har en ny underskrevet kontrakt, bedes denne uploadet til Salesforce ved lejlighed.';
            */
            // NPSW-13423 
            String body = 'Hej ' + c.Account.Owner.FirstName + ' ' + c.Account.Owner.LastName + ' , din kunde ' + c.Account.Name + ' kontrakt ' + c.Name + '(' + c.ContractNumber + ') udløber om 4 uger. Vi afsender derfor et varslingsbrev om, at deres kontraktlige forhold ophører.';                    

FeedItem post = new FeedItem();
            post.ParentId = c.Account.OwnerId;
            post.Body = body;
            fiList.add(post);
            
            // Check the field 'Offboarding letter send to Customer' on these Contract records.
            c.Offboarding_letter_send_to_Customer__c = true;
            updateContractList.add(c);
        }
        UtilityController.insertSObjectRecords(fiList,'Offboarding Chatter 30 days', false);
        
        // Send Offboarding letter and attach the letter on Contract record under Files.
        OffboardingLetterController.sendOffboardingEmail(contractIdList);
        
        //Update the Contract records.
        UtilityController.updateSObjectRecords(updateContractList,'Offboarding Contract update 30 days', false);
    }
}