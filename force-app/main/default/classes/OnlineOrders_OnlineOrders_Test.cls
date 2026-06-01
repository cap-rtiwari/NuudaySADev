@isTest
private class OnlineOrders_OnlineOrders_Test {
	
    @isTest
    private static void testOnlineOrdersClass() {
        
        OnlineOrders_OnlineOrders order = new OnlineOrders_OnlineOrders();
        order.deliveryDate = '2018-01-11';
        order.discount = 1700;
        order.listPrice = 5679.2;
        order.phoneNumber = '20162852';
        order.productName = 'Apple iPhone 8 Plus 64GB Space gray'; 
		order.productType = 'Bundle'; 
 		order.subscriptionName = 'TDC Erhverv Works Mobil 40GB'; 
 		order.voucher = 'TEST-2017-2905'; 
 		order.voucherAmount = 200; 
        
        system.assert(order != null);
    }  
    
}