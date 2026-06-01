/***************************************************************************************************************
* Author    : Marco Parisi
* Date      : 20 Apr, 2026.
* Purpose   : Utils class to enforce recalculation of assignment rules on lead update.
* Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Marco Parisi           20-04-2026          BSA-81: Submit Lead to TDC

**********************************************************************************************************************/

public class AssignmentRulesRecalcUtils {

    @InvocableMethod
    public static void sObjRecalculateAssignmentRules_Invocable(List<Id> recordIds) {
        sObjRecalculateAssignmentRules(recordIds);
    }

    //This method can be extended in case we want to recalculate assignment rules for other objects (Case) in future. 
    //Currently, it is only implemented for Lead object.
    public static void sObjRecalculateAssignmentRules(List<Id> recordIds) {

        if (recordIds == null || recordIds.isEmpty()) { return; }

        Schema.SObjectType sType = recordIds[0].getSObjectType();
        String objectName = sType.getDescribe().getName();
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.assignmentRuleHeader.useDefaultRule= true;   

        if(objectName == 'Lead') {      
            List <Lead> leadsToUpdate = [SELECT Id FROM Lead WHERE Id IN :recordIds]; 
            for(Lead ld : leadsToUpdate)  {
                ld.setOptions(dmo);
            }
            update leadsToUpdate;
        } 
    }
}