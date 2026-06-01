@isTest
public class Full_isManualOrderRequiredTest {
    
    Static String servicesPath = '/services/apexrest/v1/IsManualOrderRequired';
    Static String URIPath = System.Url.getSalesforceBaseURL().toExternalForm() + servicesPath;   
    
    @TestSetup
    static void makeData(){
        
        List<Account> listAccount = TestDataUtil.createNewAccount(20);
        Insert listAccount;
        //Accounts with KIS having token
        listAccount[0].KIS_Number__c = '123456789-1';           
        listAccount[0].Order_Entitlement_Token__c = 'Token01';
        //Account with no token
        listAccount[1].KIS_Number__c = '123456789-2';
        //Accounts with CVR Number having only one account which has token.     
        listAccount[2].CVR__c = '1234567890';
        listAccount[3].CVR__c = '1234567890';
        listAccount[4].CVR__c = '1234567890';
        listAccount[5].CVR__c = '1234567890';
        listAccount[6].CVR__c = '1234567890';
        listAccount[3].KIS_Number__c = '1234567891';
        listAccount[3].Order_Entitlement_Token__c = 'Code001';
        //Accounts with CVR Number having only one account which has token.     
        listAccount[7].CVR__c = '1234567891';
        listAccount[8].CVR__c = '1234567891';
        listAccount[9].CVR__c = '1234567891';
        listAccount[10].CVR__c = '1234567891';
        listAccount[11].CVR__c = '1234567891';
        listAccount[3].KIS_Number__c = '123456777';
        update listAccount;
        
        ABSplan_Product__c ABSP = new ABSplan_Product__c(Account__c = listAccount[0].Id,Name = 'ABSPlan Test',Manual_handle_of_NABS_order__c=true,recordTypeId = Schema.SObjectType.ABSPlan_product__c.RecordTypeInfosByName.get('Mobile Nabs').RecordTypeId );
        Insert ABSP;
        
        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(2);
        for(Opportunity opp :createoppys){
            opp.AccountId = listAccount[0].Id;
            opp.Old_ACV_value__c = 1234;
        }
        Insert createoppys;
        
         //Creating Contract to create ContractTermInfo__c
       List<Contract> createActiveContracts = TestDataUtil.createActiveContract(listAccount[0].Id,createoppys[0].Opportunity_Number__c,'Home Office Connections');
       
        //Creating ContractTermInfo__c to create AccountContractTermInfo__c
        ContractTermInfo__c CTIObj = new ContractTermInfo__c();
        CTIObj.Contract__c = createActiveContracts[0].Id;
        CTIObj.Cancellation_Term__c = 10;
        CTIObj.Product_Group__c = 'Mobile Telephony';
        Insert CTIObj;
        
        AccountContractTermInfo__c ACTIObj = new AccountContractTermInfo__c();
        ACTIObj.Account_Master_Detail__c = listAccount[0].Id;
        ACTIObj.Contract_term_info_Master_Detail__c = CTIObj.Id;
        Insert ACTIObj;
        
    }
    
    //Test to verify token match in Salesforce based on KIS Nr
    @isTest
    static void testManualOrderChecked() {    
   
    RestRequest req = new RestRequest(); 
    RestResponse res = new RestResponse();    
    
    req.requestURI = URIPath;  
    req.addParameter('par_type','kis');
    req.addParameter('par_value','123456789-1');
         
        
    req.httpMethod = 'GET';
    RestContext.request = req;
    RestContext.response = res;
        
    Full_IsManualOrderRequired.isManualOrderChecked(); 
    
    Full_IsManualOrderRequired.CustomerAgreementInfoWrapper wrapObj = (Full_IsManualOrderRequired.CustomerAgreementInfoWrapper)System.JSON.deserialize(res.responseBody.toString(),Full_IsManualOrderRequired.CustomerAgreementInfoWrapper.class);
    System.assertEquals(wrapObj.CustomerExists, true,'Terms not present');       
    }
    
    //Test to ManaulOrderCheck based on CVR Nr not present
    @isTest
    static void testManaulOrderCheckedOnCVRNotPresent() {    
   
    RestRequest req = new RestRequest(); 
    RestResponse res = new RestResponse();    
    
    req.requestURI = URIPath;  
    req.addParameter('par_type','cvr');
    req.addParameter('par_value','1234567891');
         
        
    req.httpMethod = 'GET';
    RestContext.request = req;
    RestContext.response = res;
        
    Full_IsManualOrderRequired.isManualOrderChecked(); 
    
    Full_IsManualOrderRequired.CustomerAgreementInfoWrapper wrapObj = (Full_IsManualOrderRequired.CustomerAgreementInfoWrapper)System.JSON.deserialize(res.responseBody.toString(),Full_IsManualOrderRequired.CustomerAgreementInfoWrapper.class);
    System.assertEquals(wrapObj.CustomerExists, true,'Terms not present'); 
    }    
}