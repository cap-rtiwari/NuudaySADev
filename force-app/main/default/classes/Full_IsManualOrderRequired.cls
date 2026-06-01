/*
*    @author    Vasantha Lakshmi - Nuuday
*    @Date      9/01/2020
*    @Purpose   Endpoint when called by external system verifies
                whether 'Manual Order Processing is required' based on terms and manual ordering checkmark in Salesforce
*/
@RestResource(urlMapping='/v1/IsManualOrderRequired/*')
global class Full_IsManualOrderRequired {
    public static Boolean customerExists=false,manualProcessing=false;
    public static Integer gracePeriodDays;
    
    /*
     * Method having input parameters for rest service (Account KIS or CVR number) and information returned as a 
     * wrapper JSON String containingcustomer Info.
     */
    @HttpGet
    global static void isManualOrderChecked(){
        Boolean getToken = false;
        String inParType,inParVal,inParToken,response;
        
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        inParType= req.params.get('par_type');
        inParVal= req.params.get('par_value');  
        system.debug('Type'+inParType+'value: '+inParVal);   
        // Check for the CVR number or the KIS number coming from the parameters of the rest service.
        if(inParType != null) {
            if(inParType.equalsIgnoreCase('cvr')) {
                response = verifyAccTermsWithCVR(inParVal);    
            }
            else if(inParType.equalsIgnoreCase('kis')) {
                response = verifyAccTermsWithKIS(inParVal);
            }
        }
        res.addHeader('Content-Type', 'application/json');
        res.responseBody = Blob.valueOf(response);
    }
    
    /*
     * Method to get all the Accounts from the CVR number and then populate the CustomerAgreementInfoWrapper
     *  and return the serialized JSON to the rest service.
     */
    public static String verifyAccTermsWithCVR(String inParVal){
        Map<Id,Account> accountsMap = new  Map<Id,Account>([Select Id,CVR__c,KIS_Number__c
                                                           From Account
                                                           Where CVR__c =:inParVal ]);
        
        return getCustomerAgreementFromAccount(accountsMap.keySet());
    }
    /*
     *  Method to get the Account from the KIS number and then populate the CustomerAgreementInfoWrapper
     *  and return the serialized JSON to the rest service.
     */
    public static String verifyAccTermsWithKIS(String inParVal){
        Map<Id,Account> accountsMap = new  Map<Id,Account>([Select Id,CVR__c,KIS_Number__c
                                                           From Account
                                                           Where KIS_Number__c =:inParVal ]);
        
        return getCustomerAgreementFromAccount(accountsMap.keySet());
    }
    
    /*
     * Method to retrieve the Customer Agreement records from the Account list and send the Account Set records to get the Terms associated.
     */
    public static String getCustomerAgreementFromAccount(Set<Id> accountSet){
        String custAgreementInfo;
        Boolean manualHandlingCheck = false;
        List<ABSplan_Product__c> customerAgreementList = new List<ABSplan_Product__c>();
        // Retreive the Recordtype Mobile NABS from the Customer agreement object.
        Recordtype recordtypeNABS = [Select Id,DeveloperName from Recordtype
                                     Where SobjectType = 'ABSplan_Product__c' 
                                     And DeveloperName = 'Mobile'
                                     LIMIT 1];
        if(accountSet != null && accountSet.size() > 0){
            customerExists = true;
            // Retrieve the Customer agreement of Mobile NABS recordtype from the Account List.
            if(recordtypeNABS != null){
                customerAgreementList = [Select Id,Manual_handle_of_NABS_order__c,Account__c
                                         From ABSplan_Product__c
                                         Where Account__c IN :accountSet
                                         And RecordtypeId =:recordtypeNABS.Id
                                         And Active__c = true];
            }
        	// If Customer agreement doesnt exist, pass the list of Accounts to get the terms associated.
            if(customerAgreementList.size() > 0){
                manualHandlingCheck = getManualHandlingInfoFromCustAgreement(customerAgreementList);
            }
            custAgreementInfo = populateCustomerAgreementInfoResponse(accountSet,customerExists,manualHandlingCheck);
        }else{
            custAgreementInfo = populateCustomerAgreementInfoResponse(null,false,false);
        }
        return custAgreementInfo;
    }
    /*
     * Method to check if the Manual processing in checked in any of the Customer Agreement record associated to the request KIS/CVR number.
     */
    public static Boolean getManualHandlingInfoFromCustAgreement(List<ABSplan_Product__c> customerAgreementList){
        List<AccountContractTermInfo__c> accWithTerms = new List<AccountContractTermInfo__c>();
        if(customerAgreementList != null && customerAgreementList.size() > 0){
            for(ABSplan_Product__c absplan :customerAgreementList){
                // Set the ManualProcessing based on the value in the Manual_handle_of_NABS_order__c checkbox in atleast one of the Customer Agreement records. 
                if(absplan.Manual_handle_of_NABS_order__c){
                    manualProcessing = true;
                    break;
                }
            }
        }
        return manualProcessing;
    }
    
    /*
     * Method to populate the Customer Info values of the wrapper class from the ACTI record and the manual processing information from the customer agreement.
     */
    public static String populateCustomerAgreementInfoResponse(Set<Id> accIds,Boolean customerExists, Boolean manualProcessing){
        
        List<AccountContractTermInfo__c> accWithTerms = new List<AccountContractTermInfo__c>();
        if(accIds != null && accIds.size() > 0){
            // Get only the Cancellation terms from the product group those beong to NABS.
            accWithTerms = [SELECT Account_Master_Detail__r.Name,LastModifiedDate, Cancellation_term__c,Product_Group__c,Account_Master_Detail__r.KIS_Number__c
                                FROM AccountContractTermInfo__c 
                                WHERE Account_Master_Detail__c IN :accIds
                                AND Product_Group__c IN ('Mobile Broadband','Indoor Mobile Coverage (VIP Sites)','Employee Concepts - Mobile','Mobile Phones','Mobile Telephony')
                            	AND (Cancellation_term__c != null OR Cancellation_term__c != '')
                            	AND IsActive__c = true
                                ORDER BY LastModifiedDate DESC
                                LIMIT 1];
        }
        
        if(accWithTerms != null && accWithTerms.size() > 0){
            // If there is a Cancellation days term, manual ordering is set to true.
            manualProcessing = true;
            // Populate the Graceperiod value from the Cancellation Term field. If not present, pass it as null.
            gracePeriodDays = Integer.valueOf(accWithTerms[0].Cancellation_term__c);
        } 
        // Populate the wrapper fields to populate the customer Info to be sent.
        CustomerAgreementInfoWrapper CAInfo = new CustomerAgreementInfoWrapper();
        CAInfo.CustomerExists = customerExists;
        CAInfo.GracePeriodDays = gracePeriodDays;
        CAInfo.RequiresManualOrderProcessing = manualProcessing;
        
        return JSON.serialize(CAInfo);
    }
    
    // Wrapper class
    global Class CustomerAgreementInfoWrapper{
        public Boolean CustomerExists;
        public Integer GracePeriodDays;
        public Boolean RequiresManualOrderProcessing;
    }

}