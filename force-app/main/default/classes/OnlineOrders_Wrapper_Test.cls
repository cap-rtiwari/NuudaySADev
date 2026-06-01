/*********************************************************************************************************************
* Author	:Frederik Kastrup Nissen
* Date		:27 February, 2018
* Purpose	:Wrapper class used for to parse JSON response to Apex. Used by lightning component Online Orders
* 			 
********************************************************************************************************************/

@IsTest
public class OnlineOrders_Wrapper_Test {
	
	static testMethod void testParse() {
		String json = '{'+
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
        
		OnlineOrders_Wrapper obj = OnlineOrders_Wrapper.parse(json);
		System.assert(obj != null);
	}
}