/*
*  Author  :TDC- Uday Kumar Karekallu
*  Date  :27/Feb/2019
*  Purpose  :Unit testing functinality for CongaContractDocumentsCtrl
*     
* */
@isTest
Private class CongaContractDocumentsCtrlTest{
    
    static testMethod void redirectToCongaTest() {
        
        CongaContractDocumentsCtrl classObj = new CongaContractDocumentsCtrl();
        List<Contract> createContracts = TestDataUtil.createContract(1);
        PageReference pageRef = Page.CongaContractDocuments; //  VF page Name for execution
        
        Insert createContracts; 
        
        pageRef.getParameters().put('id', createContracts[0].id);
        
        List<APXTConga4__Conga_Merge_Query__c >  congaQuery = new List<APXTConga4__Conga_Merge_Query__c >();
        
        APXTConga4__Conga_Merge_Query__c rec = new APXTConga4__Conga_Merge_Query__c();
        rec.APXTConga4__Name__c  = 'TDCErhvervRabataftale';
        rec.APXTConga4__Query__c = 'SELECT BillingCity, BillingPostalCode, BillingStreet, CVR__c, Name FROM Account  WHERE Id= \'{pv0}\'';
        Insert rec;
        
        List<User> users = [SELECT Id FROM User where Profile.Name = 'System Administrator' and IsActive= True Limit 1];
        
        System.runAs(users[0]) {
            Pagereference P =  classObj.redirectToConga();
        }
        
    }
    
    
}