/*************************************************************************************************************
* @author Mads, Applcaiton Manager , TDC
* @ -accommodates fundamental Dealtool functionality and data displayed in DealToolPage.
* @Created Aug-2018
*
* @Modification History Uday Kumar Karekallu 
*
***************************************************************************************************************/

public with sharing class DealToolHierarchyController{
    
    Public String BaseUrl {get; set;}
    Public Integer SizeOfMap { get { return AllchildrenMap.size(); } } 
    public Map<Id,Account> AllchildrenMap { get; set; }
    public MAP<ID,Integer> accountLidsMap { get; set; }
    public AggregateResult[] groupedResults  {get; set;}
    public String redirecttoAccount {get; set;}
    // All children accounts
    public List<Account> Allchildren { get; set; }
    public List<Id> childrenIds = new List<Id>();
    public String Accid = '';
    public String UKisnumber= '';
    public List <AcctsNLidswrapper> AcctsNLidswrapperList{get; set;}
    
    // Get call when visualpage is called
    public void SaveChildren() {
        
        AccountHierarchyValidationController.hasBeenSaved(Accid);
        //return null;
        
    }
    
    //Wrapper class for Associating No of LIDs per account and Account informtion.
    public class AcctsNLidswrapper{
        
        public Account acct{get; set;}
        public Integer LidsCount {get; set;}
        
    }
    
    // This function is used to record the Deal tool User details on Account level as relaed list
    public void UpdateUsagedetails(){
        
        Deal_Tool_Usage__c DTUObj = new Deal_Tool_Usage__c();
        DTUobj.Account__c = Accid ;
        DTUobj.User_Name__c = Userinfo.getName() ;
        
        List<UserRole>  urole = new List<UserRole>();
        
        urole = [SELECT Id,Name FROM UserRole where id =: Userinfo.getUserRoleId() ];
        
        if(urole.size()>0){
            DTUobj.User_Role__c = urole[0].Name ;
        }
   
        DTUobj.Time_Stamp__c = System.now() ;
        
        insert DTUObj; 
        
    }
    
    //Parameterized constructor accommodates the most of the DealToolPage functionality
    
    public DealToolHierarchyController(ApexPages.StandardController controller) {
        
        Accid = ApexPages.currentPage().getParameters().get('Id');
        BaseUrl = URL.getSalesforceBaseUrl().toExternalForm() ;
        redirecttoAccount  = BaseUrl + '/'+ Accid;
        AcctsNLidswrapperList = new List<AcctsNLidswrapper>();
        AllchildrenMap  = new MAP<Id,Account>();
        
        
        Account a = [select KIS_Number__c,UltimateMotherKIS__c from Account where id = : Accid ];
        UKisnumber = a.UltimateMotherKIS__c;
        
        // This condition will check if the KIS and UltimateKIS numbers are same then it will take all the Accounts related to UltimateMotherKIS__c for process if not it will go
        //to the utility function to find the children below this Account.
        if(a.KIS_Number__c == a.UltimateMotherKIS__c){
            
            for(Account acc : [ select id, name, KIS_Number__c, Parent.name from Account Where UltimateMotherKIS__c =: a.KIS_Number__c and Parentid != NULL ])
            {
                Allchildrenmap.put(acc.id,acc);              
                
            }   
        }else{
            AccountHierarchyUtilController ChildrenRequest= new AccountHierarchyUtilController();
            
            for (Account record: ChildrenRequest.IGetAllChildren(Accid,UKisnumber)) {
                
                
                Allchildrenmap.put(record.id,record);
                
                }
            }
            
            
            // Aggregate query used for getting Count of LIDs for specific Accounts
            
            groupedResults  = [SELECT  LID__c,Account__c   from DealToolData__c  where Account__c In: Allchildrenmap.KeySet() and LID__c != '' and Type__c = 'MobileInfo' group by LID__c,Account__c   ];
            
            accountLidsMap = new  MAP<ID,Integer>();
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
                
                AcctsNLidswrapper obj = new AcctsNLidswrapper();
                obj.acct = Allchildrenmap.get(accid);
                obj.LidsCount = accountLidsMap.get(accid);
                AcctsNLidswrapperList.add(obj);
                
            }
            
            
        }
        
        
        
    }