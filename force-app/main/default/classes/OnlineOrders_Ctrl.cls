/*********************************************************************************************************************
* Author	:Frederik Kastrup Nissen
* Date		:08 February, 2018
* Purpose	:Apex controller for the lightning component named "Online Orders" and it fetches 
* 			 the list Online Orders via CVR 
********************************************************************************************************************/

public class OnlineOrders_Ctrl {
    
    //Wrapper class used for webservice JSON callout
    private class JSONWrapper {
        public string CVR {get; set;}
        public string consumerSecret {get; set;}
    }
    
    @AuraEnabled
    public static list<OnlineOrders_OnlineOrders> makeAPICall(string accountId,String CVR){
        //Querying the account
        if(CVR==null || CVR==''){
            CVR = [SELECT Id, CVR__c
                   FROM Account 
                   WHERE Id =:accountId].cvr__c;
        } 
        system.debug('cvr::'+cvr);
        //Create wrapper for JSON request
        JSONWrapper Wrap = new JSONWrapper();
        Wrap.CVR = CVR;
        Wrap.consumerSecret = Label.OnlineOrder_ConsumerSecret;
        System.debug('******JSONCalloutWrapper******* '+ Wrap);
        String body = JSON.serialize(Wrap);
        
        //Create request 
        Http h = new Http();
        HttpRequest request = new HttpRequest();
        String endpoint = Label.OnlineOrder_EndPoint;
        request.setEndpoint(endpoint);
        request.setTimeout(120000);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        System.debug('******endpoint*******'+request);
        //Set body for request
        request.setBody( body );
        
        // Make the callout
        try {
            HttpResponse response = h.send(request);
            // Output the response to debug log
            System.debug('-----------'+response);
            System.debug('-----------'+response.getStatusCode());
            if(response.getStatusCode() == 200){
                System.debug('******server response*******'+response.getBody());
                
                //New JSON sample
                //String tempjson = '{"customerOrder":{"accountOrders":[{"subscriptionOrders":[{"productOrders":[{"product":{"productRelations":[],"productName":"TDC Erhverv Works Mobil 20GB","productCode":"SCALE_M_32_395_29","payer":false,"user":false,"payerAccountNo":0,"recommended":false,"prices":[{"eventCode":"MTLY","rate":548.33,"rateExclVat":438},{"eventCode":"DISC","rate":149,"rateExclVat":119}],"owner":false,"pairBondingRequiredForUpgrade":false,"portedProductInd":false}}],"subscription":{"subscriptionId":"45896569","products":[],"parentAccountNo":0,"employee":false,"subscribedToAutoRefill":false,"pendingInOSM":false,"foundInWholesale":false,"paysForAccount":true},"action":"ADD"},{"productOrders":[{"product":{"productRelations":[],"productName":"TDC Erhverv Works Mobil 40GB","productCode":"SCALE_M_32_395_31","payer":false,"user":false,"payerAccountNo":0,"recommended":false,"prices":[{"eventCode":"MTLY","rate":831.66,"rateExclVat":665},{"eventCode":"DISC","rate":225,"rateExclVat":180}],"owner":false,"pairBondingRequiredForUpgrade":false,"portedProductInd":false}}],"subscription":{"subscriptionId":"12369365","products":[],"parentAccountNo":0,"employee":false,"subscribedToAutoRefill":false,"pendingInOSM":false,"foundInWholesale":false,"paysForAccount":true},"action":"ADD"},{"productOrders":[{"product":{"productRelations":[],"productName":"TDC Erhverv Works Mobil 8GB","productCode":"SCALE_M_32_395_27","payer":false,"user":false,"payerAccountNo":0,"recommended":false,"prices":[{"eventCode":"MTLY","rate":431.66,"rateExclVat":345},{"eventCode":"DISC","rate":117,"rateExclVat":94}],"owner":false,"pairBondingRequiredForUpgrade":false,"portedProductInd":false}}],"subscription":{"subscriptionId":"98641265","products":[],"parentAccountNo":0,"employee":false,"subscribedToAutoRefill":false,"pendingInOSM":false,"foundInWholesale":false,"paysForAccount":true},"action":"ADD"},{"productOrders":[{"product":{"productRelations":[],"productName":"Mobilpakker","productCode":"SCALE_B_32_396_33","payer":false,"user":false,"payerAccountNo":0,"recommended":false,"prices":[{"eventCode":"MTLY","rate":0,"rateExclVat":0},{"eventCode":"DISC","rate":0,"rateExclVat":0}],"owner":false,"pairBondingRequiredForUpgrade":false,"portedProductInd":false}}],"action":"ADD"}],"physicalProductOrders":[{"appleDep":false,"productName":"Apple iPhone 8 Plus 64GB Silver","listPrice":5680,"variantId":"27566"},{"appleDep":false,"subscriptionProductName":"TDC Erhverv Works Mobil 40GB","subscriptionPhoneNo":"12369365","productName":"Samsung Galaxy S9 Plus 64GB Midnight Black","listPrice":6000,"variantId":"28246"},{"appleDep":false,"subscriptionProductName":"TDC Erhverv Works Mobil 8GB","subscriptionPhoneNo":"98641265","productName":"Apple iPhone X 64GB Space gray","listPrice":7120,"variantId":"27571","subsidy":{"preferred":false,"agreementLength":0,"subsidy":1500,"databaseKey":0}}]}]},"requestedDeliveryDate":"2018-08-01","discount":{"agreementVolume":0,"discountPercentage":27,"agreementLength":3},"orderReferenceNo":"OSB000047319","terminateExistingBroadband":false}';
                //OnlineOrders_Wrapper JsonToApex = OnlineOrders_Wrapper.parse(tempjson);
                
                //Actual data
                OnlineOrders_Wrapper JsonToApex = OnlineOrders_Wrapper.parse(response.getBody());
                //Format OnlineOrders Wrapper using OnlineOrders_OnlineOrders class
                list<OnlineOrders_OnlineOrders> OrdersToDisplay = FormatOnlineOrdersWrapper(JsonToApex);
                System.debug('****OrdersToDisplayApex*** ' + OrdersToDisplay);
                //return OrdersToDisplayJSON;
                return OrdersToDisplay;
            } else {
                system.debug('-----'+response.getBody());
                String errorRecordName = insertExceptionLog(endpoint,response.toString());
                list<OnlineOrders_OnlineOrders> emptyList = new list<OnlineOrders_OnlineOrders>();
                return emptyList;
            }
        } catch(CalloutException e) {
            system.debug('Callout exception :'+e.getMessage());
            list<OnlineOrders_OnlineOrders> emptyList = new list<OnlineOrders_OnlineOrders>();
            return emptyList;	    
        }
    }
    
    //Method to insert error details in ProcessTransaction__c object.  
    @AuraEnabled
    public static String insertExceptionLog(String endpoint, String errorMsg){
        ProcessTransaction__c rec = new ProcessTransaction__c();
        rec.Process__c = 'Salesforce Online Orders';
        rec.Request_Details__c = endpoint;
        rec.Error_Message__c = errorMsg;
        insert rec;
        system.debug('-----------'+rec);
        return rec.Id;
    }
    
    //Method for converting OnlineOrders_Wrapper into OnlineOrders, which are shown in UI
    @AuraEnabled
    public static list<OnlineOrders_OnlineOrders> FormatOnlineOrdersWrapper (OnlineOrders_Wrapper OnlineOrders_Wrapper){
        List<OnlineOrders_OnlineOrders> OrdersToDisplay = new List<OnlineOrders_OnlineOrders>();        
        system.debug('OnlineOrders_Wrapper:::'+OnlineOrders_Wrapper);
        for (OnlineOrders_Wrapper.PhysicalProductOrders_Z physicalProductOrdersZ : OnlineOrders_Wrapper.physicalProductOrders){
            OnlineOrders_Wrapper.CustomerOrder CustomerOrder = physicalProductOrdersZ.CustomerOrder;
            for (OnlineOrders_Wrapper.accountOrders accOrder : CustomerOrder.accountOrders) {
                
                system.debug('*****AccOrder**** '+ accOrder);
                
                //Checks if physicalProducts is an empty list
                if(accOrder.physicalProductOrders!=null && !accOrder.physicalProductOrders.isEmpty() ) {
                    for (OnlineOrders_Wrapper.PhysicalProductOrders products : accOrder.physicalProductOrders) {
                        system.debug('*****Products**** '+ products);
                        
                        OnlineOrders_OnlineOrders tempOrder = new OnlineOrders_OnlineOrders();
                        //tempOrder.deliveryDate = order.requestedDeliveryDate;
                        //tempOrder.deliveryDate = CustomerOrder.requestedDeliveryDate;
                        tempOrder.deliveryDate = physicalProductOrdersZ.requestedDeliveryDate;
                        tempOrder.listPrice = products.listPrice;
                        tempOrder.productName = products.productName;
                        
                        //Check if handset or handset + subscription (bundle)
                        if (products.subscriptionProductName != null) {
                            tempOrder.SubscriptionName = products.subscriptionProductName;   
                            tempOrder.phoneNumber = products.subscriptionPhoneNo;
                            tempOrder.productType = Label.OnlineOrder_Bundle;
                        } else{
                            tempOrder.SubscriptionName = 'N/A';   
                            tempOrder.phoneNumber = 'N/A';
                            tempOrder.productType = Label.OnlineOrder_Handset; 
                        }
                        
                        //Checks if there is a subsidy for the phone
                        if (products.subsidy != null) {
                            tempOrder.discount = products.subsidy.subsidy;
                        } else {tempOrder.discount = 0;}
                        
                        //Checks if there is a voucher for the order
                        if (accOrder.physicalProductVoucher != null && accOrder.physicalProductVoucherAmount != null) {
                            tempOrder.voucher = accOrder.physicalProductVoucher;
                            tempOrder.voucherAmount = accOrder.physicalProductVoucherAmount;
                        } else {
                            tempOrder.voucher = 'N/A';
                            tempOrder.voucherAmount = 0;
                        }
                        
                        OrdersToDisplay.add(tempOrder);
                        
                    }
                }
                
                //Checks if subscriptionOrders is an empty list
                if(accOrder.subscriptionOrders!=null && !accOrder.subscriptionOrders.isEmpty() ) {
                    for (OnlineOrders_Wrapper.SubscriptionOrders subscriptionRec : accOrder.subscriptionOrders) {
                        OnlineOrders_OnlineOrders tempOrder = new OnlineOrders_OnlineOrders();
                        if(subscriptionRec.subscription != null){
                            OnlineOrders_Wrapper.Subscription subscript= subscriptionRec.subscription;
                            tempOrder.phoneNumber = subscript.subscriptionId;
                        }else{//This is to skip the extra subscription that is not valid.
                            continue;
                        }
                        
                        if(subscriptionRec.productOrders != null && !subscriptionRec.productOrders.isEmpty()){
                            for(OnlineOrders_Wrapper.ProductOrders productOrder:subscriptionRec.productOrders){
                                if(productOrder.product!=null){
                                    system.debug('productOrder.product:::'+productOrder.product);
                                    OnlineOrders_Wrapper.Product subProduct= productOrder.product;
                                    tempOrder.subscriptionName = subProduct.productName;
                                    if(subProduct.prices !=null && !subProduct.prices.isEmpty()){
                                        system.debug('subProduct.prices:::'+subProduct.prices);
                                        for(OnlineOrders_Wrapper.Prices priceDetails: subProduct.prices){
                                            if(priceDetails.eventCode.equalsIgnoreCase('MTLY')){
                                                tempOrder.listPrice = priceDetails.rate;
                                            }else if(priceDetails.eventCode.equalsIgnoreCase('DISC')){
                                                tempOrder.discount = priceDetails.rate;
                                            }
                                        }
                                    }
                                    
                                }
                            }
                        }
                        tempOrder.deliveryDate = physicalProductOrdersZ.requestedDeliveryDate;
                        //tempOrder.deliveryDate = CustomerOrder.requestedDeliveryDate;//OnlineOrders_Wrapper.requestedDeliveryDate;
                        tempOrder.productType = Label.OnlineOrder_Subscription;
                        tempOrder.productName = 'N/A';
                        tempOrder.voucher = 'N/A';
                        //tempOrder.voucherAmount = 'N/A';
                        OrdersToDisplay.add(tempOrder);
                        
                    }
                }
            }
        }
        return OrdersToDisplay;
    }
}