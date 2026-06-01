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
public class checkRecursive {
    private static boolean runbefore = true;
    private static boolean runafter = true;
    
    public static boolean runBeforeOnce(){
        if(runbefore){
            runbefore=false;
            return true; 
        }
        else{
            return runbefore;
            
        }
        
    }
    
    public static boolean runAfterOnce(){
        
        if(runafter){
            runafter=false;
            return true;
        }
        else{
            return runafter;
        }
        
    }
}