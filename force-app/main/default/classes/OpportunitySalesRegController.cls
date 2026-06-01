/*********************************************************************************************************************
*   Author  :Manas Kumar Behera
    Date     :10/Jun/2022
*   Purpose :Implements the controller for OpportunitySalesRegistration Class

*   Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                     Date                Description
  xiaoxi.a.liu@accenture.com    12/May/2023         Method createOpportunity() modified to accommondate the request of different Opportunity record type assignment
                                                    based on Account Segment_Level2__c value.
-----------------------         -------------       -----------------------------------------------------------------------

**********************************************************************************************************************/
public without sharing class OpportunitySalesRegController {

    public static List<Opportunity> createOpportunity(String OpportunityName, Id priceBookId, Id accountId) {
        // [ACN20230512] START: below lines are added to query Account Segment_Level2__c field and determine if it is 'KA', and get Opportunity record type ids.
        Account acct = [SELECT Id, Segment_Level2__c FROM Account WHERE Id = :accountId LIMIT 1];
        Id deafultRecordType = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Default_Record_Type').getRecordTypeId();
        Id enterpriseSalesRecordType = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Enterprise_Sales').getRecordTypeId();
        Boolean isAccountKA = acct.Segment_Level2__c == 'KA' ? true : false;
        // [ACN20230512] END: below lines are added to query Account Segment_Level2__c field and determine if it is 'KA', and get Opportunity record type ids.

        List<Opportunity> opportunityList = new List<Opportunity>();
        Opportunity opportunity = new Opportunity();
        opportunity.AccountId = accountId;
        opportunity.Name = OpportunityName;
        opportunity.Pricebook2Id = priceBookId;
        // [ACN20230512] START: below line is added to determine which record type should be assigned based on whether Account Segment_Level2__c is 'KA'
        opportunity.RecordTypeId = isAccountKA ? enterpriseSalesRecordType : deafultRecordType;
        // opportunity.RecordTypeId=[select Id from RecordType where SobjectType ='Opportunity' and DeveloperName ='Default_Record_Type' limit 1].Id;
        // [ACN20230512] END: below line is added to determine which record type should be assigned based on whether Account Segment_Level2__c is 'KA'
        opportunity.WOW_Categorization__c = 'Standard';
        opportunity.StageName = 'New';
        opportunity.Duration__c = Decimal.ValueOf(12);
        opportunity.Type = 'New Business';
        Opportunity.CloseDate = Date.valueOf(date.today());
        opportunityList.add(opportunity);
        return opportunityList;
    }


    //Forecasting: Create opportunity in record type: Enterprise_Sales if the Account Segment Level 2 == 'KA'
    public static List<Opportunity> createEnterpriseOpportunity(String OpportunityName, Id priceBookId, Id accountId) {
        Id enterpriseSalesRecordType = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Enterprise_Sales').getRecordTypeId();
        List<Opportunity> opportunityList = new List<Opportunity>();
        Opportunity opportunity = new Opportunity();
        opportunity.AccountId = accountId;
        opportunity.Name = OpportunityName;
        opportunity.Pricebook2Id = priceBookId;
        opportunity.RecordTypeId = enterpriseSalesRecordType;
        opportunity.WOW_Categorization__c = 'Standard';
        opportunity.StageName = 'New';
        opportunity.Duration__c = Decimal.ValueOf(12);
        opportunity.Type = 'New Business';
        Opportunity.CloseDate = Date.valueOf(date.today());
        opportunityList.add(opportunity);
        return opportunityList;
    }


    public static List<OpportunityLineItem > createOpportunityLineItem(list <OpportunitySalesRegistration.OppoProductLine> oppLineItem, Opportunity opp, Id priceBookId) {
        List<OpportunityLineItem > opportunityLineItemList = new List<OpportunityLineItem >();

        for (OpportunitySalesRegistration.OppoProductLine opportunityLineItem : oppLineItem) {
            OpportunityLineItem opportunityLineItemAdd = new OpportunityLineItem();
            Id priceBookEntryId = UtilityController.findPriceBookEntryForProductNumber(opportunityLineItem.productNumber, String.valueOf(priceBookId));
            if (priceBookEntryId != null) {
                opportunityLineItemAdd.PricebookEntryId = priceBookEntryId;
                opportunityLineItemAdd.Quantity = Decimal.ValueOf(1);
                opportunityLineItemAdd.Quantity_Reporting__c = Decimal.ValueOf(opportunityLineItem.quantityReporting);
                opportunityLineItemAdd.Sales_Price__c = Decimal.ValueOf(opportunityLineItem.salesPrice);
                opportunityLineItemAdd.Recurring_Charge__c = Decimal.ValueOf(opportunityLineItem.recurringCharge);
                opportunityLineItemAdd.TM_Forecast_Type__c = 'N';
                opportunityLineItemAdd.Duration__c = 12;
                opportunityLineItemAdd.OpportunityId = opp.Id;
                opportunityLineItemList.add(opportunityLineItemAdd);
            }
            else {
                UtilityController.createJSONRestResponse(404, JSON.serialize('PriceBook Query Exception Message :' + 'for PriceBookId : ' + String.valueOf(priceBookId) + ' | Product Number: ' + opportunityLineItem.productNumber));
            }
        }

        return opportunityLineItemList;
    }


    public static List<Opportunity> updateOpportunity(Opportunity opp, String mid) {
        opp.StageName = 'Order Processed';
        opp.Duration__c = Decimal.ValueOf(12);
        opp.OwnerId = UtilityController.getUserIdByMidElseDataMIgrationUser(mid);
        List<Opportunity> updateOpportunityList = new List<Opportunity>();
        updateOpportunityList.add(opp);
        return updateOpportunityList;
    }

    public static Boolean isOpportunityIdRecordTypeMatch(Id recordId, String recordTypeDeveloperName) {
        String objectName = (recordId).getSobjectType().getDescribe().getName();
        if (objectName == 'Opportunity') {
            String query = 'SELECT Id, RecordtypeId FROM ' + objectName + ' WHERE Id =\'' + recordId + '\'';
            List<Opportunity> opportunityList = Database.query(query);
            Id queriedRecordTypeId = opportunityList[0].RecordtypeId;
            RecordType opportunityRecordType = [Select ID, Name, DeveloperName from RecordType Where SObjectType = :objectName and DeveloperName = 'Default_Record_Type' LIMIT 1];

            if (queriedRecordTypeId == opportunityRecordType.Id) {
                return true;
            }
        }
        return false;
    }
}