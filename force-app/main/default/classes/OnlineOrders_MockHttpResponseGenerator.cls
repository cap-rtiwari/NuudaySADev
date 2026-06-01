/*********************************************************************************************************************
* Author	:Frederik Kastrup Nissen
* Date		:27 February, 2018
* Purpose	:Mock response for testing lightning component Online Orders apex controller. 
* 			 Used for testing five cases: bundle results, zero results, handset results, subscription results, and exceptions
********************************************************************************************************************/
@isTest
global class OnlineOrders_MockHttpResponseGenerator implements HttpCalloutMock {
    
    global HTTPResponse respond(HTTPRequest req) {
        String bundleResult = '{'+
            '   \"cvr\":\"30354389\",'+
            '   \"physicalProductOrders\":['+
            '      {'+
            '         \"customerOrder\":{'+
            '            \"accountOrders\":['+
            '               {'+
            '                  \"physicalProductOrders\":['+
            '				{'+
            '              			\"subsidy\": {'+
            '               		 \"agreementLength\": 0,'+
            '                		\"subsidy\": 1700,'+
            '               		 \"databaseKey\": 0'+
            '              			},'+
            '                        \"variantId\":\"27066\",'+
            '                        \"appleDep\":false,'+
            '                        \"subscriptionProductName\":\"TDC Erhverv Works Mobil 40GB\",'+
            '                        \"subscriptionPhoneNo\":\"23849054\",'+
            '                        \"listPrice\":5700.0,'+
            '                        \"productName\":\"Samsung Galaxy S8 Plus 64GB Midnight blue\"'+
            '                     }'+
            '                  ],'+
            '                  \"physicalProductVoucher\":\"TEST-2017-2905\",'+
            '                  \"physicalProductVoucherAmount\":0.0'+
            '               }'+
            '            ]'+
            '         },'+
            '         \"orderReferenceNo\":\"OSB008112991\",'+
            '         \"requestedDeliveryDate\":\"2018-02-23\",'+
            '         \"terminateExistingBroadband\":false'+
            '      }'+
            '   ]'+
            '}';
        
        String zeroResult =
            '{'+
            '   \"cvr\":\"30354390\",'+
            '   \"physicalProductOrders\":['+
            '      {'+
            '         \"customerOrder\":{'+
            '            \"accountOrders\":['+
            '               {'+
            '                  \"physicalProductOrders\":[]'+ 
            '}' +
            ']'+
            '}' + 
            '}' + 
            ']'+
            '}';
        
        String handsetResult = '{'+
            '   \"cvr\":\"30354391\",'+
            '   \"physicalProductOrders\":['+
            '      {'+
            '         \"customerOrder\":{'+
            '            \"accountOrders\":['+
            '               {'+
            '                  \"physicalProductOrders\":['+
            '				{'+
            '              			\"subsidy\": {'+
            '               		 \"agreementLength\": 0,'+
            '                		\"subsidy\": 1700,'+
            '               		 \"databaseKey\": 0'+
            '              			},'+
            '                        \"variantId\":\"27066\",'+
            '                        \"appleDep\":false,'+
            '                        \"listPrice\":5700.0,'+
            '                        \"productName\":\"Samsung Galaxy S8 Plus 64GB Midnight blue\"'+
            '                     }'+
            '                  ],'+
            '                  \"physicalProductVoucher\":\"TEST-2017-2905\",'+
            '                  \"physicalProductVoucherAmount\":0.0'+
            '               }'+
            '            ]'+
            '         },'+
            '         \"orderReferenceNo\":\"OSB008112991\",'+
            '         \"requestedDeliveryDate\":\"2018-02-23\",'+
            '         \"terminateExistingBroadband\":false'+
            '      }'+
            '   ]'+
            '}';
        
        String subscriptionResult = '{'+
            '   \"cvr\":\"30354392\",'+
            '   \"physicalProductOrders\":['+
            '      {'+
            '         \"customerOrder\":{'+
            '            \"accountOrders\":['+
             '{'+
            '            "subscriptionOrders": ['+
            '              {'+
            '                "subscription": {'+
            '                  "subscriptionId": "25370771",'+
            '                  "products": [],'+
            '                  "parentAccountNo": 0,'+
            '                  "employee": false,'+
            '                  "pending": false,'+
            '                  "subscribedToAutoRefill": false,'+
            '                  "pendingInOSM": false,'+
            '                  "foundInWholesale": false,'+
            '                  "paysForAccount": true'+
            '                },'+
            '                "productOrders": ['+
            '                  {'+
            '                    "product": {'+
            '                      "productRelations": [],'+
            '                      "productName": "TDC Erhverv Works Mobil 8GB",'+
            '                      "productCode": "SCALE_M_32_395_27",'+
            '                      "prices": ['+
            '                        {'+
            '                          "eventCode": "MTLY",'+
            '                          "rate": 431.66,'+
            '                          "priceType": "recurringPrice",'+
            '                          "freeForSelfService": false,'+
            '                          "rateExclVat": 345.328'+
            '                        },'+
            '                        {'+
            '                          "eventCode": "DISC",'+
            '                          "rate": 0.0,'+
            '                          "priceType": "recurringPrice",'+
            '                          "freeForSelfService": false,'+
            '                          "rateExclVat": 0.0'+
            '                        }'+
            '                      ],'+
            '                      "pairBondingRequiredForUpgrade": false,'+
            '                      "portedProductInd": false,'+
            '                      "payer": false,'+
            '                      "user": false,'+
            '                      "payerAccountNo": 0,'+
            '                      "recommended": false,'+
            '                      "owner": false'+
            '                    }'+
            '                  }'+
            '                ],'+
            '                "action": "ADD"'+
            '              },'+
            '              {'+
            '                "productOrders": ['+
            '                  {'+
            '                    "product": {'+
            '                      "productRelations": [],'+
            '                      "productName": "Mobilpakker",'+
            '                      "productCode": "SCALE_B_32_396_33",'+
            '                      "prices": ['+
            '                        {'+
            '                          "eventCode": "MTLY",'+
            '                          "rate": 0.0,'+
            '                          "priceType": "recurringPrice",'+
            '                          "freeForSelfService": false,'+
            '                          "rateExclVat": 0.0'+
            '                        },'+
            '                        {'+
            '                          "eventCode": "DISC",'+
            '                          "rate": 0.0,'+
            '                          "priceType": "recurringPrice",'+
            '                          "freeForSelfService": false,'+
            '                          "rateExclVat": 0.0'+
            '                        }'+
            '                      ],'+
            '                      "pairBondingRequiredForUpgrade": false,'+
            '                      "portedProductInd": false,'+
            '                      "payer": false,'+
            '                      "user": false,'+
            '                      "payerAccountNo": 0,'+
            '                      "recommended": false,'+
            '                      "owner": false'+
            '                    }'+
            '                  }'+
            '                ],'+
            '                "action": "ADD"'+
            '              }'+
            '            ],'+
            '            "physicalProductOrders": []'+
            '          }'+
            ' ]' +
            ' },' +
            ' 		  \"orderReferenceNo\":\"OSB008112991\",'+
            '         \"requestedDeliveryDate\":\"2018-02-23\",'+
            '         \"terminateExistingBroadband\":false'+ 
            ' }' +
            ' ]' +
            ' }';
        
            String ExceptionResult =
            '{'+
            '   \"cvr\":\"30354393\",'+
            '   \"physicalProductOrders\":['+
            '      {'+
            '         \"customerOrder\":{'+
            '            \"accountOrders\":['+
            '               {'+
            '                  \"physicalProductOrders\":[]'+ 
            '}' +
            ']'+
            '}' + 
            '}' + 
            ']'+
            '}';

        HttpResponse res = new HttpResponse();  
        if(req.getEndpoint().containsIgnoreCase(Label.OnlineOrder_EndPoint) && req.getBody().contains('30354389')){
            system.debug('sending response for bundle');
            res.setBody(bundleResult);
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
        }else if(req.getEndpoint().containsIgnoreCase(Label.OnlineOrder_EndPoint) && req.getBody().contains('30354390')){
            system.debug('sending response for zero result');
            res.setBody(zeroResult);
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
        } else if(req.getEndpoint().containsIgnoreCase(Label.OnlineOrder_EndPoint) && req.getBody().contains('30354391')){
            system.debug('sending response for handset');
            res.setBody(handsetResult);
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
        } else if(req.getEndpoint().containsIgnoreCase(Label.OnlineOrder_EndPoint) && req.getBody().contains('30354392')){
            system.debug('sending response for subscription');
            res.setBody(subscriptionResult);
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
        } else if(req.getEndpoint().containsIgnoreCase(Label.OnlineOrder_EndPoint) && req.getBody().contains('30354393')){
            system.debug('sending response for subscription');
            res.setBody(ExceptionResult);
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400);
        }         
        return res;
    }
    
}