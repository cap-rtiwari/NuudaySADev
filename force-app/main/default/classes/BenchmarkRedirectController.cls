/**********************************************************
Author: Accenture and Uday Kumar Karekallu
Date: 03 Oct 2017
Description: This class fetches the variable SelectedBenchmarkRecordID to use as finish url in visualforce page BenchmarkRedirectionPage.
**********************************************************/
public with sharing class BenchmarkRedirectController
/****************************************************
Return: Query
Description: This controller is to prepare the Debug URL, which will pass Conga query information to generate report.
****************************************************/
{
    
    public List<AccountteamMember> Accountteams {get; set;}
    public List<accountTeamWrapper> wrapperteamlist {get; set;}
    public Map<String,Benchmark_Data__c> BenchmarkMap;  
    public Map<String,Contact> ContactMap;    
    public ID AccountID;
    public String DefaultBenchmark{get;set;}
    public String SelectedBenchmark{get;set;}
    public String SelectedContact{get;set;}
    public List<SelectOption> Benchmarkvalues{get;Set;}
    public List<SelectOption> Contactvalues{get;Set;}
    public Boolean IsSelection {get;set;}
    public Boolean IsRecordsAvailable {get;set;}
    public Account acc;
    public String Selectedaccountteam;
    public List <AccountteamMember> selectedMembers {get; Set;}
    
    public BenchmarkRedirectController (ApexPages.StandardController stdController) {
    
    try{
        IsSelection = true;
        
        AccountID = ApexPages.currentPage().getParameters().get('id');
        BenchmarkMap = new MAP<String,Benchmark_Data__c>();
        Benchmarkvalues = new List<SelectOption>();
        Contactvalues = new List<SelectOption>();
        Accountteams =new List<AccountteamMember>();
        wrapperteamlist = new List<accountTeamWrapper>();
        ContactMap = new MAP<String,Contact>();
        
        Contactvalues.add(new SelectOption(' ','-- None --'));
        acc = [Select id, Name from Account where id =: AccountID ];
        Accountteams = [select id,TeamMemberRole, User.Name,Title,User.Email,User.Phone from AccountTeamMember where AccountId =:AccountID order by TeamMemberRole  ];
        
        for(Benchmark_Data__c bm:[Select id,Name,Benchmark__c,Default__c  from Benchmark_Data__c where Parent_Account__c =:AccountID order by Default__c desc ]){
            if(bm.Default__c == true){
                DefaultBenchmark = bm.Benchmark__c;
            }
            BenchmarkMap.put(bm.Benchmark__c,bm);
            Benchmarkvalues.add(new SelectOption(bm.Benchmark__c,bm.Benchmark__c));
        }
        
        
        for(Contact con:[Select id,Name  from Contact where AccountID =:AccountID and Inactive__c = false]){
            Contactvalues.add(new SelectOption(con.Name,con.Name));
            ContactMap.put(Con.Name,Con);
        }
        Integer i = 0;
        for(AccountteamMember atm : Accountteams){
            accountTeamWrapper newwrapper = new accountTeamWrapper();
            newwrapper.Acctmember = atm;
            
            system.debug(Label.Default_member_role );
            system.debug(atm.TeamMemberRole.contains(Label.Default_member_role) );
            
            
            if(atm.TeamMemberRole.contains(Label.Default_member_role) && i <= 2){
                newwrapper.check = true;
                i++;
            }else{
                newwrapper.check = false;
            }
            wrapperteamlist.add(newwrapper);
        }
        
        if(Benchmarkvalues.size()>0){
            IsSelection = true;
        } else 
        {
            IsSelection = false;
            IsRecordsAvailable = true; 
        }
        }catch(exception e)
        {
        IsRecordsAvailable = true;
        IsSelection = false;
                }
    }    
    
    public void selectingTeam(){
    
      Selectedaccountteam = '';
        selectedMembers = new List < AccountteamMember > ();
        
        for (accountTeamWrapper cacc: wrapperteamlist) {
            if (cacc.check == true) {
                selectedMembers.add(cacc.Acctmember);
                Selectedaccountteam =  cacc.Acctmember.id ;
            }
        }
        
        if(selectedMembers.size()==0 || selectedMembers.size()>3){
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.error,System.Label.AccountTeamValidation));
        }else{
            IsSelection = false;
        }
    
    }
    
    
    public void Preview(){
       selectingTeam();
        
    }
    
    public pagereference Report(){
        
        selectingTeam();
        if(IsSelection == true){
        return null;
        }else{
        
        MAP<String,ID> CongaQueryMap = new MAP<String,ID>();
        
        String benchmarkId = ''; 
        PageReference p;
        String contactid = '';
        //getting all the Conga queries which are used in Conga template merge
        
        string queryvalue = '';
        String refString = '';
        String ParentAccountId = '';
        String Accounteamvalues= '';
        Integer atmcount = 2;
        
        if (Benchmarkvalues.size()>0){
            benchmarkId  = BenchmarkMap.get(SelectedBenchmark).Id;
            for(APXTConga4__Conga_Merge_Query__c query : [Select id, Name, APXTConga4__Name__c from APXTConga4__Conga_Merge_Query__c where IsActive__c = true]){
                
                CongaQueryMap.put(query.APXTConga4__Name__c ,query.Id);
                if(query.APXTConga4__Name__c == 'AccountData'){
                    ParentAccountId = query.id;
                }else
                    
                    
                    if( !query.APXTConga4__Name__c.Contains('Atm')){
                        queryvalue =queryvalue + '['+query.APXTConga4__Name__c+']'+query.id+'?pv1='+benchmarkId+',';
                    }
            }
            
            for(integer j = 1; j <= selectedMembers.size();j++){
                string atmcountvalue = 'Atm'+ string.valueOf(j);
                Accounteamvalues = Accounteamvalues + ',[' +atmcountvalue+']'+CongaQueryMap.get(atmcountvalue) +'?pv'+atmcount+'='+selectedMembers[j-1].id;
                atmcount++;
            }
            
            //Creating URL string for Conga template merge fields
            refString = '/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_370}&Id='+benchmarkId+'&AttachmentParentId='+AccountID+'&SC0=1&QueryId=[ParentAccount]'+CongaQueryMap.get('AccountData')+'?pv0='+AccountID
                +','+ queryvalue + Accounteamvalues +'&OFN=Benchmark+Report+'+acc.Name+'&TemplateGroup=Benchmark&AC0=1'+'&AC1=Benchmark+Report+Generated+for+'+acc.Name+'&LGParentId='+AccountID+'&DisableRowNums=1&Culture=en-GB';
            
            
            // validating contact is selected in the flow and adding it to URL
            if(ContactMap.get(SelectedContact)!= null) { 
                
                contactid = '&ContactId='+ContactMap.get(SelectedContact).Id + '&EmailToId='+ContactMap.get(SelectedContact).Id+'&EmailRelatedToId='+AccountID;
                P = new  PageReference(refString);
                
                refString = refString + contactid; }else{
                    P = new  PageReference(refString);
                }
            
        }     else{ //Navigating to home page if there are no benchmark records.
            p = new PageReference('/home/home.jsp');
        }
        
        p.setRedirect(true);
        return p;
        }
        
    }
    
    public void EditSelection(){
        IsSelection = true;
    }
    
    public class accountTeamWrapper{
        public AccountteamMember Acctmember {get; set;}
        public Boolean check {get; set;}
        
    }
}