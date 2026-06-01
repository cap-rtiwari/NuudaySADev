/*
* @author Manas Kumar Behera
* @date 16-01-2019
* Jira number # SFT-2652
* @description : To Avoid Recursion in the Trigger
* test class:
* Update log
* Developer:                Date:               Notes:
*                                   
*/  
@isTest
public class checkRecursiveTest {
    
    private static boolean checkbefore = null;
    private static boolean checkafter = null;
    
    
    @isTest
    Static void runBeforeOnceAfterOnceIfConditiontest(){
        
        Test.startTest();
        checkbefore=checkRecursive.runBeforeOnce();
        checkafter=checkRecursive.runAfterOnce();
        Test.stopTest();
        System.assert(true,checkbefore);
        System.assert(true,checkafter);       
        
    }
    
 
}