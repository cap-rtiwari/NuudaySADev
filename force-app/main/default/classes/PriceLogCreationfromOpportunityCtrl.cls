/*********************************************************************************************************************
*   Author  :Uday Kumar Karekallu
*   Date    :17/Oct/2019
*   Purpose :Used to handle Price Log records creation and update
**********************************************************************************************************************/
public  with sharing class PriceLogCreationfromOpportunityCtrl {
    
    
    @AuraEnabled 
    public static Boolean validateAccess(){     
        Boolean isValid = false;
        //SOQL to get check logged in user is part of permission set
        AggregateResult agresult = [SELECT count(Id) FROM PermissionSetAssignment 
                                    WHERE AssigneeId =: Userinfo.getUserId() AND PermissionSet.Name = 'Price_Log_Object_Access'] ;
        
        isValid = Integer.valueOf(agresult.get('expr0')) > 0 ? true : false ;
        
        return isValid;
    }
    
    @AuraEnabled 
    public static Map<Id, String> fetchPriceLogRecordTypes(String objectName,Boolean verifyPermission ){     
        
        Map<Id, String> recordTypeMap = LEXBase.fetchRecordTypeValues(objectName);
        
        return recordTypeMap;
        
    }
    
    @AuraEnabled 
    public static String getSession(String OppyId,String PriceLogType){     
        String urlVal = '';
     
        //prepare URL to lauch X-author app for Price log
        if(PriceLogType.contains('Access')){
            urlVal  = 'xauthorforexcel:export '+System.Label.AccessPriceLogAppId + ' ' + OppyId + ' '+ UtilityController.getSessionIdFromVFPage() + ' ' + System.URL.getSalesforceBaseUrl().toExternalForm();
        }else {
            urlVal  = 'xauthorforexcel:export '+System.Label.MobilePriceLogAppId + ' ' + OppyId + ' '+ UtilityController.getSessionIdFromVFPage() + ' ' + System.URL.getSalesforceBaseUrl().toExternalForm();
        }
        
        return urlVal;
    }
}