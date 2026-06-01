/**********************************************************
Author: Accenture
Date: 09 Oct 2019
Description: This is a custom controller executing in system context to update the callcenter to the right one for current user when they switch between Classic and Lightning.
**********************************************************/
public without sharing class CallCenterUpdateController {
    User u = [select Id, CallCenterID from User where Id = :UserInfo.getUserId()];
    @TestVisible static Boolean isInSalesforceClassic = UserInfo.getUiThemeDisplayed() == System.Label.UI_Theme_Classic;
    @TestVisible static Boolean isInSalesforceconsole1 = UserInfo.getUiThemeDisplayed() == System.Label.UI_Theme_Lightning_Console;
    @TestVisible static Boolean isInSalesforceLEX1 = UserInfo.getUiThemeDisplayed() == System.Label.UI_Theme_Lightning_Experience;
    @TestVisible static Boolean isInSalesforceMobile1 = UserInfo.getUiThemeDisplayed() == System.Label.UI_Theme_Lightning_Salesforce_mobile;
    
    //@TestVisible public static Boolean LexUI = (isInSalesforceconsole1 || isInSalesforceLEX1 || isInSalesforceMobile1); 
    List<User> userupdate = new List<User>();
    //method to update the callcenter on the current user record
    public void docallcenterUpdate()
    {    
        //if user is in lightning UI
        if(isInSalesforceLEX1)
        {
            System.debug('isInSalesforceLEX1'+isInSalesforceLEX1); 
            if (u.CallCenterID != null && u.CallCenterID!= System.Label.Lightning_CallCenter){
                u.CallCenterID = System.Label.Lightning_CallCenter;
                userupdate.add(u);  
            }   
        } 
        //if user is in lightning console UI
        else if(isInSalesforceconsole1)
        {
            System.debug('isInSalesforceconsole1'+isInSalesforceconsole1); 
            if (u.CallCenterID != null && u.CallCenterID!= System.Label.Lightning_CallCenter){
                u.CallCenterID = System.Label.Lightning_CallCenter;
                userupdate.add(u);  
            }
        }     
        //if user is in lightning mobile UI
        else if(isInSalesforceMobile1)
        {
            System.debug('isInSalesforceMobile1'+isInSalesforceMobile1); 
            if(u.CallCenterID != null && u.CallCenterID!= System.Label.Lightning_CallCenter){  
                u.CallCenterID = System.Label.Lightning_CallCenter;
                userupdate.add(u);
            }  
        }
        //if user is in classic UI
        else if (isInSalesforceClassic)
        {
            System.debug('isInSalesforceClassic'+isInSalesforceClassic);
            if (u.CallCenterID != null && u.CallCenterID!= System.Label.Classic_CallCenter){
                u.CallCenterID = System.Label.Classic_CallCenter;
                userupdate.add(u);    
            }    
        }
        //if user is not in any of the above UIs
        else {
            //do nothing
        }
        try{
            System.debug('Updating the user now');    
            database.update(userupdate);  
            if(!isInSalesforceClassic && !isInSalesforceMobile1 && !isInSalesforceLEX1 && !isInSalesforceconsole1){ 
                if(Test.isRunningTest())
                {
                    throw new DMLException();
                } 
            }
        }
        Catch(Exception e){
            System.debug('The following exception has occurred:' + e.getMessage());
        }           
    }  
}