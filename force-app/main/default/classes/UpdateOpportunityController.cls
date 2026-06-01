public class UpdateOpportunityController {
    
    public Opportunity selectedOpportunity;
    public UpdateOpportunityController(ApexPages.StandardController stdController){
        this.selectedOpportunity = (Opportunity)stdController.getRecord();
    }
    
    /***********************************************************************************************************************
* @author :  Pradnya Sabnis
* @date 4-Nov-2015
* @param : PageReference => Redirect to launch TM 
* @return :  
* @description : This method update opportunity and open TM in new window
* <B>Sprint:</B>Wave 1</BR>  
* <B>High Level Process:</B>  <BR/>
* <B>Requirement :</B><BR/>
**********************************************************************************************************************/
    public PageReference updateOpportunityAndOpenTM(){
        PageReference openTM = null;
        String errMsg = '';        
        try{
        
           Opportunity Opp = [Select Duration__c,Is_Not_Closed_opportunity__c from Opportunity where id =: selectedOpportunity.Id LIMIT 1];

            if(Opp.Is_Not_Closed_opportunity__c && (Opp.Duration__c== NULL || Opp.Duration__c == 0)){
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Error, System.Label.Duration_Should_be_filled_before_launching_TM));
            }else{
            Database.SaveResult saveUpdateRes = Database.update(selectedOpportunity);
            System.debug('#####saveUpdateRes'+saveUpdateRes);          
            openTM = new PageReference(System.Label.openTM);             
            }
        }
        catch(Exception ex){                
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Error, 'Error while upadating opportunity '));
        }
        return openTM;
    }
    
}