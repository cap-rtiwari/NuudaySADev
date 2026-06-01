public without sharing class FAS_Utility {
    public static String getUserViewRedirectionURL() {
        system.debug('in FAS_Utility.....');
        string redirectURL = '';
        system.debug('UserInfo.getUITheme():::' + UserInfo.getUITheme());
        if (UserInfo.getUITheme().containsIgnoreCase('Theme4d')) {
            redirectURL = '/one/one.app#/alohaRedirect';
        }
        system.debug('redirectURL:::' + redirectURL);
        return redirectURL;
    }

    public static String makeAPICall(String endpoint) {
        //As of now hitting a dummy api just to see if the api call is possible and response is not used.
        //Preparing Http request to perform web service callout
        Http h = new Http();
        HttpRequest request = new HttpRequest();

        // Set endpoint to ITSG resource
        // https://itsg.test.tdc.dk:8444/bc/itsb/fas/s1?requesttype=OPEN&daysback=30&queryby=FASOID&queryvalue=12345670
        //https://itsg.test.tdc.dk:8444/bc/cpq
        //request.setEndpoint('https://itsg.test.tdc.dk:8444/bc/itsb/fas/s1?requesttype=OPEN&daysback=30&queryby=FASOID&queryvalue=12345670');
        request.setEndpoint(endpoint);

        // Set timeount to maximum desired time Salesforce should wait for a response
        request.setTimeout(120000);

        // Assign the ITSG certificate to the request
        //request.setClientCertificateName('itsg');
        request.setClientCertificateName(Label.ITSG_Certificate_Name);

        // Set request method
        request.setMethod('GET');

        // Set request content type
        request.setHeader('Content-Type', 'application/json');

        // Make the callout
        try {
            HttpResponse response = h.send(request);

            // Output the response to debug log
            System.debug('-----------' + response);
            if (response.getStatus() == '200') {
                return response.getBody();
            }
            else {
                system.debug('-----' + response.getBody());
                String errorRecordName = FAS_Utility.insertExceptionLog(endpoint, response.toString());
                return Label.FAS_error_in_Integration + '\n' + Label.FAS_Error_message + errorRecordName;
            }
        } catch (CalloutException e) {
            return 'Callout exception :' + e.getMessage();
        }
    }
    //Method to format the Date time values of json string
    //For example, a date like 2017-10-03T08:43:08 should look like 03-10-2017 – 08:43:08 . The format is DD-MM-YYYY – hh:mm:ss
    @AuraEnabled
    public static String formatDateValue(String str) {
        if (str == null || str == '') {
            return '';
        }
        system.debug('str:::' + str);
        String formatedStr = '';
        if (str.equalsIgnoreCase('1753-01-01T00:00:00')) {
            return label.FAS_No_Date_Specified;
        }
        //YYYY
        formatedStr += str.subString(0, 4);

        //MM
        formatedStr += '-';
        formatedStr += str.subString(5, 7);
        //DD
        formatedStr += '-';
        formatedStr += str.subString(8, 10);

        formatedStr += ' - ';
        //hh:mm:ss
        formatedStr += str.subString(11, str.length());
        system.debug('formatedStr:::' + formatedStr);
        return formatedStr;
    }
    //Method to insert error details in ProcessTransaction__c object.  
    @AuraEnabled
    public static String insertExceptionLog(String endpoint, String errorMsg) {
        ProcessTransaction__c rec = new ProcessTransaction__c();
        rec.Process__c = 'Salesforce FAS';
        rec.Request_Details__c = endpoint;
        rec.Error_Message__c = errorMsg.length() > 32767 ? errorMsg.subString(0, 32767) : errorMsg;
        insert rec;
        system.debug('-----------' + rec);
        return rec.Id;
    }
}