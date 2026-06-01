/**
 * @description       : Provides method(s) to interact with CHUB through ITSG. Uses PingID as Auth. Provider and ITSG certificate
 * @author            : Lars Østergaard
 * @group             :
 * @last modified on  : 02-16-2022
 * @last modified by  : Sebastian Pigulak
 * Modifications Log
 * Ver  Date        Author              Modification
 * 1.0  2021-04-14  Lars Østergaard     Initial Version
 * 1.1  2021-04-22  Lars Østergaard     Added inner classes to parse JSON response
 * 1.2  2022-02-16  Sebastian Pigulak   Extracted wrapper class and changed auth method to use access token
**/

public without sharing class CHUBService {

    // Used for getting normal and service products present on a given LID..
    @AuraEnabled
    public static CHUBProductWrapper getCustomerServiceProducts(String LID) {
        HttpResponse response;
        CHUBProductWrapper CHUBResponseWrapper = new CHUBProductWrapper();

        try {
            HttpWrapper httpWrapper = new HttpWrapper();
            httpWrapper.endPoint = UtilityController.getEndpoint('ITSG') + 'itsb/chub/json/gcsp?UserId=LOB&lid=' + LID;
            httpWrapper.method = 'GET';
            httpWrapper.requestHeadersMap = chubRequestHeader();
            httpWrapper.process = 'CHUB Get Products';
            httpWrapper.className = 'CHUBService';
            httpWrapper.classMethodName = 'getCustomerServiceProducts';
            httpWrapper.clientCertificateName = 'itsg';
            System.debug('httpWrapper: '+httpWrapper);
            response = UtilityController.invokeRestService(httpWrapper);
            System.debug('response: '+response);
            if (httpWrapper.successHttpStatusCodes.contains(response?.getStatusCode())) {
                CHUBResponseWrapper = parseCompleteCHUBResponse(response.getBody());
                if (CHUBResponseWrapper.CustomerServiceProducts != null)
                    CHUBResponseWrapper = setIsServiceFlag(CHUBResponseWrapper);
            } else {
                throw new ChubServiceException();
            }
        } catch (Exception e) {
            String errMsg = 'Could not get products from CHUB. ' + Label.Chipper_TryAgain;

            CHUBResponseWrapper.ReplyInfo = new CHUBProductWrapper.cls_ReplyInfo();
            CHUBResponseWrapper.ReplyInfo.StatusMessage = errMsg;
            CHUBResponseWrapper.ReplyInfo.StatusCode = response.getStatusCode();
        }
        return CHUBResponseWrapper;
    }

    // create the CHUB Header for http requests
    private static Map<String,String> chubRequestHeader(){
        Map<String,String> requestHeader = new Map<String,String>();
        if(!Test.isRunningTest()){
            AuthProvider__mdt authProvider = [SELECT Id__c FROM AuthProvider__mdt WHERE DeveloperName = 'Nuuday_SSO' LIMIT 1];

            requestHeader = new Map<String,String>{
                    'Authorization' => 'Bearer ' + Auth.AuthToken.getAccessToken(authProvider.Id__c, 'Open ID Connect'),
                    'FROM' => UserService.getRunningUserFederationId()};
        }
        return requestHeader;
    }

    // set the isService flag that can be used by lwc client
    public static CHUBProductWrapper setIsServiceFlag(CHUBProductWrapper productWrapper){
        //the full response
        System.debug('CHUBProductWrapper: ' + productWrapper);
        System.debug('Reply info: ' + productWrapper.ReplyInfo);

        for(Integer i = 0; i < productWrapper.CustomerServiceProducts.size(); i++) {
            if(String.isNotBlank(productWrapper.CustomerServiceProducts[i].Service)) {
                productWrapper.CustomerServiceProducts[i].isService = true;
            }
        }

        return productWrapper;
    }

    // will deserialize the complete response JSON into appropriate objects
    public static CHUBProductWrapper parseCompleteCHUBResponse(String json) {
        system.debug('CHUB Response: ' + json);
        CHUBProductWrapper result;
        result = (CHUBProductWrapper) System.JSON.deserialize(json, CHUBProductWrapper.class);
        if (result?.ReplyInfo == null) {
            throw new ChubServiceException();
        }
        return result;
    }
    public class ChubServiceException extends Exception {}
}