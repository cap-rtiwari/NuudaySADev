/**
*  @description       : Expose a REST endpoint with a POST service to allow RPA to deliver their entire JSON structure as the request body
*  @author            : Manas Behera
*  Developer                        Date                Description
    xiaoxi.a.liu@accenture.com      12/May/2023         Method doPatch() modified to accommondate the request of adding Opportunity recordType 'Enterprise_Sales' to matching recordtype ids 
                                                        and comparing with chosen Opportunity
   -----------------------          -------------       ----------------

*/

@RestResource(urlMapping='/salesregistration/v1/*')
global without sharing class OpportunitySalesRegistration {
  
    @HttpPost
    global static void doPost(){ 
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String jsonString = body.toString();
        
        //Map the JSON to Opportunity Wrapper
        OpportunityWrapper opportunityWrapper =new OpportunityWrapper();     
        opportunityWrapper = opportunityWrapper.parse(jsonString);
        
        //Create Opportunity Process
        List<Opportunity> opportunityList = new List<Opportunity>();
        Opportunity opportunity = new Opportunity();
        
        Id documentId;
        Database.SaveResult[] opportunityLineItemListInsertResult;
        Database.SaveResult[] opportunityListInsertResult;
        Database.SaveResult[] opListUpdateResult;
        
        Id accountId=UtilityController.getAccountIdByKisNumber(String.valueOf(opportunityWrapper.kisNumber));
        // Insert Opportunity;
        if(accountId!= null){
            Id priceBookId =[select id  from Pricebook2 where name ='Standard Price Book'].Id;
            opportunityList= OpportunitySalesRegController.createOpportunity(opportunityWrapper.opportunityName,priceBookId ,accountId);
            opportunityListInsertResult=UtilityController.insertSObjectRecords(opportunityList, 'SalesRegistration Opportunity Insert' ,true);      
            // Insert Opportunity Line Item;
            List<OpportunityLineItem > opportunityLineItemList= new List<OpportunityLineItem >();
            opportunityLineItemList.clear(); 
            opportunityLineItemList=OpportunitySalesRegController.createOpportunityLineItem(opportunityWrapper.OppoProductLine ,opportunityList[0],priceBookId);
           
            //  Insert Opportunity LineItem     
            if(opportunityLineItemList.size()==opportunityWrapper.OppoProductLine.size() && opportunityLineItemList.size()>0){
                opportunityLineItemListInsertResult=UtilityController.insertSObjectRecords(opportunityLineItemList, 'SalesRegistration OpportunityLineItem Insert' ,true);
                
                List<Opportunity> updateOpportunityList = OpportunitySalesRegController.updateOpportunity(opportunityList[0],opportunityWrapper.mid);
                // Update Opportunity Stage and Owner 
                opListUpdateResult=UtilityController.updateSObjectRecords(updateOpportunityList, 'SalesRegistration Opportunity Update' ,true);
                // Insert Attachment 
                if(opportunityWrapper.fileName != null || opportunityWrapper.base64String  != null){
                    documentId= UtilityController.uploadBase64FileToObject(opportunityList[0].Id, opportunityWrapper.base64String, opportunityWrapper.fileName);
                }
                
                if(opListUpdateResult[0].isSuccess() && opportunityLineItemListInsertResult[0].isSuccess() && opportunityListInsertResult[0].isSuccess()){
                    UtilityController.Response responseBody = new UtilityController.Response();
                    responseBody = UtilityController.convertSaveResultToResponseObject(opportunityListInsertResult[0]);
                    Map<String, Object> mapJSON = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(responseBody));
                    mapJSON.put('FileAttached',documentId!=null ? true: false);
                    UtilityController.createJSONRestResponse(200, JSON.serialize(mapJSON));
                }
            }
        }
        else {
            UtilityController.createJSONRestResponse(404, JSON.serialize('Account with Kis Number value : '+ opportunityWrapper.kisNumber +' not found'));
        }
    }
 
    
    @HttpPatch
    global static void doPatch(){
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String jsonString = body.toString();
        OpportunityUpdateWrapper opportunityUpdateWrapper = new OpportunityUpdateWrapper();     
        opportunityUpdateWrapper = opportunityUpdateWrapper.parse(jsonString);
        RestResponse standardResponse = RestContext.response;
        Id documentId;
        Database.SaveResult[] opportunityLineItemListInsertResult;
        Database.SaveResult[] opListUpdateResult;
        List<OpportunityLineItem > opportunityLineItemList= new List<OpportunityLineItem >();
        List<Opportunity> opportunityList = [select Id, Closed__c, WOW_Categorization__c, RecordTypeId from Opportunity where Id= :opportunityUpdateWrapper.recordId LIMIT 1]; 
        
        if(opportunityList.isEmpty()){  
            UtilityController.createJSONRestResponse( 404, 'No record was found with the following Id: ' + opportunityUpdateWrapper.recordId);
        } else { 
            Opportunity opp = opportunityList[0];
            Id productNumberId;
            Id pricebookEntryId;
            // [ACN20230512] START: below lines are added to get matching recordtype ids from Opportunity, and compare if chosen Opportunity's recordtype id is matched
            Id deafultRecordType = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Default_Record_Type').getRecordTypeId();
            Id enterpriseSalesRecordType = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Enterprise_Sales').getRecordTypeId();
            List<String> lstMatchingId = new List<String>{deafultRecordType, enterpriseSalesRecordType};
            Boolean isRecordTypeMatching = lstMatchingId.contains(opp.RecordTypeId);
            // Boolean isRecordTypeMatching = OpportunitySalesRegController.isOpportunityIdRecordTypeMatch(opportunityUpdateWrapper.recordId, 'Default_Record_Type');
            // [ACN20230512] END: below lines are added to get matching recordtype ids from Opportunity, and compare if chosen Opportunity's recordtype id is matched
			           
            if(!opp.Closed__c && isRecordTypeMatching && opp.WOW_Categorization__c != 'Non-standard'){
                List<OpportunityLineItem> oppLineItemList = [Select Id from OpportunityLineItem where OpportunityId =:opportunityUpdateWrapper.recordId];
                
                Id standardPricebook2Id;
                if (Test.isRunningTest()) {
                    standardPricebook2Id = Test.getStandardPricebookId();
                } else {
                    standardPricebook2Id = [Select Id, Name, CreatedDate, IsActive  From PriceBook2 where IsStandard=True LIMIT 1].Id;
                }
                
                if(oppLineItemList.size()>0 ){
                    UtilityController.deleteSObjectRecords(oppLineItemList,'Deletion of OpportunityLineItem by BluePrismUser',true);
                    //New OpportunityLine Item insert on Opportunity 
                    opportunityLineItemList.clear();
                    if(opportunityUpdateWrapper.OppoProductLine.size()>0){
                        opportunityLineItemList = OpportunitySalesRegController.createOpportunityLineItem(opportunityUpdateWrapper.OppoProductLine , opp, standardPricebook2Id);
                    }
                } else {
                    //New OpportunityLine Item insert on Opportunity 
                    opportunityLineItemList.clear();
                    if(opportunityUpdateWrapper.OppoProductLine.size()>0){
                       opportunityLineItemList = OpportunitySalesRegController.createOpportunityLineItem(opportunityUpdateWrapper.OppoProductLine , opp, standardPricebook2Id);
                    }
                }               
                if(opportunityLineItemList.size() > 0) {
                    //  Insert Opportunity LineItem    
                    if(opportunityLineItemList.size()==opportunityUpdateWrapper.OppoProductLine.size() && opportunityLineItemList.size()>0){
                       
                        opportunityLineItemListInsertResult=UtilityController.insertSObjectRecords(opportunityLineItemList, 'SalesRegistration OpportunityLineItem Insert' ,true);
                        List<Opportunity> updateOpportunityList = OpportunitySalesRegController.updateOpportunity(opportunityList[0],opportunityUpdateWrapper.mid);
                        // Update Opportunity Stage and Owner 
                        opListUpdateResult=UtilityController.updateSObjectRecords(updateOpportunityList, 'SalesRegistration Opportunity Update' ,true);
                        // Insert Attachment 
						if(opportunityUpdateWrapper.fileName != null && opportunityUpdateWrapper.base64String  != null){
                            documentId= UtilityController.uploadBase64FileToObject(opportunityList[0].Id, opportunityUpdateWrapper.base64String, opportunityUpdateWrapper.fileName);
                        } 
                        if(opListUpdateResult[0].isSuccess() && opportunityLineItemListInsertResult[0].isSuccess() ){
                            UtilityController.Response responseBody = new UtilityController.Response();
                            responseBody = UtilityController.convertSaveResultToResponseObject(opListUpdateResult[0]);
                            Map<String, Object> mapJSON = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(responseBody));
                            mapJSON.put('FileAttached',documentId!=null ? true: false);
                            UtilityController.createJSONRestResponse(200,JSON.serialize(mapJSON));
                        }
                    }
                    } else {                      
                    	UtilityController.createJSONRestResponse(404, 'Failed to insert Opportunity Products for Opportunity with record Id: ' + opportunityUpdateWrapper.recordId);
                            
                    }
                  
            } else if (opp.Closed__c){
            	 UtilityController.createJSONRestResponse( 501, 'Create a new Opportunity. Opportunity with record id '+ opportunityUpdateWrapper.recordId+ ' was found but Opportunity has been Closed already.' );
            } else if (opp.WOW_Categorization__c == 'Non-standard'){
            	 UtilityController.createJSONRestResponse( 501, 'Opportunity with record id '+ opportunityUpdateWrapper.recordId+ ' couldn\'t be updated because it\'s a Non-Standard Opportunity' );
  			} else if (!isRecordTypeMatching) {
                UtilityController.createJSONRestResponse(501, 'Opportunity with record id '+ opportunityUpdateWrapper.recordId + ' does not match the Record Type. ' );
            }
        }
          
    }
    
    public class OpportunityWrapper {
        public String kisNumber{get;set;}
        public String opportunityName;
        public String mId;
        public String fileName ;
        public String base64String;  
        public List<OppoProductLine> OppoProductLine;
        public  OpportunityWrapper parse(String json) {
            return (OpportunityWrapper) System.JSON.deserialize(json, OpportunityWrapper.class);
        }
    }
    
    public class OppoProductLine {
        public Attributes attributes;
        public String productNumber;
        public String quantityReporting;
        public String salesPrice;
        public String recurringCharge;
    }
    
    public class Attributes {
        public String type;
    }
    
	public class OpportunityUpdateWrapper {
        public String recordId;
        public String mid;
        public String fileName ;
        public String base64String;  
        public List<OppoProductLine> OppoProductLine;
        public  OpportunityUpdateWrapper parse(String json) {
            return (OpportunityUpdateWrapper) System.JSON.deserialize(json, OpportunityUpdateWrapper.class);
        }
    }        
}