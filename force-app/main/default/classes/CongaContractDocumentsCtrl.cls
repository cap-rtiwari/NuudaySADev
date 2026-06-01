/*
*  Author  :TDC- Uday Kumar Karekallu
*  Date  :20/Feb/2019
*  Purpose  :Controller is used to prepare conga URL to generate Contract documents
*      :Gets all required values and redirects after preparing Conga URL to Conga screen.
* */
public class CongaContractDocumentsCtrl {
    
    public CongaContractDocumentsCtrl(){
        // standard constructor
    }
    
    // Method used to build Conga URL
    public pagereference redirectToConga(){
        
        Id ContractId = ApexPages.currentPage().getParameters().get('id');
        Id profileId = Userinfo.getProfileId();
        List<Contract> Acc = [Select id,AccountId from Contract where Id=:ContractId];
        String profileName = '';
        String PermissionforConga = ''; //variable used for giving additional access to administrator to build templates
        
        try{
            //Get Conga query info to add to URL
            List<APXTConga4__Conga_Merge_Query__c> CongaQuery =  [Select Id from APXTConga4__Conga_Merge_Query__c where APXTConga4__Name__c = 'TDCErhvervRabataftale'];
            profileName=[Select Id,Name from Profile where Id=:profileId].Name;
          
            if(profileName == 'System Administrator'){
                PermissionforConga =  '&DS0=0';
            }else{
                PermissionforConga =  '&DS0=1';
            }
            
            String url = '/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_370}&Id='
                +ContractId+'&TemplateGroup=Contractdocs&attachmentparentid='+ContractId+'&lgparentid='+ContractId+'&SC0=1&QueryId='+CongaQuery[0].Id+'?pv0='+Acc[0].AccountId+'&SC1=SalesforceFile&FP0=1' + PermissionforConga;
          
            
            return new PageReference(url);
            
        }catch(Exception e){
            
            PageReference ContractPage = new PageReference('/ContractId ');
            return ContractPage;
            
        }
        
    }
    
}