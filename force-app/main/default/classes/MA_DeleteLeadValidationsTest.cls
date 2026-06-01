/**
 * Test class for MA_DeleteLeadValidations 
 */
/**********************************************************************************************************************
 * @author Accenture
 * @date 04-Dec-2017
 * @description - This test class is written for MA_DeleteLeadValidations 
 **********************************************************************************************************************/

@isTest 
public class MA_DeleteLeadValidationsTest 
{
    static testMethod void testMethod1() 
    {
        //Insert the test data
        
        List <Lead_Validation__c  > ldvList = new List<Lead_Validation__c  >();
        
         for(integer i = 0; i<200; i++){
           Lead_Validation__c  LeadVal = new Lead_Validation__c  ( Expiration_Date__c = date.Today() - 130) ;
                ldvList.add(LeadVal );
            }
            insert  ldvList;
        
        Test.startTest();

            MA_DeleteLeadValidations  obj = new MA_DeleteLeadValidations ();
             
             ID batchprocessid = DataBase.executeBatch(obj,200);
                   
             system.assertEquals(database.countquery('SELECT COUNT() FROM Lead_Validation__c '),200);

        Test.stopTest();
        
    }
}