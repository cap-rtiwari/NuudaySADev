/*********************************************************************************************************************
* Author    : Srinath Vallab - Accenture
* Date      : 1st July 2019
* Purpose   : Controller for the section component for show sections of the ABSplan_Product__c object
*           : 1. The function: getFieldValues will retrieve the fields as provided in the String input parameter for 
*      		: object instance identified by the designated record ID
*           : 
********************************************************************************************************************/

public class ABSProductController {

    @AuraEnabled
    public static List<String> getFieldValues(String fieldNames, String recordId) {
        List<String> lstFieldswithValue = new List<String>();
        try {
            if (fieldNames != null && recordId != null) {
                List<ABSplan_Product__c> absplanrec = Database.query('SELECT ' + fieldNames + ' FROM ABSplan_Product__c WHERE Id = :recordId');
                List<String> lstFieldnames = fieldNames.split(',');
                for (ABSplan_Product__c rec : absplanrec) {
                    for (String fieldName : lstFieldnames) {
                        fieldName = fieldName.trim();
                        Object field = rec.get(fieldName);
                        if (field instanceof Integer && (field != null)) {
                            lstFieldswithValue.add(fieldName);
                        }
                        else if (field instanceof Decimal && (field != null)) {
                            lstFieldswithValue.add(fieldName);
                        }
                        else if (field instanceof Boolean) {
                            if ((Boolean) rec.get(fieldName)) {
                                lstFieldswithValue.add(fieldName);
                            }
                        }
                        else if (!(String.isBlank((String) rec.get(fieldName)))) {
                            lstFieldswithValue.add(fieldName);
                        }
                    }
                }
            }
            return lstFieldswithValue;

        } catch (Exception e) {
            throw new AuraHandledException('ABSProductController.getFieldValues: ' + e.getMessage());

        }
    }
}