public class FAS_TroubleTicketsContainerCtrl {
    public Account account{get;set;}
	public FAS_TroubleTicketsContainerCtrl(ApexPages.StandardController stdCtrl){
        if(!Test.isRunningTest()){
            stdCtrl.addFields(new String[]{'UltimateMotherKIS__c','TT_Hierarchy__c','KIS_Number__c'});
        }
        account = (Account)stdCtrl.getRecord();
    }
}