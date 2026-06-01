/*********************************************************************************************************************
* Author	:Frederik Kastrup Nissen
* Date		:15 February, 2018
* Purpose	:Wrapper class used to for sending Online Orders data to JS controller in Online Orders component
* 			 
********************************************************************************************************************/

public class OnlineOrders_OnlineOrders {
    
    @AuraEnabled
    public string deliveryDate {get; set;}
    @AuraEnabled
    public string productType {get; set;}
    @AuraEnabled
    public string productName {get; set;}
    @AuraEnabled
    public string subscriptionName {get; set;}
    @AuraEnabled
    public decimal discount {get; set;}
    @AuraEnabled
    public decimal listPrice {get; set;}
    @AuraEnabled
    public string voucher {get; set;}
    @AuraEnabled
    public decimal voucherAmount {get; set;}
    @AuraEnabled
    public string phoneNumber {get; set;}
    
    public OnlineOrders_OnlineOrders() {}

    
}