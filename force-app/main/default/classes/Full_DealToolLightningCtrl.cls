/*
*   Author      :Accenture-Srinath Vallab
*   Date        :22/Oct/2019
*   Purpose     :This class is a new implementation of old Deal tool changing from visualforce page to lightning component.
*/
public with sharing class Full_DealToolLightningCtrl {
    //Method to get URL for xauthor using various parameters. It also involves getting a session id from util class (from a vf page). This seems to be the only way to get valid session id for xauthor.
    @AuraEnabled
    public static String geturlForDealTool(String accountId) {
        system.debug('accountId:::'+accountId);
        
        String urlVal  = 'xauthorforexcel:export '+ Label.X_AuthorAppId + ' ' + accountId+ ' ' + UtilityController.getSessionIdFromVFPage() + ' ' + System.URL.getSalesforceBaseUrl().toExternalForm();
        system.debug('urlVal:::'+urlVal);
        //Method call to update the usage details of Deal tool
        String myApp = 'Deal Tool';
        UpdateUsagedetails(accountId, myApp);
        return urlVal;
    }

    @AuraEnabled
    public static String geturlForConversionKit(String accountId) {
        
        //String urlVal  = 'xauthorforexcel:export '+ Label.ConversionKit + ' ' + UtilityController.getSessionIdFromVFPage() + ' ' + System.URL.getSalesforceBaseUrl().toExternalForm();
        String urlVal  = 'xauthorforexcel:export '+ Label.ConversionKit + ' ' + accountId + ' ' + UtilityController.getSessionIdFromVFPage() + ' ' + System.URL.getSalesforceBaseUrl().toExternalForm();

        system.debug('urlVal:::'+urlVal);
        String myApp = 'Conversion Kit';
        //Method call to update the usage details of Deal tool
        UpdateUsagedetails(accountId, myApp);
        return urlVal;
    }

    @AuraEnabled
    public static String geturlForFiberKit(String accountId) {
        
        //String urlVal  = 'xauthorforexcel:export '+ Label.ConversionKit + ' ' + UtilityController.getSessionIdFromVFPage() + ' ' + System.URL.getSalesforceBaseUrl().toExternalForm();
        String urlVal  = 'xauthorforexcel:export '+ Label.FiberKit + ' ' + accountId + ' ' + UtilityController.getSessionIdFromVFPage() + ' ' + System.URL.getSalesforceBaseUrl().toExternalForm();

        system.debug('urlVal:::'+urlVal);
        //Method call to update the usage details of Deal tool
        String myApp = 'Fiber Kit';
        UpdateUsagedetails(accountId, myApp);
        return urlVal;
    }
    //Wrapper class for Associating No of LIDs per account and Account informtion.
    public class AcctsNLidswrapper{
        @AuraEnabled
        public String linkUrl{get;set;}
        @AuraEnabled
        public String accountName{get; set;}
        @AuraEnabled
        public String KISNumber{get; set;}
        @AuraEnabled
        public String LidsCount {get; set;}
        @AuraEnabled
        public String parentAccountName{get; set;}
        @AuraEnabled
        public String parentAccountURL{get; set;}
        AcctsNLidswrapper(Account acc,Integer LidsCount){
            this.linkUrl = '/'+(string)acc.Id;
            this.accountName = acc.Name;
            this.KISNumber = acc.KIS_Number__c;
            this.LidsCount = String.valueOf(LidsCount);
            this.parentAccountName = acc.parent.Name;
            this.parentAccountURL = '/'+(String)acc.parentId;
        }
    }
    //Method to populate the list of accounts to be shown in the Deal tool page.
    @AuraEnabled(cacheable=true)
    public static List <AcctsNLidswrapper> getAccountLIDWrapperList(String accountId){
        List<AcctsNLidswrapper> AcctsNLidswrapperList = new List<AcctsNLidswrapper>();
        Map<Id,Account> AllchildrenMap  = new MAP<Id,Account>();
        Account a = [select KIS_Number__c,UltimateMotherKIS__c from Account where id = :accountId];
        String UKisnumber = a.UltimateMotherKIS__c;
        // This condition will check if the KIS and UltimateKIS numbers are same then it will take all the Accounts related to UltimateMotherKIS__c for process if not it will go
        //to the utility function to find the children below this Account.
        if(a.KIS_Number__c == a.UltimateMotherKIS__c){
            for(Account acc : [ select id, name, KIS_Number__c, Parent.name from Account Where UltimateMotherKIS__c =: a.KIS_Number__c and Parentid != NULL ]){
                Allchildrenmap.put(acc.id,acc);              
            }
        }else{
            AccountHierarchyUtilController ChildrenRequest= new AccountHierarchyUtilController();
            for (Account record: ChildrenRequest.IGetAllChildren(accountId,UKisnumber)) {
                Allchildrenmap.put(record.id,record);
            }
        }
        // Aggregate query used for getting Count of LIDs for specific Accounts
        AggregateResult[] groupedResults  = [SELECT  LID__c,Account__c   from DealToolData__c  where Account__c In: Allchildrenmap.KeySet() and LID__c != '' and Type__c = 'MobileInfo' group by LID__c,Account__c   ];
        
        MAP<ID,Integer> accountLidsMap = new  MAP<ID,Integer>();
        Integer Count = 0;
        
        for(AggregateResult aggResult: groupedResults ){
            if(accountLidsMap.ContainsKey((ID)aggResult.get('Account__c'))){
                Count = accountLidsMap.get((ID)aggResult.get('Account__c'));
                accountLidsMap.put((ID)aggResult.get('Account__c'),++Count);
            }else{
                accountLidsMap.put((ID)(String.valueOf(aggResult.get('Account__c')).subString(0,15)),1);
            }
        }
        
        // preparing data for wrapper class MAP
        for(ID accid:Allchildrenmap.KeySet()){
            
            if(!accountLidsMap.ContainsKey(accid)){
                accountLidsMap.put(accid,0);
            }
            
            AcctsNLidswrapper obj = new AcctsNLidswrapper(Allchildrenmap.get(accid),accountLidsMap.get(accid));
           // obj.acct = Allchildrenmap.get(accid);
           // obj.LidsCount = accountLidsMap.get(accid);
            //obj.linkUrl = '/'+(string)accid;
            AcctsNLidswrapperList.add(obj);
            
        }
        system.debug('AcctsNLidswrapperList:::'+AcctsNLidswrapperList);
        return AcctsNLidswrapperList;
    }

    //Method to insert the AccountHierarchyDealTool__c related list.
    @AuraEnabled(cacheable=false)
    public static boolean SaveChildren(String accountId) {
        return AccountHierarchyValidationController.hasBeenSaved(accountId);
    }


    // This function is used to record X-Author App User details on Account level as relaed list
    @future
    public static void UpdateUsagedetails(String accountId, String App){
        system.debug('UpdateUsagedetails.....');
        Deal_Tool_Usage__c DTUObj = new Deal_Tool_Usage__c();
        DTUobj.Account__c = accountId ;
        DTUobj.User_Name__c = Userinfo.getName() ;
        
        List<UserRole>  urole = new List<UserRole>();
        urole = [SELECT Id,Name FROM UserRole where id =: Userinfo.getUserRoleId() ];
        if(urole!=null && !urole.isEmpty()){
            DTUobj.User_Role__c = urole[0].Name ;
        }
        
        DTUObj.App__c = App;
        DTUobj.Time_Stamp__c = System.now() ;
        system.debug('inside....');
        insert DTUObj; 
        system.debug('DTUObj:::'+DTUObj);
    }
}