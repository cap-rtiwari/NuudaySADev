/*********************************************************************************************************************
 * Author	:Srinath Vallab
 * Date		:14 August, 2017
 * Purpose	:Apex controller for the lightning component named "Dynamic_DataTable" and it fetches 
 * 			 the list of Open or Closed FASOs based on the parameters
 ********************************************************************************************************************/
public without sharing class FAS_DataTableCtrl{
    public class sObjectWrapper{
        @AuraEnabled
        public List<String> lstFieldApi { get;set; }  
        @AuraEnabled
        public List<String> lstFieldLabel { get;set; }
        @AuraEnabled
        public String redirectURL{get;set;}
        @AuraEnabled
        public list<FAS_TroubleTicketWrapper> ttWrapperList{get;set;}
        @AuraEnabled
        public list<FAS_TroubleTicketWrapper> ttWrapperListWithHierarchy{get;set;}
        @AuraEnabled
        public String ErrorMessage;
        @AuraEnabled
        public String hierarchy;
        @AuraEnabled
        public String kisNumber;
        @AuraEnabled
        public String motherKisNumber;
        
        
        //Wrapper class which holds list of FASO details and error message if any
        //This wrapper is sent to component as return value
        public sObjectWrapper(List<String> lstFieldApi, List<String> lstFieldLabel,List<FAS_TroubleTicketWrapper> ttWrapperList,List<FAS_TroubleTicketWrapper> ttWrapperListWithHierarchy,String redirectURL,String ErrorMessage,String hierarchy,String kisNumber,String motherKisNumber){
            system.debug('hierarchy:::::'+hierarchy);
            this.lstFieldApi = lstFieldApi;
            this.lstFieldLabel = lstFieldLabel;
            this.ttWrapperList=ttWrapperList;
            this.ttWrapperListWithHierarchy = ttWrapperListWithHierarchy;
            this.redirectURL = redirectURL;
            this.ErrorMessage = ErrorMessage;
            this.hierarchy=hierarchy;
            this.kisNumber=kisNumber;
            this.motherKisNumber=motherKisNumber;
        }
    }
    //Method to fetch FASO records by hitting API.
    //Records are fetched based on the parameters like tabtype, hierarchyOption selected, kisnumber and mother kisnumber
    @AuraEnabled
    public static sObjectWrapper fetchRecords(String tabType,String hierarchy,String kisNumber,String motherKisNumber,String recordId){
        List<String> lstFieldAPIs = new List<String>();
        List<String> lstFields = new List<String>();
        system.debug('tabType:::'+tabType);
        system.debug('hierarchy:::'+hierarchy);
        system.debug('kisNumber:::'+kisNumber);
        if(motherKisNumber.equalsIgnoreCase('MotherKisNumberNotAvailable')){
            Account acc = [SELECT Id, TT_Hierarchy__c,UltimateMotherKIS__c,KIS_Number__c
                       FROM Account 
                       WHERE Id =:recordId];
            hierarchy= acc.TT_Hierarchy__c?'true':'false';
            kisNumber = acc.KIS_Number__c;
            motherKisNumber = acc.UltimateMotherKIS__c;
        }
        //To store FASOs of given account
        list<FAS_TroubleTicketWrapper> ttWrapperList;
        
        //To store FASOs of all accounts in the hierarchy
        List<FAS_TroubleTicketWrapper> ttWrapperListWithHierarchy;
        
        //To hold both above lists. This list is used to capture return data of generateTTData method
        list<list<FAS_TroubleTicketWrapper>> ttWrapperLists =new list<list<FAS_TroubleTicketWrapper>>();
        String redirectURL = FAS_Utility.getUserViewRedirectionURL();
        String queryString = '';
        
        //Setting daysback value based on OPEN or CLOSED tab
        String daysback='';
        if(tabType.equalsIgnoreCase('OPEN')){
            daysback = label.FAS_Open_tickets_duration;
        }else{
            daysback = label.FAS_Closed_tickets_duration;
        }
        String endPoint=Label.FAS_Trouble_Tickets_List_API+'?requesttype='+tabType+'&daysback='+daysback+'&queryby=KISID&queryvalue='+motherKisNumber;
        
        String jsonRes =getAPIResponse(endPoint,tabType,motherKisNumber);

        if(jsonRes.containsIgnoreCase(label.FAS_No_FASOs_Response)){
            system.debug('-----empty----');
            ttWrapperLists.add(new list<FAS_TroubleTicketWrapper>());
            ttWrapperLists.add(new list<FAS_TroubleTicketWrapper>());
        }else if(jsonRes.startsWithIgnoreCase(Label.FAS_error_in_Integration)) {
            return new sObjectWrapper(lstFieldAPIs, lstFields,null,null,redirectURL,jsonRes,hierarchy, kisNumber, motherKisNumber);
        }else if(jsonRes.startsWith('Callout exception') || jsonRes.startsWithIgnoreCase('callback({\"error\":')){
			String errorRecordName = FAS_Utility.insertExceptionLog(endpoint,jsonRes);
            jsonRes = Label.FAS_Error_message +errorRecordName;
            return new sObjectWrapper(lstFieldAPIs, lstFields,null,null,redirectURL,jsonRes,hierarchy, kisNumber, motherKisNumber);
        }else{
            ttWrapperLists = processFASOResults(tabType,hierarchy,kisNumber,motherKisNumber,jsonRes);
        } 
        
        if(tabType == 'OPEN'){
            //Preparing api names of the corresponding column in the table of Open tab
            lstFieldAPIs.add('customerName');
            lstFieldAPIs.add('createdDate');
            lstFieldAPIs.add('fasId');
            lstFieldAPIs.add('lId');
            lstFieldAPIs.add('Progress');
            lstFieldAPIs.add('product');
            //lstFieldAPIs.add('reportedBy');
            lstFieldAPIs.add('expectedClosedDate');
            
            //Preparing columns to show in the table of Open tab
            lstFields.add(label.FAS_Customer_name);
            lstFields.add(label.FAS_Created);
            lstFields.add(label.FAS_FASO_Id);
            lstFields.add(label.FAS_Line_ID);
            lstFields.add(label.FAS_Progress);
            lstFields.add(label.FAS_Product);
            //lstFields.add(label.FAS_Reported_by);
            lstFields.add(label.FAS_Expected_Closed_date);
        }else if(tabType == 'CLOSED'){
            //Preparing api names of the corresponding column in the table of Closed tab
            lstFieldAPIs.add('customerName');
            lstFieldAPIs.add('createdDate');
            lstFieldAPIs.add('fasId');
            lstFieldAPIs.add('lId');
            lstFieldAPIs.add('product');
            //lstFieldAPIs.add('reportedBy');
            lstFieldAPIs.add('closedDate');
            
            //Preparing columns to show in the table of Closed tab
            lstFields.add(label.FAS_Customer_name);
            lstFields.add(label.FAS_Created);
            lstFields.add(label.FAS_FASO_Id);
            lstFields.add(label.FAS_Line_ID);
            lstFields.add(label.FAS_Product);
            //lstFields.add(label.FAS_Reported_by);
            lstFields.add(label.FAS_Closed_Date);
        }
        system.debug('lstFieldAPIs:::'+lstFieldAPIs);
        System.debug(LoggingLevel.Info, 'lstFieldAPIs:::'+lstFieldAPIs);
        system.debug('hierarchy:::::'+hierarchy);
        return new sObjectWrapper(lstFieldAPIs, lstFields,ttWrapperLists[0],ttWrapperLists[1],redirectURL,'',hierarchy, kisNumber, motherKisNumber);
    }
    //Method to get the json response by hitting the FAS endpoint with given parameters
    @AuraEnabled
    public static String getAPIResponse(String endPoint,String tabType,String motherKisNumber){
        system.debug('endPoint:::'+endPoint);
        String jsonResponse = FAS_Utility.makeAPICall(endPoint);
        system.debug('jsonResponse:::'+jsonResponse);
        return jsonResponse;
    }
    //Method to process the fetched Json response and create lists of trouble tickets which will be sent to component
    @AuraEnabled
    public static list<list<FAS_TroubleTicketWrapper>> processFASOResults(String tabType,String hierarchy,String kisNumber,String motherKisNumber,String jsonResponse){
        FAS_DetailViewWrapper.FAS_TicketDetail res = FAS_DetailViewWrapper.parse(jsonResponse);
        
        map<String,String> kisVsAccountNameMap = new map<String,String>();
        set<String> kisNumberSet = new set<String>();
        list<FAS_TroubleTicketWrapper> ttWrapperList;
        list<FAS_TroubleTicketWrapper> ttWrapperListWithHierarchy;
        //Verifying if there are 0 records in the response
        if(res.NoOfTT =='0'){
            list<list<FAS_TroubleTicketWrapper>> listofWrapperlist= new list<list<FAS_TroubleTicketWrapper>>();
            listofWrapperlist.add(new list<FAS_TroubleTicketWrapper>());
            listofWrapperlist.add(new list<FAS_TroubleTicketWrapper>());
            //return new list<FAS_TroubleTicketWrapper>();
            return listofWrapperlist;
        }
        system.debug('res.faso::::'+res.faso);
        //Preparing map of KIS number vs Account name
        for(FAS_DetailViewWrapper.FASO f:res.faso){
            system.debug('***'+f.KISID);
            kisNumberSet.add(f.KISID);
            //Formatting dates of the FASOs.
            f.OprettelsesTidpunkt = FAS_Utility.formatDateValue(f.OprettelsesTidpunkt);
            f.X_Work_Complete = FAS_Utility.formatDateValue(f.X_Work_Complete);
            f.FaultCorrectionTime = FAS_Utility.formatDateValue(f.FaultCorrectionTime);
        }
        list<Account> acclist = [select KIS_Number__c, Name 
                                 FROM Account 
                                 WHERE KIS_Number__c IN :kisNumberSet];
        for(Account a:acclist){
            kisVsAccountNameMap.put(a.KIS_Number__c,a.Name);
        }
        
        ttWrapperList = new list<FAS_TroubleTicketWrapper>();
        ttWrapperListWithHierarchy = new list<FAS_TroubleTicketWrapper>();
        //Processing Open and Closed tickets seperately as columns are different in both scenarios
        if(tabType == 'OPEN'){
            for(FAS_DetailViewWrapper.FASO f:res.faso){
                ttWrapperListWithHierarchy.add( new FAS_TroubleTicketWrapper(kisVsAccountNameMap.containsKey(f.KISID)?kisVsAccountNameMap.get(f.KISID):Label.FAS_No_account_match,f.FASOID,f.lid,f.FejlStatus,f.Product,f.RegisteredFor,f.OprettelsesTidpunkt,f.X_Work_Complete,f.KISID));
                if(f.KISID==kisNumber){
                    system.debug('-entered');
                    ttWrapperList.add( new FAS_TroubleTicketWrapper(kisVsAccountNameMap.containsKey(f.KISID)?kisVsAccountNameMap.get(f.KISID):Label.FAS_No_account_match,f.FASOID,f.lid,f.FejlStatus,f.Product,f.RegisteredFor,f.OprettelsesTidpunkt,f.X_Work_Complete,f.KISID));
                }
            }
        }else if(tabType == 'CLOSED'){
            for(FAS_DetailViewWrapper.FASO f:res.faso){
                ttWrapperListWithHierarchy.add( new FAS_TroubleTicketWrapper(kisVsAccountNameMap.containsKey(f.KISID)?kisVsAccountNameMap.get(f.KISID):Label.FAS_No_account_match,f.FASOID,f.lid,f.Product,f.RegisteredFor,f.OprettelsesTidpunkt,f.FaultCorrectionTime,f.KISID));
                if(f.KISID==kisNumber){
                    ttWrapperList.add( new FAS_TroubleTicketWrapper(kisVsAccountNameMap.containsKey(f.KISID)?kisVsAccountNameMap.get(f.KISID):Label.FAS_No_account_match,f.FASOID,f.lid,f.Product,f.RegisteredFor,f.OprettelsesTidpunkt,f.FaultCorrectionTime,f.KISID));
                }
            }
        }
        
        /*
        //Remove below code-Used for testing functionality in case of server down
        list<FAS_TroubleTicketWrapper> ttWrapperList = new list<FAS_TroubleTicketWrapper>();
        if(tabType == 'OPEN'){
            for(Integer i=900;i>=0;i--){
                //ttWrapperList.add( new FAS_TroubleTicketWrapper('Pepsi ltd','12345-12'+i,'HX12'+i,'Afsluttet'+i,'MPLS','Robin',String.valueOf(System.now().addDays(+i)),String.valueOf(System.now().addDays(i)),'kis'+i));
            }
        }else if(tabType == 'CLOSED'){
            for(Integer i=0;i<201;i++){
                //ttWrapperList.add( new FAS_TroubleTicketWrapper('Pepsi Co','12345-00'+i,'HX66'+i,'MPLSC','Stan',String.valueOf(System.now().addDays(-i)),String.valueOf(System.now().addDays(i)),'kis'+i));
            }
        }
        ttWrapperList.add( new FAS_TroubleTicketWrapper('Pepsi Co','12345-12','HX12','Afsluttet','MPLS','Robin',String.valueOf(System.now().addDays(1)),String.valueOF(System.now()),'2011-03-08-12.06.02.426394'));
        ttWrapperList.add( new FAS_TroubleTicketWrapper('Pepsi Co','12345-12','HX12','Afsluttet','MPLS','Robin',String.valueOf(System.now()),String.valueOF(System.now()),'2011-03-08-12.06.02.426394'));
        ttWrapperList.add( new FAS_TroubleTicketWrapper('Pepsi pvt','12345-12','HX12','Afsluttet','MPLS','Robin',String.valueOf(System.now().addDays(1)),String.valueOf(System.now()),'kisnumber1234'));
        */
        //ttWrapperList.sort();
        //ttWrapperListWithHierarchy.sort();
        list<list<FAS_TroubleTicketWrapper>> listofWrapperlist= new list<list<FAS_TroubleTicketWrapper>>();
        system.debug('ttWrapperList:::'+ttWrapperList);
        system.debug('ttWrapperListWithHierarchy:::'+ttWrapperListWithHierarchy);
        listofWrapperlist.add(ttWrapperList);
        listofWrapperlist.add(ttWrapperListWithHierarchy);
        //system.debug('listofWrapperlist::::'+listofWrapperlist);
        return listofWrapperlist;
    }
    
    //Method to update the account on toggling the checkbox
    @AuraEnabled
    public static String updateAccount(Id accountId,String newHierarchy){
        Account account = [SELECT Id, TT_Hierarchy__c 
                           FROM Account 
                           WHERE Id = :accountId];
        if(newHierarchy.equalsIgnoreCase('true')){
            account.TT_Hierarchy__c = true;
        }else{
            account.TT_Hierarchy__c = false;
        }
        Database.SaveResult sr= Database.update(account, false);
        //Sending error message in case of any error occurance
        if (!sr.isSuccess()) {
            // Operation failed, so get all errors                
            for(Database.Error err : sr.getErrors()) {
                System.debug('The following error has occurred.');                    
                System.debug(err.getStatusCode() + ': ' + err.getMessage());
                System.debug('Account fields that affected this error: ' + err.getFields());
                return err.getMessage();
            }
        }
        //Sending success message
        return label.FAS_Account_update_success;
    }
}