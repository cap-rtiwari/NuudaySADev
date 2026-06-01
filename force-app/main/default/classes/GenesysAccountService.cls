/*****************************************************************************************************
* @name : GenesysAccountService
* @description : To provide account, segment and owner information to Genesys based on the input provided by Genesys.
This API is called for all incoming call and helps to route the call to SMB agent in case of SMB Acocunt

*****************************************************************************************************/
@RestResource(urlMapping = '/accountservice/*')
/** 
    * @description : Get Method
*/
global with sharing class GenesysAccountService {
    @HttpGet
     /**
     * @description : Get Account Information
     * @return : dataWrapper
    */
    global static GenesysResponse getAccounts() {
        //
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;        
        Map < Id, String > mostRecentRecordInfo = new Map < Id, String > ();
        Set < Id > accIds = new Set < Id > ();
        Map < Id, Account > accsMap = new Map < Id, Account >();
        
        GenesysResponse dataWrapper = new GenesysResponse(); 
        
        String pType = GenesysAccServiceHelper.getType(req);
        String pValue = req.requestURI.substring(req.requestURI.lastIndexOf('/') + 1);
        try {
        accIds = GenesysAccServiceHelper.getAccountIds(pType, pValue);
        Integer numOfAccounts = accIds.size();
        if(accIds!=null){
            accsMap = GenesysAccServiceHelper.getAccountMap(accIds);
        }              
        if (!accsMap.isEmpty()) {
            mostRecentRecordInfo = GenesysAccServiceHelper.getMostRecentLastModified(accsMap);
            List < GenesysWrapper.AccountWrapper > accWrappers = getWrapperData(accsMap,mostRecentRecordInfo);
            dataWrapper.recordData = accWrappers;
        }
            if (accIds==null || dataWrapper.recordData==null ) {
                //No record/account found with given input
                dataWrapper.noOfMatches = numOfAccounts;
                dataWrapper.statusCode = 204;
                
            }
            if (dataWrapper.recordData!=null) {
                //success
                dataWrapper.noOfMatches = numOfAccounts;
                dataWrapper.statusCode = 200;
            }
        } catch (Exception e) {
            //internal server error status code
            dataWrapper.statusCode = 500;
            System.debug(LoggingLevel.DEBUG, 'Exception occured :'+e.getMessage()+ 'at line number' +e.getLineNumber());
        }
        return dataWrapper;
    }
    /**
     * @description getWrapperData
     * @param accsMap 
     * @param mostRecentRecordInfo
     * @return List<GenesysWrapper.AccountWrapper>
    */
    public static List<GenesysWrapper.AccountWrapper> getWrapperData(Map < Id, Account > accsMap, Map < Id, String > mostRecentRecordInfo ){
        //getWrapperData
        List < GenesysWrapper.AccountWrapper > accWrappers = new List < GenesysWrapper.AccountWrapper >();  
        for (Id acc: accsMap.keySet()) {
                GenesysWrapper.AccountWrapper wrapper = new GenesysWrapper.AccountWrapper();
                wrapper.accountId = acc;
                if (mostRecentRecordInfo.get(acc) != null) {
                    wrapper.ownerMid = mostRecentRecordInfo.get(acc);
                } else {
                    wrapper.ownerMid = '';
                }
                wrapper.segmentLevel = accsMap.get(acc).Segment_Level2__c;
                accWrappers.add(wrapper);
            }
    return accWrappers;
    }
    
     /**
     * @description : getWrapperData
     */
    global class GenesysResponse {
        //Wrapper for response
        public Integer noOfMatches;
        public Integer statusCode;        
        public List < GenesysWrapper.AccountWrapper > recordData;
    }
}