/*********************************************************************************************************************
 * Author	:Srinath Vallab
 * Date		:28 August, 2019
 * Purpose	:Wrapper class to be used in Full_ProductOverviewMainCmp lightning component which shows product overview based on the record type of the ABSPlan product.
 ********************************************************************************************************************/
public with sharing class Full_ProductOverviewSectionWrapper {
    @AuraEnabled
    public String sectionName{get;set;}
    @AuraEnabled
    public String fieldsToDisplay {get;set;}
    
    public Full_ProductOverviewSectionWrapper(String sectionName, String fieldsToDisplay){
        this.sectionName = sectionName;
        this.fieldsToDisplay=fieldsToDisplay;
    }
}