/*********************************************************************************************************************
* Author    		: Abhilash P G
* Date      		: 10th November, 2020
* Description      : Class with methods that help during the Subsidy Process for SMB customers.
* Mads Dupont Heidemann
**********************************************************************************************************************/
public without sharing class SubsidyProcessHelper {
    
    /*
*   Method   : validateForSingleSubsidyPerOpportunity
*   Purpose  : To validate that there is only one subsidy created per Opportunity for SMB Customers
*   Param    : List of Subsidy for insert.
*/
    public static void validateForSingleSubsidyPerOpportunity(List<Subsidy__c> newList){
        // Get Opportunity related to Subsidy for the Subsidy recordtype SMB
        List<Id> oppIds = new List<Id>();
        for(Subsidy__c sb :newList){
            if(sb.RecordtypeId == getSMBSubsidyRecordtype()) {
                oppIds.add(sb.Opportunity__c);
            }
        }
        if(oppIds.size() > 0){
            //get the already existing subsidy if any for the Opportunities collected.
            Set<Id> oppFromSubsidySet = new Set<Id>();
            List<Subsidy__c> subsList = [Select Id,Opportunity__c from Subsidy__c where  Opportunity__c IN :oppIds];
            for(Subsidy__c sb :subsList){
                oppFromSubsidySet.add(sb.Opportunity__c);
            }
            // If the Opportunity has an existing subsidy, throw an error as there can be only one Subsidy for SMB Customers.
            for(Subsidy__c sb :newList){
                if(oppFromSubsidySet.contains(sb.Opportunity__c)){
                    sb.addError(Label.SingleSubsidyPerOpportunity);
                }
            }
        }
    }
    
    
    /*
*   Method   : createSubsidyLineItemOnSubsidyInsert
*   Purpose  : To create Subsidy line items under the subsidy getting products from the Opportunity line item object and comparing
*              products from the Custom metadata type Subsidy product Config.
*   Param    : List of Subsidy for insert.
*/
    public static void createSubsidyLineItemOnSubsidyInsert(List<Subsidy__c> newList){
        
        Map<Id,Id> subsidyOppMap = new Map<Id,Id>();
        // Get subsidy of type SMB customers.
        for(Subsidy__c sb :newList){
            if(sb.RecordtypeId == getSMBSubsidyRecordtype()) {
                subsidyOppMap.put(sb.Id,sb.Opportunity__c);
            }
        }
        
        // Get all the Products that are approved for Subsidy sanction from the Custom metadata type Subsidy Product Config.
        //Commenting the below line as we moved this information on to product , for any product whose unit profitablity is greater than zero, it is eligible for subsidy.
        //Set<String> productsForSubsiby = SubsidyProcessHelper.getSubsidyApprovedProducts();
        // Get all the OpportunityLineItem records for the Opportunity associated to the subsidy.
        List<OpportunityLineItem> oppProds = [Select Id,OpportunityId,Product2.Product_Number__c,Product2.Name,
                                              Quantity_Reporting__c,Recurring_Charge__c,Duration__c,Quantity_Calc__c,AnnualTotalPrice__c
                                              ,product2.CalculationUserLicens__c,product2.UnitProfitibilityPrice__c, Sales_Price__c
                                              FROM OpportunityLineItem where OpportunityId IN :subsidyOppMap.values()
                                              //added the below condition as part of SFT-5561 to fetch opportunity products relevant for subsidy 
                                              and product2.UnitProfitibilityPrice__c >0];
        Map<Id,List<OpportunityLineItem>> OpportunityOLIListMap = new Map<Id,List<OpportunityLineItem>>();
        // Populate a Map of Opportunity and the corresponding Opp Line Items having the Product which is applicable for Subsidy.
        for(OpportunityLineItem oli :oppProds){
            //if(productsForSubsiby.contains(oli.Product2.Product_Number__c)){ commented the if condition as part of SFT-5561 as opptyLineitems are already filter in the query.
                if(!OpportunityOLIListMap.containsKey(oli.OpportunityId)){
                    OpportunityOLIListMap.put(oli.OpportunityId, new List<OpportunityLineItem>{oli});
                }else{
                    OpportunityOLIListMap.get(oli.OpportunityId).add(oli);
                }
            //}
        }
        List<Subsidy_Line_Item__c> createSLIList = new List<Subsidy_Line_Item__c>();
        // Create Subsidy line item for all the Opp line item products that are applicable for subsidy.
        if(OpportunityOLIListMap.size() > 0){
            for(Id subs :subsidyOppMap.keySet()){
                for(OpportunityLineItem oli :OpportunityOLIListMap.get(subsidyOppMap.get(subs))){
					Decimal quarterlyProductPrice= 0;
					if(oli.Recurring_Charge__c != null){
						quarterlyProductPrice = oli.Recurring_Charge__c;
					}else{
						if(oli.AnnualTotalPrice__c != null){
							quarterlyProductPrice = oli.AnnualTotalPrice__c/4;
						}
						
					}
                    Subsidy_Line_Item__c sli = new Subsidy_Line_Item__c();
                    sli.Terminaltilskud__c = subs;
                    sli.Subsidy_Products__c = subs;
                    sli.Opportunity_Product__c = oli.Id;
                    sli.Opportunity_Product_Duration__c = oli.Duration__c;
                    Decimal noOfQuarters = oli.Duration__c/3;
                    sli.Product_Price__c = (quarterlyProductPrice * noOfQuarters)/oli.Quantity_Calc__c;
                    sli.Subscription_Type__c = oli.Product2.Name;
                    sli.Product_Number__c = oli.Product2.Product_Number__c;
                    if(oli.product2.CalculationUserLicens__c){
                        sli.ExcludefromSubscriptions__c=true;
                    }
                    sli.Nr_of_Subscriptions__c = oli.Quantity_Calc__c;
                    sli.UnitProfitabilityPrice__c=oli.product2.UnitProfitibilityPrice__c;
                    
                    sli.RecordTypeId = getSMBSubsidyLineItemRecordtype();
                    sli.Sales_price__c = oli.Sales_price__c;
                    createSLIList.add(sli);
                }
            }
            if(!createSLIList.isEmpty()){
                UtilityController.insertSObjectRecords(createSLIList, 'SMB Subsidy Process', false);
            }

            
        }
    }



/*
*   Method   : updateSubsidyLineItemOnOLIChange
*   Purpose  : To create or update Subsidy line items under the subsidy getting products from the Opportunity line item object and comparing
*              products from the Custom metadata type Subsidy product Config.
*   Param    : List of Opportunity Line Item for insert or Update.
*/
    public static void updateSubsidyLineItemOnOLIChange(Map<Id,OpportunityLineItem> newMap,Map<Id,OpportunityLineItem> oldMap){
        
		Set<Id> oppSet = new Set<Id>();
        for(OpportunityLineItem oli :newMap.values()){
			oppSet.add(oli.OpportunityId);
        }
        // Check for the Subsidy record of SMB Customers that are not fulfilled(New or Approved Status)
        List<Subsidy__c> subsList = [Select Id,Opportunity__c from Subsidy__c where Opportunity__c IN :oppSet AND RecordtypeId = :getSMBSubsidyRecordtype() AND Status__c != 'Fulfilled'];
        if(!subsList.isEmpty()){
            
            Map<Id,Id> subsOppMap = new Map<Id,Id>();
            // Create a Map of Opportunity and its corresponding Subsidy.
            for(Subsidy__c sb :subsList){
                subsOppMap.put(sb.Opportunity__c,sb.Id);
            }
            Map<Id,Id> oliSliMap = new Map<Id,Id>();
            // Get all the existing Subsidy Line items for the Subsidy.
            List<Subsidy_Line_Item__c> existingSLIList = [Select Id,Subscription_Type__c,Terminaltilskud__c,Product_Number__c,Opportunity_Product__c
                                                          from Subsidy_Line_Item__c
                                                          where Terminaltilskud__c IN :subsList];
		    for(Subsidy_Line_Item__c sli :existingSLIList){
				oliSliMap.put(sli.Opportunity_Product__c,sli.Id);
			}
			
			// Get all the Products that are approved for Subsidy sanction from the Custom metadata type Subsidy Product Config.
            //Commenting the below line as we moved this information on to product , for any product whose unit profitablity is greater than zero, it is eligible for subsidy.
            //Set<String> productsForSubsiby = getSubsidyApprovedProducts();
			
			// Get only the Opp Line items that belong to Opportunity that has a Subsidy record.
            List<OpportunityLineItem> oliSLIChangeList = [Select Id,OpportunityId,Product2.Name,Product2.Product_Number__c,
                                                          Quantity_Reporting__c,Duration__c,Recurring_Charge__c,Quantity,AnnualTotalPrice__c
                                                          ,product2.CalculationUserLicens__c,product2.UnitProfitibilityPrice__c, Sales_Price__c
                                                          from OpportunityLineItem where Id IN :newMap.keySet()
                                                          //added the below condition as part of SFT-5561 to fetch opportunity products relevant for subsidy 
                                                          and product2.UnitProfitibilityPrice__c >0];
														  
            List<Subsidy_Line_Item__c> createSLIList = new List<Subsidy_Line_Item__c>();
            List<Subsidy_Line_Item__c> updateSLIList = new List<Subsidy_Line_Item__c>();
            Set<Id> subsidyToBeUpdatedSet = new Set<Id>();
			
			for(OpportunityLineItem oli :oliSLIChangeList){
				
				//if((productsForSubsiby.contains(oli.Product2.Product_Number__c))){
					Decimal quantityOfOLI = (oli.Quantity_Reporting__c != NULL && oli.Quantity_Reporting__c != 0)?oli.Quantity_Reporting__c:oli.Quantity;
					Decimal quarterlyProductPrice = 0;
					if(oli.Recurring_Charge__c != null){
						quarterlyProductPrice = oli.Recurring_Charge__c;
					}else{
						if(oli.AnnualTotalPrice__c != null){
							quarterlyProductPrice = oli.AnnualTotalPrice__c/4;
						}
					}
					Subsidy_Line_Item__c subsLineItem = new Subsidy_Line_Item__c();
					if(oldMap!= null && oldMap.get(oli.Id) != null){
						// Check for the product name from the Opportunity line item record, if it is applicable for Subsidy.
						if(((oli.Quantity_Reporting__c != NULL && oli.Quantity_Reporting__c != 0) && oli.Quantity_Reporting__c != oldMap.get(oli.Id).Quantity_Reporting__c) ||
						((oli.Quantity != NULL && oli.Quantity != 0) && oli.Quantity != oldMap.get(oli.Id).Quantity) ||
						oli.Duration__c != oldMap.get(oli.Id).Duration__c ||
						((oli.Quantity_Reporting__c != NULL && oli.Quantity_Reporting__c != 0) && oli.Recurring_Charge__c != oldMap.get(oli.Id).Recurring_Charge__c) ||
						((oli.AnnualTotalPrice__c != NULL && oli.AnnualTotalPrice__c != 0) && oli.AnnualTotalPrice__c != oldMap.get(oli.Id).AnnualTotalPrice__c)){
							subsLineItem.Id = oliSliMap.get(oli.Id);
                            if(oli.product2.CalculationUserLicens__c){
                                subsLineItem.ExcludefromSubscriptions__c=true;
                            }
                            subsLineItem.Nr_of_Subscriptions__c = quantityOfOLI;
							subsLineItem.Opportunity_Product_Duration__c = oli.Duration__c;
                            subsLineItem.UnitProfitabilityPrice__c=oli.product2.UnitProfitibilityPrice__c;
							Decimal noOfQuarters = oli.Duration__c/3;
							subsLineItem.Product_Price__c = (quarterlyProductPrice * noOfQuarters)/quantityOfOLI;
							updateSLIList.add(subsLineItem);
							subsidyToBeUpdatedSet.add(subsOppMap.get(oli.OpportunityId));
						}
					} else{
                        // new Subsidy line item is created for a Product name from OLI that is not present in Subsidy Line item.
                        subsLineItem.Terminaltilskud__c = subsOppMap.get(oli.OpportunityId);
                        subsLineItem.Subsidy_Products__c = subsOppMap.get(oli.OpportunityId);
                        subsLineItem.Opportunity_Product_Duration__c = oli.Duration__c;
                        subsLineItem.Opportunity_Product__c = oli.Id;
                        Decimal noOfQuarters = oli.Duration__c/3;
                        subsLineItem.Product_Price__c = (quarterlyProductPrice * noOfQuarters)/quantityOfOLI;
                        subsLineItem.Subscription_Type__c = oli.Product2.Name;
                        subsLineItem.Product_Number__c = oli.Product2.Product_Number__c;
                        if(oli.product2.CalculationUserLicens__c){
                            subsLineItem.ExcludefromSubscriptions__c=true;
                        }
                        subsLineItem.Nr_of_Subscriptions__c = quantityOfOLI;
                        subsLineItem.UnitProfitabilityPrice__c=oli.product2.UnitProfitibilityPrice__c;
                        subsLineItem.RecordTypeId = getSMBSubsidyLineItemRecordtype();
                        createSLIList.add(subsLineItem);
                        subsidyToBeUpdatedSet.add(subsOppMap.get(oli.OpportunityId));
						
					}
				//}
			}
          
            // Perform DML Operations on the above lists.
            if(!updateSLIList.isEmpty()){
                UtilityController.updateSObjectRecords(updateSLIList,'SMB Subsidy Process', false);
            }
            
            if(!createSLIList.isEmpty()){
                UtilityController.insertSObjectRecords(createSLIList, 'SMB Subsidy Process', false);
            }
            // Changes on the SLI leads to the change in the Subsidy record if the Status is other than New.
            if(!subsidyToBeUpdatedSet.isEmpty()){
                updateSubsidyOnSLIChange(subsidyToBeUpdatedSet);
            }
        }
    }
    

/*
*   Method   : deleteSubsidyLineItemOnOLIDelete
*   Purpose  : Delete the Subsidy line items of the Subsidy record if subsidy isnt Fulfilled yet.
*   Param    : List of Oli records deleted.
*/
    public static void deleteSubsidyLineItemOnOLIDelete(Map<Id,OpportunityLineItem> oliDeleted){
        
        // Get the Opportunity associated to OLI to get the subsudy details.
        Set<Id> oppSet = new Set<Id>();
        for(OpportunityLineItem oli :oliDeleted.values()){
			oppSet.add(oli.OpportunityId);
        }        
         // Check for the Subsidy record of SMB Customers that are not fulfilled(New or Approved Status)
        List<Subsidy__c> subsList = [Select Id,Opportunity__c,Status__c from Subsidy__c where Opportunity__c IN :oppSet AND RecordtypeId = :getSMBSubsidyRecordtype() AND Status__c != 'Fulfilled'];
        if(!subsList.isEmpty()){
            // Get the Subsidy line items associated to the Subsidy and if the sli contains the Oli from the deleted list, delete the Subsidy line item as well.
            List<Subsidy_Line_Item__c> sliList = [Select Id,Opportunity_Product__c from Subsidy_Line_Item__c where Terminaltilskud__c IN :subsList];
            List<Subsidy_Line_Item__c> sliToBeDeletedList = new List<Subsidy_Line_Item__c>();
            for(Subsidy_Line_Item__c sli :sliList){
                if(oliDeleted.containsKey(sli.Opportunity_Product__c)){
                    sliToBeDeletedList.add(sli);
                }
            }
            
            UtilityController.deleteSObjectRecords(sliToBeDeletedList, 'SMB Subsidy Process', false);
            
            // If the Subsidy is already approved and subsidy line item is deleted, then change the Susbidy status from Approved to New-
            List<Subsidy__c> updateSubsidyList = new List<Subsidy__c>();
            for(Subsidy__c s :subsList){
                if(s.Status__c == 'Approved'){
                    s.Status__c = 'New';
                    s.Final_Subsidy_Amount__c = null;
                    updateSubsidyList.add(s);
                }
            }
            UtilityController.updateSObjectRecords(updateSubsidyList, 'SMB Subsidy Process', false);
        }        
    }
                  
/*
*   Method   : updateSubsidyOnSLIChange
*   Purpose  : Update the Status of the Subsidy record to New if it is Approved , if there is a change in the SLI record.
*   Param    : List of Subsidy records which has a updated SLI.
*/
    public static void updateSubsidyOnSLIChange(Set<Id> subsidyToBeUpdatedSet){
        List<Subsidy__c> updatedSubsidyList = [Select Id from Subsidy__c where Id IN :subsidyToBeUpdatedSet AND Status__c = 'Approved'];
        for(Subsidy__c sb :updatedSubsidyList){
            sb.Status__c = 'New';
            sb.Final_Subsidy_Amount__c = null;
        }
        UtilityController.updateSObjectRecords(updatedSubsidyList,'SMB Subsidy Process', false);
    }
    
    /*
*   Method   : calculateSubsidyPerSubscriptionOnSLI
*   Purpose  : Update the Subscription per Subsidy on the SLI level from the Final Subsidy Amount entered in the Subsidy.
*   Param    : List of Subsidy records
*/
    public static void calculateSubsidyPerSubscriptionOnSLI(Map<Id,Subsidy__c> newMap,Map<Id,Subsidy__c> oldMap ){
        List<Subsidy__c> updatedSubsList = new List<Subsidy__c>();
        Map<Id,Subsidy__c> subsidyAmountMap = new Map<id,Subsidy__c>();
        // Get subsidies which has a Final subsidy amount entered or changed.
        for(Subsidy__c sb :newMap.values()){
            subsidyAmountMap.put(sb.Id,sb);
            if(sb.Final_Subsidy_Amount__c != oldMap.get(sb.Id).Final_Subsidy_Amount__c ||
               sb.Standard_Subsidy_Limit__c != oldMap.get(sb.Id).Standard_Subsidy_Limit__c ||
               sb.Non_Standard_Subsidy_Limit__c != oldMap.get(sb.Id).Non_Standard_Subsidy_Limit__c){
                   updatedSubsList.add(sb);
               }
        }
        if(!updatedSubsList.isEmpty()){
            // Get all the Subsidy line item records for the subsidy.
            List<Subsidy_Line_Item__c> sliList = [Select Id,Standard_Subsidy_Limit__c,Terminaltilskud__c,
                                                  Nr_of_Subscriptions__c,Opportunity_Product_Duration__c 
                                                  from Subsidy_Line_Item__c where Terminaltilskud__c IN :updatedSubsList
                                                  and RecordTypeId = :getSMBSubsidyLineItemRecordtype()];
            // Calculate the Percentage of the Subsidy of the Subsidy limit in the SLI level when compared to the total Subsidy limit in Subsidy
            // Based on the percentage, then divide the Subsidy per Subscription.
            for(Subsidy_Line_Item__c sli :sliList){
                if(sli.Standard_Subsidy_Limit__c != 0){
                    Decimal subsidyPercentage = (sli.Standard_Subsidy_Limit__c * 100)/subsidyAmountMap.get(sli.Terminaltilskud__c).Standard_Subsidy_Limit__c;
                    if(subsidyAmountMap.get(sli.Terminaltilskud__c).Final_Subsidy_Amount__c != null){
                        sli.Subsidy_Per_Subscription__c = (subsidyPercentage * subsidyAmountMap.get(sli.Terminaltilskud__c).Final_Subsidy_Amount__c)/100;
                    }else{
                        sli.Subsidy_Per_Subscription__c = null;
                    } 
                } 
            }
            UtilityController.updateSObjectRecords(sliList,'SMB Subsidy Process', false);
        }
    }
    
    /*
*   Method   : Helper method for calculateSubsidyAmount.
*   Purpose  : Condition for setting the Subsidy limits.
*   Param    : Dates for cut off and current date.
*/
    private static Map<String, Decimal> getSubsidyConfig(Date cutOffDate, Date currentDate) {
        Map<String, Decimal> config = new Map<String, Decimal>();

        if (cutOffDate < currentDate) { // Getting the new Subsidy limits
            Subsidy_SMB_Config_new__c newConfig = Subsidy_SMB_Config_new__c.getOrgDefaults();
            config.put('Standard36', newConfig.Standard_Subsidy_36_month__c);
            config.put('NonStandard36', newConfig.Non_Standard_Subsidy_36_month__c);
            config.put('Standard24', newConfig.Standard_Subsidy_24_month__c);
            config.put('NonStandard24', newConfig.Standard_Subsidy_24_month__c);
            config.put('Standard12', newConfig.Standard_Subsidy_12_month__c);
            config.put('NonStandard12', newConfig.Standard_Subsidy_12_month__c);
        } else {
            Subsidy_SMB_Config__c oldConfig = Subsidy_SMB_Config__c.getOrgDefaults();
            config.put('Standard36', oldConfig.Standard_Subsidy_36_month__c);
            config.put('NonStandard36', oldConfig.Non_Standard_Subsidy_36_month__c);
            config.put('Standard24', oldConfig.Standard_Subsidy_24_month__c);
            config.put('NonStandard24', oldConfig.Standard_Subsidy_24_month__c);
            config.put('Standard12', oldConfig.Standard_Subsidy_12_month__c);
            config.put('NonStandard12', oldConfig.Standard_Subsidy_12_month__c);
        }

        return config;
    }

        /*
*   Method   : calculateSubsidyAmount.
*   Purpose  : Calculate the Standard and Non Standard subsidy Limit for a Subsidy.
*   Param    : List of Subsidy line item records.
*/

    public static void calculateSubsidyAmount(List<Subsidy_Line_Item__c> newList, String action){
  
        if (newList.isEmpty()) {
            return;
        }

        Date currentDateForOpportunityCreation;

        // Initialize required dates and configuration
        Date cuteOffDateForSubsidy = Date.valueOf(System.Label.SubsidyCuteOffdate);
    
        if(action=='Update'){
            List<Subsidy_Line_Item__c> oppCreationDateLst = [SELECT Id,Terminaltilskud__r.Opportunity__r.CreatedDate from Subsidy_Line_Item__c WHERE Id=: newList[0].Id];
            currentDateForOpportunityCreation = Date.valueOf(oppCreationDateLst[0].Terminaltilskud__r.Opportunity__r.CreatedDate);
        } 
        
        // Get the profitability price from custom metadata type Subsidy product config.
        List<Subsidy_Product_Config__mdt> spmdtList = [Select Label,Product_Number__c,Profitability_Price__c from Subsidy_Product_Config__mdt];
        
        Map<String,Decimal> subsidyProductProfitabilityMap = new Map<String,Decimal>();
        // prepare of Map of Product Name and the corresponsing profitability price.
        for(Subsidy_Product_Config__mdt sp :spmdtList){
            subsidyProductProfitabilityMap.put(sp.Product_Number__c,sp.Profitability_Price__c);
        }
        
        // Get the Percentage of discount from the Price of the products for both Standard and Non Standard subsidy 
        // for 24/36 months from the Custom settings Subsidy SMB Config.            
        // SFT-8397 - Cute off date for Subsidy           
        // Load subsidy configuration based on the cutoff date
        Map<String, Decimal> subsidyConfig = getSubsidyConfig(cuteOffDateForSubsidy, currentDateForOpportunityCreation);
        
        // Calculate the maximum subsidy allowed.
        for(Subsidy_Line_Item__c sli :newList){
            // Get the price per month of the product from the data coming from the OppLineItem record.
            // Eg: if product Name = MOBIL BASIS 3GB, Duration = 36, product price = 6000, pricePerMonth = 166.66
            if(sli.Product_Price__c != null){
                Decimal pricePerMonth = sli.Product_Price__c/sli.Opportunity_Product_Duration__c;
                sli.Product_Price_Per_Subscription__c = pricePerMonth;
                
                Decimal standardSubsidyPerSubscription;
                Decimal nonStandardSubsidyPerSubscription;
                // Based on the duration of the product, percentage of subsidy is calculated from the data in custom settings Subsidy SMB Config.
                // Standard and Non Standard subsidy have different subsidy percentages.
                //Eg: product price = 6000, Standard_Subsidy_36_month__c = 25%, standardSubsidyPerSubscription = 1500  1620
                // Non_Standard_Subsidy_36_month__c = 30% , nonStandardSubsidyPerSubscription = 1800
                if(sli.Opportunity_Product_Duration__c == 36){
                    standardSubsidyPerSubscription = (sli.Product_Price__c * subsidyConfig.get('Standard36'))/100;
                    nonStandardSubsidyPerSubscription = (sli.Product_Price__c * subsidyConfig.get('NonStandard36'))/100;
                    
                }else if(sli.Opportunity_Product_Duration__c == 24){
                    standardSubsidyPerSubscription = (sli.Product_Price__c * subsidyConfig.get('Standard24'))/100;
                    nonStandardSubsidyPerSubscription = (sli.Product_Price__c * subsidyConfig.get('NonStandard24'))/100;
                } else{
                    standardSubsidyPerSubscription = (sli.Product_Price__c * subsidyConfig.get('Standard12'))/100;
                    nonStandardSubsidyPerSubscription = (sli.Product_Price__c * subsidyConfig.get('NonStandard12'))/100;
                }
                
                // Every product has a profitability price, so the price of the product cant go below that price after the subsidy is given.
                // Calculate the price of the product, after the subsidy amount is deducted from the price.
                // Eg: Product price = 6000,standardSubsidyPerSubscription = 1500,nonStandardSubsidyPerSubscription = 1800 
                //productPriceAfterStandardSubsidy = (6000-1500)/36 = 125,productPriceAfterNonStandardSubsidy =(6000-1800)/36 = 116.66
                Decimal productPriceAfterStandardSubsidy = (sli.Product_Price__c - standardSubsidyPerSubscription)/sli.Opportunity_Product_Duration__c;
                Decimal productPriceAfterNonStandardSubsidy = (sli.Product_Price__c - nonStandardSubsidyPerSubscription)/sli.Opportunity_Product_Duration__c;
                
                // If the above calculated price of product is more than the profitability price,then calculate the subsidy limit using the above values.
                // else the subsidy limit is calculated by taking the difference of the price per month of the product and profitability price.
                // Profitability price is stored in the custom metadata type Subsidy product config.
                // Eg: here Profitability price for BASIS 3GB = 130 kr. But productPriceAfterStandardSubsidy and productPriceAfterNonStandardSubsidy is 
                // 125 and 116.66 respectively. So SubsidyCutOff is calculated. pricePerMonth = 166.66,Profitability price = 130. Cutoff Price = 36.66 * 36 = 1320.
                // 1320 kr is the Subsidy per subscription (36 months) for both Standard and Non standard subsidy.
                if(sli.UnitProfitabilityPrice__c < productPriceAfterStandardSubsidy){
                    sli.Standard_Subsidy_Limit__c = standardSubsidyPerSubscription * sli.Nr_of_Subscriptions__c;
                }else{
                    Decimal subsidyCutOff = (pricePerMonth - sli.UnitProfitabilityPrice__c) * sli.Opportunity_Product_Duration__c;
                    if(subsidyCutOff > 0){
                        sli.Standard_Subsidy_Limit__c = subsidyCutOff * sli.Nr_of_Subscriptions__c;
                    }else{
                        sli.Standard_Subsidy_Limit__c = 0;
                    }
                    
                }
                
                if(sli.UnitProfitabilityPrice__c < productPriceAfterNonStandardSubsidy){
                    sli.Non_Standard_Subsidy_Limit__c = nonStandardSubsidyPerSubscription * sli.Nr_of_Subscriptions__c;
                }else{
                    Decimal subsidyCutOff = (pricePerMonth - sli.UnitProfitabilityPrice__c) * sli.Opportunity_Product_Duration__c;
                    if(subsidyCutOff > 0){
                        sli.Non_Standard_Subsidy_Limit__c = subsidyCutOff * sli.Nr_of_Subscriptions__c;
                    }else{
                        sli.Non_Standard_Subsidy_Limit__c = 0;
                    }
                }
            }else{
                // If Product price is not calculated for the product or subscription type, then Subsidy is set to 0.
                sli.Standard_Subsidy_Limit__c = 0;
                sli.Non_Standard_Subsidy_Limit__c = 0;
            }
        }
    }
    
    /*
*   Method   : preventDeleteOfSubsidyLineItems
*   Purpose  : Prevent the deletion of SLI if logged in user is other than admin.
*   Param    : List of Subsidy line item records.
*/
    public static void preventDeleteOfSubsidyLineItems(List<Subsidy_Line_Item__c> newList){
        
        Profile loggedInProfile = [Select Id,Name from Profile where Id =:Userinfo.getProfileId() LIMIT 1];
        if(newList != null){
            for(Subsidy_Line_Item__c sli :newList){
                if(loggedInProfile.Name != 'System Administrator' && loggedInProfile.Name != 'Project - Administrator' && loggedInProfile.Name != 'TDC IT Administrator'){
                       sli.addError(Label.SubsidyLineItemCannotDelete);
                   }
            }
        }
        
        
    }
    
    /*
*   Method   : updateOnSubsidyLimitChange
*   Purpose  : Update the Subsidy record on Subsidy limit change
*   Param    : List of Subsidy records.
*/
    public static void updateOnSubsidyLimitChange(List<Subsidy__c> updatedSubsidyList){
        for(Subsidy__c sb :updatedSubsidyList){
             if(sb.Extraordinary_Subsidy__c>0){
                if(sb.Final_Subsidy_Amount__c > sb.New_max_Subsidy_without_approval__c){
                    sb.Final_Subsidy_Amount__c = null;
                }
            } else{
            if((sb.Final_Subsidy_Amount__c > sb.Standard_Subsidy_Limit__c && !sb.Non_Standard_Subsidy_Allowed__c) ||
               (sb.Final_Subsidy_Amount__c > sb.Non_Standard_Subsidy_Limit__c && sb.Non_Standard_Subsidy_Allowed__c)){
                   sb.Final_Subsidy_Amount__c = null;
               }
            }
        }
    }
    
    
    /*
*   Method   : getSubsidyApprovedProducts
*   Purpose  : Get all the Products that are approved for Subsidy sanction from the Custom metadata type Subsidy Product Config.
*/
//Commenting the below method as we moved this information on to product , for any product whose unit profitablity is greater than zero, it is eligible for subsidy.
   /* public static Set<String> getSubsidyApprovedProducts(){
        List<Subsidy_Product_Config__mdt> subsidyProds = [Select Id,Label,Product_Number__c from Subsidy_Product_Config__mdt];
        
        Set<String> productsForSubsiby = new Set<String>(); 
        
        for(Subsidy_Product_Config__mdt sp :subsidyProds){
            productsForSubsiby.add(sp.Product_Number__c);
        }
        
        return productsForSubsiby;
    }*/
    
    /*
*   Method   : getSMBSubsidyRecordtype
*   Purpose  : Get the recordtype id for the SMB Subsidy
*/
    public static String getSMBSubsidyRecordtype(){
        // Get the recordtype id for the SMB Subsidy
        String subsidySMBId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Subsidy__c', Dictionary.SUBSIDY_RECORDTYPE_DEVNAME_SMB);
        return subsidySMBId;
    }
    
    /*
*   Method   : getSMBSubsidyLineItemRecordtype
*   Purpose  : Get the recordtype id for the SMB Subsidy Line Item
*/
    public static String getSMBSubsidyLineItemRecordtype(){
        // Get the recordtype id for the SMB Subsidy Line Item
        String sliSMBRecId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Subsidy_Line_Item__c', Dictionary.SUBSIDYLINEITEM_RECORDTYPE_DEVNAME_SMB);
        return sliSMBRecId;
    }
    
    /*
*   Method   : updateSubsidyOnContractCancellation
*   Purpose  : To update the SMB subsidy to Cancelled upon the Contract Termination/Cancelation
*   Param    : List of Opportunities for update the Subsidies associated to It.
*/
    public static void updateSubsidyOnContractCancellation(Map<String,String> OpportunitiesWithStatus){
        
        Map<String,Opportunity> OpportunitiesMap = new Map<String,Opportunity>();
        List<Subsidy__c> Subsidies = new List<Subsidy__c>();
        //Get all the Opportunities with Subsidies associated to it 
        for(Opportunity Opp: [Select Id,Opportunity_Number__c, (SELECT Id,Status__c FROM Subsidies__r WHERE RecordtypeId =: SubsidyProcessHelper.getSMBSubsidyRecordtype()) From Opportunity 
                              																			WHERE Opportunity_Number__c IN: OpportunitiesWithStatus.keySet()]){
            for(Subsidy__c sub : Opp.Subsidies__r){
                sub.Status__c = 'Contract ' +  OpportunitiesWithStatus.get(Opp.Opportunity_Number__c);
                Subsidies.add(sub);
            }
        }
        
        //Update Subsidies with the Contract Status
        if(!Subsidies.isEmpty()){
             UtilityController.updateSObjectRecords(Subsidies,'Update Subsidies for Contract Cancellation/Termination', false);
        }
        
    }
}