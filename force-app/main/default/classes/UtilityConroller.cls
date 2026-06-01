/*********************************************************************************************************************
*   Author  :Uday Kumar Karekallu
   Date     :29/Oct/2019
*   Purpose :Implements the interface utiltiy methods can be used for multiple purposes

**********************************************************************************************************************/

public class UtilityConroller {

    // Method used for getting the session ID of the the user to lauch X-author app as Uesr.getSessionId is not directly supporting while using Aura component
    public static String getSessionIdFromVFPage() {
            String SESSION_ID_START = 'SESSION_ID_START';
            String SESSION_ID_END = 'SESSION_ID_END';
            String pageContent;
            if(!Test.isRunningTest()){
                pageContent = Page.SessionIdPage.getContent().toString();
            }else{
                pageContent = '<html>SESSION_ID_STARTThisIsSampleSessionWhichIsSentInTestClassSESSION_ID_END</html>';
            }
            
            Integer startIndex = pageContent.indexOf(SESSION_ID_START) + SESSION_ID_START.length();
            Integer endIndex = pageContent.indexOf(SESSION_ID_END);
            return pageContent.substring(startIndex, endIndex);
        
    }
}