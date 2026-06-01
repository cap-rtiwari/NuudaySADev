/*Accenture 02-06-2017-This is an extension class for NextBestOffers page.
Purpose: To get multiple offers from Jitterbit
Reason for change: As part of change request HPPM# 83245, modified to get multiple offers from Jitterbit*/
 public without sharing class NextBestOffers{
    public id OptyId {get;set;}
    public String OptyName {get;set;}
    public boolean LoadDataFlag {get;set;}
    public boolean rendG {get;set;}
    public boolean rendGB {get;set;}
    public boolean rendY {get;set;}
    public boolean rendYB {get;set;}
    public boolean rendR {get;set;}
    public boolean rendRB {get;set;}
    public boolean check1{get;set;}
    public boolean check2{get;set;}
    public boolean check3{get;set;}
    public String str{get;set;}
    public List<String> lstTypes{get;set;}
    public List<innerWrapperprio1> priority1list {get;set;} 
    public List<offerInnerClass> offerInnerClassList {get;set;}
    public Map<String,List<innerWrapper>> mapTypOffer{get;set;}
    public Account myAccount;
    public User myUser;
    public String SentKisnr{get;set;}
    public String SentBudskab{get;set;}  
    public String SentFortaelkunden{get;set;} 
    public String SentReference{get;set;} 
    public String SentObsinfo{get;set;} 
    public String SentSvar;
    public String SentOfferId{get;set;}
    public string selValue;
    public string rejReason;
    public string selValueprio1{get;set;}
    public string rejReasonprio1{get;set;}
    public Boolean showContent {get;set;}
    String Offertype;
    String username = System.Label.NextBestOfferUsername;
    String password = System.Label.NextBestOfferPassword;
    String endpointURL;
    String feedbackURL;
    String Kisnr;
    String ExistingSvar;
    List<innerWrapper> mapTypeOfferList = new List<innerWrapper>();
    //method for sending response from Salesforce to Jitterbit for Prio1 offers
    public void sendResponseprio1()
    {
        try{
        System.debug('Selectedprio1 Value : ' + selValueprio1);
        System.debug('Rejectionprio1 Reason : ' + rejReasonprio1);
        String jsonstring1 = Json.serialize(selValueprio1);
        String jsonstring2 = Json.serialize(rejReasonprio1);
        System.debug('"rejection-reason":' + jsonstring1);
        System.debug('"rejection-comment": ' + jsonstring2);
        String jsonstring3 = '\n'+'{'+ '\n' +'"rejection-reason":'+jsonstring1+','+'"rejection-comment":'+jsonstring2+ '\n'+'}';
        System.debug('FINAL ' + jsonstring3);
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        String OfferIdFinal = EncodingUtil.urlEncode(SentOfferId,'UTF-8');
        String buskalbevalue = EncodingUtil.urlEncode(SentBudskab,'UTF-8');
        String FortaleKundenValue = EncodingUtil.urlEncode(SentFortaelkunden,'UTF-8');
        String referenceValue = EncodingUtil.urlEncode(SentReference,'UTF-8');
        String obsinfovalue = EncodingUtil.urlEncode(SentObsinfo,'UTF-8');
        myUser = [Select Id, MID__c,Department,Name from User where Id =: UserInfo.getUserId()];
        String SentMID = myUser.MID__c;
        String DepartmentName = myUser.Department;
        String DepartName  = DepartmentName.replaceAll('[^\\w\\s]','');
        String userDepName = DepartName.deleteWhitespace();
        String userFullName = myUser.Name;
        String userSysName = userFullName.replace(' ','+'); 
        feedbackURL = System.Label.NextBestOfferJitterBitEndPointPUT+SentKisnr+'&offerId='+OfferIdFinal+'&usermid='+SentMID+'&svar='+SentSvar+'&budskab='+buskalbevalue+'&fortaelkunden='+FortaleKundenValue+'&reference='+referenceValue+'&obsinfo='+obsinfovalue+'&userDepartment='+userDepName +'&userSysName='+userSysName;
        request.setEndpoint(feedbackURL);
        request.setMethod('PUT');
        request.setBody(jsonstring3);
        System.debug('Testttttttttttttttt ' + jsonstring3);
        request.setTimeout(120000);
        Blob headerValue = Blob.valueOf(username + ':' + password);
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue); 
        request.setHeader('Authorization', authorizationHeader);
        HttpResponse response = http.send(request);
        if (response.getStatusCode() != 200)  {
            System.debug('The status code returned was not expected: ' +
                response.getStatusCode() + ' ' + response.getStatus());
        } 
        else{
            System.debug('&&&&&&&' +response.getBody());
        }
        }
        catch(Exception e)
        {
            System.debug('The following exception has occured.'+e.getStackTraceString());
        }
    }  
    //method for sending response from Salesforce to Jitterbit
    public void sendResponse()
    {
        try
        {
        String jsonstring1 = Json.serialize(selValue);
        String jsonstring2 = Json.serialize(rejReason);
        String jsonstring3 = '\n'+'{'+ '\n' +'"rejection-reason":'+jsonstring1+','+'"rejection-comment":'+jsonstring2+ '\n'+'}';
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        String OfferIdFinal = EncodingUtil.urlEncode(SentOfferId,'UTF-8');
        String buskalbevalue = EncodingUtil.urlEncode(SentBudskab,'UTF-8');
        String FortaleKundenValue = EncodingUtil.urlEncode(SentFortaelkunden,'UTF-8');
        String referenceValue = EncodingUtil.urlEncode(SentReference,'UTF-8');
        String obsinfovalue = EncodingUtil.urlEncode(SentObsinfo,'UTF-8');
        myUser = [Select Id, MID__c,Department,Name from User where Id =: UserInfo.getUserId()];
        String SentMID = myUser.MID__c;
        String DepartmentName = myUser.Department;
        String DepartName  = DepartmentName.replaceAll('[^\\w\\s]','');
        String userDepName = DepartName.deleteWhitespace();
        String userFullName = myUser.Name;
        String userSysName = userFullName.replace(' ','+'); 
        feedbackURL = System.Label.NextBestOfferJitterBitEndPointPUT+SentKisnr+'&offerId='+OfferIdFinal+'&usermid='+SentMID+'&svar='+SentSvar+'&budskab='+buskalbevalue+'&fortaelkunden='+FortaleKundenValue+'&reference='+referenceValue+'&obsinfo='+obsinfovalue+'&userDepartment='+userDepName +'&userSysName='+userSysName;
        request.setEndpoint(feedbackURL);
        request.setMethod('PUT');
        request.setBody(jsonstring3);
        System.debug('FINALlllllllllllllll ' + jsonstring3);
        request.setTimeout(120000);
        Blob headerValue = Blob.valueOf(username + ':' + password);
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue); 
        request.setHeader('Authorization', authorizationHeader);
        HttpResponse response = http.send(request);
        if (response.getStatusCode() != 200)  {
            System.debug('The status code returned was not expected: ' +
                response.getStatusCode() + ' ' + response.getStatus());
        } else {
            System.debug('%%%%%%%' +response.getBody());
        }
        }
        Catch(Exception e)
        {
            System.debug('The following exception has occured.'+e.getStackTraceString());
        }
    }
    //method for getting response from Jitterbit to Salesforce
    public void getResponse()
    {
        HTTP httpCallout = new HTTP();
        HTTPRequest requestCallout = new HTTPRequest();
        endPointURL = System.Label.NextBestOfferJitterBitEndPointGET+Kisnr;
        requestCallout.setEndpoint(endpointURL);
        requestCallout.setMethod('GET');
        requestCallout.setTimeout(120000);
        Blob headerValue = Blob.valueOf(username + ':' + password);
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue); 
        requestCallout.setHeader('Authorization', authorizationHeader);
        HTTPResponse responseCallout =  new HTTPResponse();
        responseCallout = httpCallout.send(requestCallout);
        System.debug('####responseCallout.getBody()='+responseCallout.getBody());
        if(responseCallout != null){
            offerInnerClassList = new List<offerInnerClass>();
            offerInnerClassList=(List<offerInnerClass>) System.JSON.deserialize(responseCallout.getBody(), List<offerInnerClass>.class);
            mapTypOffer =new Map<String,List<innerWrapper>>();
            priority1list = new List<innerWrapperprio1>();
            for(offerInnerClass offer: offerInnerClassList){ 
                   if(offer.category!=null)
                         { 
                if( offer.category.contains('1 prio offer') ){
                   
                    priority1list.add(new innerWrapperprio1(offer));
                }
                         }
                if(String.isBlank(String.valueOf(offer.category)) && offer.category==null)
                     {
                         if(String.isNotBlank(offer.offertype)){   
                     if(!mapTypOffer.containsKey(offer.offertype)){
                        mapTypOffer.put(offer.offertype,new List<innerWrapper>());
                      }
                      mapTypOffer.get(offer.offertype).add(new innerWrapper(offer));
                      mapTypeOfferList.add(new innerWrapper(offer));
                      }                     
                     }           
            }
            if(priority1list.size()>0 && !priority1list.isEmpty()){
                LoadDataFlag = TRUE;           
            } 
                       
            if(mapTypOffer.size()>0){
                LoadDataFlag = TRUE;           
            }   
    }      
}
    //wrapper class for the JSON response columns
    public class offerInnerClass {
        public String Kisnr{get;set;}
        public String Budskab{get;set;}
        public String Fortaelkunden{get;set;}
        public String Reference{get;set;}
        public String Obsinfo{get;set;}
        public String offerId{get;set;}
        public String offertype{get;set;}
        public String typeprio{get;set;}
        public String category{get;set;}
        public String Last_Presented{get;set;}
        public String offerStatus{get;set;}
    }
    //wrapper class for rendering elements
    public class innerWrapper {
        public String selValue {get; set;}
        public String rejReason {get; set;}
        public Boolean showSection {get; set;}
        public offerInnerClass offerInnerClassObj {get; set;}
        
        public innerWrapper(offerInnerClass offerInnerClassObj, String selValue, String rejReason, Boolean showSection) {
            this.offerInnerClassObj = offerInnerClassObj;
            this.selValue = selValue;
            this.rejReason = rejReason;
            this.showSection = showSection;
        }
        
        public innerWrapper(offerInnerClass offerInnerClassObj) {
            this.offerInnerClassObj = offerInnerClassObj;
        }
    }
    //wrapper class for rendering elements for priority1 offers list
     public class innerWrapperprio1 {
        public String selValueprio1 {get; set;}
        
        public String rejReasonprio1 {get; set;}
        public Boolean showSectionprio1 {get; set;}
        public offerInnerClass offerInnerClassObjprio1 {get; set;}
        
        public innerWrapperprio1(offerInnerClass offerInnerClassObjprio1, String selValueprio1, String rejReasonprio1, Boolean showSectionprio1) {
            this.offerInnerClassObjprio1 = offerInnerClassObjprio1;
            this.selValueprio1 = selValueprio1;
            this.rejReasonprio1 = rejReasonprio1;
            this.showSectionprio1 = showSectionprio1;
        }
        
        public innerWrapperprio1(offerInnerClass offerInnerClassObjprio1) {
            this.offerInnerClassObjprio1 = offerInnerClassObjprio1;
        }
    }
    public NextBestOffers()
    {
        
    }
    //Standard Controller
    public NextBestOffers(ApexPages.StandardController controller) {
      rendGB = True;
      rendYB = True;
      rendRB = True;
      str = '';
      offerInnerClass offerInnerClassInstance ;
      lstTypes =new List<String>{};
          
      myAccount = [SELECT Id, Rejection_Reason__c,Svar__c,KIS_Number__c,Backup_Field__c FROM Account
                            WHERE Id = :ApexPages.currentPage().getParameters().get('id')];
      KisNr = myAccount.KIS_Number__c;
      ExistingSvar = myAccount.Svar__c;
     
      getResponse();
      for(innerWrapperprio1 offer: priority1list){
           offer.offerInnerClassObjprio1.offerStatus = getOrUpdateLineItemBackupFieldUtil(myAccount,offer.offerInnerClassObjprio1.offerId);  
      }
      for(innerWrapper offer: mapTypeOfferList){
           offer.offerInnerClassObj.offerStatus = getOrUpdateLineItemBackupFieldUtil(myAccount,offer.offerInnerClassObj.offerId);
      }
     
      if(ExistingSvar == 'Accepteret')  
      {
          rendG = TRUE;
          rendGB = FALSE;
      }
      if(ExistingSvar == 'Afslået')  
      {
          rendR = TRUE;
          rendRB = FALSE;
      }           
      if(ExistingSvar == 'Overvejer')  
      {
          rendY = TRUE;
          rendYB = FALSE;
      } 
        check1=false;
        check2=false;
        check3= false; 
        showContent = true;
        
    }
    //Method for retrieving the Rejection Reasons picklist values from Account
    public List<SelectOption> getItems()
    {
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Account.Rejection_Reason__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry f : ple)
        {
            options.add(new SelectOption(f.getLabel(), f.getValue()));
        }       
       return options;
    }
    //Method for creating a new opportunity
    public void createnewOpportunity(){
        Opportunity opp = new Opportunity();
        opp.Name = 'NBO:' + SentBudskab;
        opp.StageName = 'Qualification';
        opp.Description = 'Fortaelkunden:' +SentFortaelkunden +'\n'+ 'Reference:' +SentReference +'\n'+ 'Obsinfo:' +SentObsinfo+'\n';
        opp.CloseDate = System.TODAY() + 21;
        opp.AccountId = myaccount.Id;
        opp.NextBestOfferId__c= SentOfferId;
        insert opp;
        OptyId = opp.Id;
        OptyName = opp.Name;
        update myaccount;
    }  
    //Method for sending the Accepted offer response back to Jitterbit for prio1offers
    public void Acceptedprio1(){
        getOrUpdateLineItemBackupFieldUtil(myAccount,SentOfferId+'='+'Accepteret');
        rendG = TRUE;
        rendGB = FALSE;
        SentSvar = getOrUpdateLineItemBackupFieldUtil(myAccount,SentOfferId);
        sendResponseprio1();
        createnewOpportunity();
    } 
    //Method for sending the Accepted offer response back to Jitterbit 
    public void Accepted(){
        getOrUpdateLineItemBackupFieldUtil(myAccount,SentOfferId+'='+'Accepteret');
        rendG = TRUE;
        rendGB = FALSE;
        SentSvar = getOrUpdateLineItemBackupFieldUtil(myAccount,SentOfferId);
        sendResponse();
        createnewOpportunity();
    } 
    //Method for sending the Overvejer offer response back to Jitterbit for prio1offers
    public void Overvejerprio1(){
        getOrUpdateLineItemBackupFieldUtil(myAccount,SentOfferId+'='+'Overvejer');
        rendY = TRUE;
        rendYB = FALSE;
        SentSvar = getOrUpdateLineItemBackupFieldUtil(myAccount,SentOfferId);
        sendResponseprio1();
        update myAccount;
    }
    //Method for sending the Overvejer offer response back to Jitterbit 
    public void Overvejer(){
        getOrUpdateLineItemBackupFieldUtil(myAccount,SentOfferId+'='+'Overvejer');
        rendY = TRUE;
        rendYB = FALSE;
        SentSvar = getOrUpdateLineItemBackupFieldUtil(myAccount,SentOfferId);
        sendResponse();
        update myAccount;
    }  
    //Method for sending the Afslaet offer response back to Jitterbit for priority1 offers
    public void Afslaetprio1(){
        getOrUpdateLineItemBackupFieldUtil(myAccount,SentOfferId+'='+'Afslået');
        rendR = TRUE;
        rendRB = FALSE;
        SentSvar = getOrUpdateLineItemBackupFieldUtil(myAccount,SentOfferId);
        List<innerWrapperprio1> innerWrapperprio1List = new List<innerWrapperprio1>();
        innerWrapperprio1List.addall(priority1list);
        for (innerWrapperprio1 iw : priority1list) {
                if (SentOfferId == iw.offerInnerClassObjprio1.offerId) {
                    iw.showSectionprio1 = true;
                    iw.rejReasonprio1 = null;
                    iw.offerInnerClassObjprio1.offerStatus=SentSvar;
                }
            }
        update myAccount;
    }
    //Method for sending the Afslaet offer response back to Jitterbit for non priority offers
    public void Afslaet(){
        getOrUpdateLineItemBackupFieldUtil(myAccount,SentOfferId+'='+'Afslået');
        rendR = TRUE;
        rendRB = FALSE;
        SentSvar = getOrUpdateLineItemBackupFieldUtil(myAccount,SentOfferId);
        for (List<innerWrapper> innerWrapperList : mapTypOffer.values()) {
            for (innerWrapper iw : innerWrapperList) {
                if (SentOfferId == iw.offerInnerClassObj.offerId) {
                    iw.showSection = true;
                    iw.rejReason = null;
                    iw.offerInnerClassObj.offerStatus=SentSvar;
                }
            }
        }
        update myAccount;
    }  
   //Method for saving the reject response for priority1 list
   public void saveActionprio1() {
       List<innerWrapperprio1> innerWrapperprio1List = new List<innerWrapperprio1>();
       innerWrapperprio1List.addall(priority1list);
       for (innerWrapperprio1 iw1 : priority1list) {
           if (SentOfferId == iw1.offerInnerClassObjprio1.offerId) {
               selValueprio1 = iw1.selValueprio1;
               rejReasonprio1 = iw1.rejReasonprio1;
               iw1.showSectionprio1 = false;
           }        
        }   
        sendResponseprio1();
        selValueprio1 = null;
        rejReasonprio1 = null;
    } 
     //Method for saving the reject response for prio1offers
    public void saveAction() {
        for (List<innerWrapper> innerWrapperList : mapTypOffer.values()) {
            for (innerWrapper iw : innerWrapperList) {
                if (SentOfferId == iw.offerInnerClassObj.offerId) {
                    selValue = iw.selValue;
                    rejReason = iw.rejReason;
                    iw.showSection = false;
                }
            }
        }
        sendResponse();
        selValue = null;
        rejReason = null;
    }  
    //Method for fetching the BackupField data 
public static Map<String, String> fetchLineItemBackupData(String backupString){
        Map<String,String> fieldBackMap=new MAP<String,String>();
        if(backupString!=null && backupString!=''){
            for(String eachFieldName: backupString.split(';')){               
                 List<String> StringList = eachFieldName.split('=');                
                 fieldBackMap.put(StringList[0],StringList[1]);             
            }
        } 
        return fieldBackMap;
    }
    //Method for updating the BackupField data 
public static String getOrUpdateLineItemBackupFieldUtil (Account lineitemRec, String updateString){       
        List<String> StringListTwo=new List<String>();
        String returnStr;
        Map<String,String> fieldBackMap = fetchLineItemBackupData(lineitemRec.Backup_Field__c);
        if(updateString!=null && updateString.contains('=')){
            StringListTwo=updateString.split('=');
            String existingStringVal,lineItemBackupFldStr;
            lineItemBackupFldStr=lineitemRec.Backup_Field__c;
            if(fieldBackMap.containsKey(StringListTwo[0]) == true) {
                existingStringVal=StringListTwo[0]+'='+fieldBackMap.get(StringListTwo[0])+';';
                lineItemBackupFldStr = lineItemBackupFldStr.replace(existingStringVal,updateString+';');
            } else if(lineItemBackupFldStr != null){
                lineItemBackupFldStr=lineItemBackupFldStr+updateString+';';
            } else {
                lineItemBackupFldStr = updateString+';';
            }               
            lineitemRec.Backup_Field__c=lineItemBackupFldStr;
        }
        //returning backup field if update string is not null and doesnt contains =
        if(updateString!=null && !updateString.contains('=') && fieldBackMap.containsKey(updateString) == true){
            returnStr=fieldBackMap.get(updateString);
        }    
        return returnStr;   
    }         
}