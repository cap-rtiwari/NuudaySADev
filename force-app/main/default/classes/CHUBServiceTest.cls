/**********************************************************************************************************
* @author: Sebastian Pigulak
* @date: 14-02-2022
*
*
*@Test class: CHUBServiceTest
*@purpose: Testing contents of CHUBService & CHUBProductWrapper
*
* Modification Log :
* --------------------------------------------------------------------------------------
* Developer        Date             Jira No     Description
* -------------    -----------      ----------  ----------

**********************************************************************************************************/

@isTest
public with sharing class CHUBServiceTest {

    // Method will cover positive scenario for getCustomerServiceProducts with valid lid
    @isTest public static void getCustomerServiceProductsPositiveTest(){
        CHUBProductWrapper chubResponseWrapper = new CHUBProductWrapper();
        // Set mock callout class
        Test.setMock(HttpCalloutMock.class, new MockCHUBCalloutResponseGenerator());
        Test.startTest();
        chubResponseWrapper = CHUBService.getCustomerServiceProducts('EF514531');
        System.debug('response: '+chubResponseWrapper);
        Test.StopTest();
        System.assert(chubResponseWrapper.CustomerServiceProducts.size() > 0);
        Boolean isServiceProductFound = false;
        for(CHUBProductWrapper.cls_CustomerServiceProducts product : chubResponseWrapper.CustomerServiceProducts) {
            if(product.isService == true) {
                isServiceProductFound = true;
            }
        }
        System.assertEquals(true, isServiceProductFound, 'Service product should be present.');
    }

    // Method will cover negative scenario for getCustomerServiceProducts. Status code is 500 and response body is blank
    @isTest public static void getCustomerServiceProductsReadTimeOutNegativeTest(){
        CHUBProductWrapper chubResponseWrapper = new CHUBProductWrapper();
        // Set mock callout class
        Test.setMock(HttpCalloutMock.class, new MockCHUBCalloutResponseGenerator());
        Test.startTest();
        chubResponseWrapper = CHUBService.getCustomerServiceProducts('EF1334567');
        System.assert(chubResponseWrapper.ReplyInfo.StatusMessage.contains('Could not get products from CHUB'));
        Test.StopTest();
    }

    // Method will cover negative scenario for getCustomerServiceProducts where no products are returned from CHUB
    @isTest public static void getCustomerServiceProductsNotFoundNegativeTest(){
        CHUBProductWrapper chubResponseWrapper = new CHUBProductWrapper();
        // Set mock callout class
        Test.setMock(HttpCalloutMock.class, new MockCHUBCalloutResponseGenerator());
        Test.startTest();
        chubResponseWrapper = CHUBService.getCustomerServiceProducts('EF123456');
        Test.StopTest();
        System.debug('response: '+chubResponseWrapper.ReplyInfo.StatusMessage );
        System.assert(chubResponseWrapper.ReplyInfo.StatusMessage.contains('No products found for (given combination of) lid and/or aftaleNr'));
    }
}