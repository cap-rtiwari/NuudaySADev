/*
*	Modified Author	:Accenture-Srinath Vallab
*	Date	:6/June/2019
*	---------------------------------------------------------------------------------------
*	Modified By			Purpose
*	---------------------------------------------------------------------------------------
* 	Srinath Vallab		SFT-1418: Added method named verifyPermissionSetAndFetchRecordTypes
*	---------------------------------------------------------------------------------------
*/
public class ContractCreationfromOpportunityCtrl {
    /*
     * Method to verify if the user has Contract Permission set or not. If user has permission set, then method returns list of record types using LEX base class.
     */
    @AuraEnabled 
    public static Map<Id, String> verifyPermissionSetAndFetchRecordTypes(String objectName,Boolean verifyPermission){     
        system.debug('objectName:::'+objectName);
        List<PermissionSetAssignment> PSAList = [SELECT id,PermissionSet.Name,SystemModstamp, PermissionSet.CreatedDate  FROM PermissionSetAssignment 
                                                 WHERE PermissionSet.Name = 'Contract_Permission_Set' AND AssigneeId =:Userinfo.getUserId() 
                                                 LIMIT 1];      
        if(!verifyPermission || (verifyPermission && PSAList!=null && !PSAList.isEmpty())){
            //Since user has the permission set, fetch the record type ids using the LEXBase class
            Map<Id, String> recordTypeMap = LEXBase.fetchRecordTypeValues(objectName);
            system.debug('recordTypeMap::::'+recordTypeMap);
            return recordTypeMap;
        }else{
            //Returning null to show that user is not having permission set.
            return null;
        }
    }
    
    /*
     * Method name: validateOppDetailsOnContractCreation
     * Purpose: To return a wrapper that has details, if the Opportunity duration has to be added in the opportunity
     *           and if the Oppotunity type is Renegotiation.
     */
    
    @AuraEnabled 
    public static ContractCreationfromOpportunityCtrl.OpportunityDetails validateOppDetailsOnContractCreation(String OppyId){     
        ContractCreationfromOpportunityCtrl.OpportunityDetails oppDetails = new ContractCreationfromOpportunityCtrl.OpportunityDetails();
        Opportunity Opp = [Select Duration__c,Is_Not_Closed_opportunity__c,Type,TCV__c
                           from Opportunity where Id  =: OppyId LIMIT 1];
        
        if(Opp.Duration__c== NULL || Opp.Duration__c == 0){
            oppDetails.durationRequired = false;
        }else{
            oppDetails.durationRequired = true;
        }
        if((Opp.TCV__c == null || Opp.TCV__c == 0) && !Opp.Is_Not_Closed_opportunity__c){
            oppDetails.TCVRequired = true;
        }else{
            oppDetails.TCVRequired = false;
        }
        if(Opp.Type == 'Renegotiation'){
            oppDetails.isRenegotiation = true;
        }else{
            oppDetails.isRenegotiation = false;
        }
        return oppDetails;
    }
    
    public class OpportunityDetails{
        @AuraEnabled
        public Boolean isRenegotiation;
        @AuraEnabled
        public Boolean durationRequired;
        @AuraEnabled
        public Boolean TCVRequired;
    }
}