/*********************************************************************************************************************
 * Author	:Srinath Vallab
 * Date		:28 August, 2019
 * Purpose	:Controller for Full_ProductOverviewMainCmp lightning component which shows product overview based on the record type of the ABSPlan product.
 ********************************************************************************************************************/
public with sharing class Full_ProductOverviewMainCmpCtrl {
    
    //Method to get list of sections to show on the main component.
    @AuraEnabled
    public static list<Full_ProductOverviewSectionWrapper> getSectionData(String absPlanId){
        system.debug('in Full_ProductOverviewSectionWrapper....'+absPlanId);
        list<ABSplan_Product__c>  currentABSPlan = [SELECT Id,RecordType.DeveloperName 
                                                    FROM ABSplan_Product__c 
                                                    WHERE Id =:absPlanId];
        list<Full_ProductOverviewSectionWrapper> productOverviewSections = new list<Full_ProductOverviewSectionWrapper>();
        if(currentABSPlan != null && !currentABSPlan.isEmpty()){
            
            system.debug('currentABSPlan::::'+currentABSPlan);
            list<String> allFieldAPINames= new list<String>();
            list<String> sectionAPIs= new list<String>();
            map<String,String> sectionAPIVsLabel_map= new map<String,String>();

            Map <String, Schema.SObjectField> fieldMap = Schema.getGlobalDescribe().get('ABS_Product_overview__mdt').getDescribe().fields.getMap(); 
            for(Schema.SObjectField sField :fieldMap.values()){ 
                // The getName() method of the FieldDescribeResult class gives you the API name of the field 
                String  fieldAPI = sField.getDescribe().getName();
                if(fieldAPI.endsWithIgnoreCase('__c')){
                    sectionAPIs.add(fieldAPI);
                    sectionAPIVsLabel_map.put(fieldAPI.toLowerCase(),sField.getDescribe().getLabel());
                } 
            }
            system.debug('sectionAPIVsLabel_map::::'+sectionAPIVsLabel_map);
            //sectionAPIs.remove('Sections_Order__c');
            
            system.debug('sectionAPIs>>>>>'+sectionAPIs);
            String qStr = String.join(sectionAPIs,',');
            list<ABS_Product_overview__mdt> productOverviewCM = Database.query('select id,MasterLabel,DeveloperName,'+qStr+' from ABS_Product_overview__mdt where developerName = \''+currentABSPlan[0].RecordType.DeveloperName+'\'');
            system.debug('productOverviewCM:::'+productOverviewCM);
            list<String> sectionOrderList = ((String)(productOverviewCM[0].get('Sections_Order__c'))).split(',');
            
            String sectionLabel;
            for(string sectionAPI : sectionOrderList){
                system.debug('sectionAPI:::'+sectionAPI);
                sectionLabel = sectionAPIVsLabel_map.get(sectionAPI.toLowerCase()); 
                system.debug('sectionLabel:::'+sectionLabel);
                //system.debug('(String)productOverviewCM[0].get(sectionAPI)::::'+(String)productOverviewCM[0].get(sectionAPI));
                if(productOverviewCM[0].get(sectionAPI)!=null){
                    productOverviewSections.add(new Full_ProductOverviewSectionWrapper(sectionLabel,(String)productOverviewCM[0].get(sectionAPI)));
                }
            }
            system.debug('productOverviewSections:::::'+productOverviewSections);
            
        }                                                    
        return productOverviewSections;
    }
}