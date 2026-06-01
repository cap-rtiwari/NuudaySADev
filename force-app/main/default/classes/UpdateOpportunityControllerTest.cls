@istest
public class UpdateOpportunityControllerTest{
    /***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 4-Nov-2015
    * @param : 
    * @return :  
    * @description : This is test method written to verify the update opportunity 
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
    public static testmethod void updateOpportunityAndOpenTMTest(){
        Test.startTest();
        //Create Account 
        list<Account> lAccount = TestDataUtil.createNewAccount(1);
        insert lAccount;
        //Create Opportunity
        list<Opportunity> lOpportunity = TestDataUtil.createNewOpportunity(1);
        lOpportunity[0].AccountId = lAccount[0].Id;
        insert lOpportunity[0];
        ApexPages.StandardController stdController = new ApexPages.standardController(lOpportunity[0]);
        UpdateOpportunityController updateOppController = new UpdateOpportunityController(stdController);
        updateOppController.selectedOpportunity = lOpportunity[0];
        PageReference pageRef = updateOppController.updateOpportunityAndOpenTM();
        system.assertEquals(pageRef.getUrl(), System.Label.openTM);
        Test.stopTest();
    }
    public static testmethod void updateOpportunityAndOpenTMNegativeTest(){
        Test.startTest();
        //Create Account 
        list<Account> lAccount = TestDataUtil.createNewAccount(1);
        insert lAccount;
        //Create Opportunity
        list<Opportunity> lOpportunity = TestDataUtil.createNewOpportunity(1);
        lOpportunity[0].AccountId = lAccount[0].Id;
        insert lOpportunity[0];
        ApexPages.StandardController stdController = new ApexPages.standardController(lOpportunity[0]);
        UpdateOpportunityController updateOppController = new UpdateOpportunityController(stdController);
        lOpportunity[0].Name='';
        updateOppController.selectedOpportunity = lOpportunity[0];
        PageReference pageRef = updateOppController.updateOpportunityAndOpenTM();
        system.assertEquals(pageRef, null);
        Test.stopTest();
    }
}