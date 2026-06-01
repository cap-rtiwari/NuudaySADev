/**
 *  Schedule Apex for MA_DeleteLeadValidations 
 */
/**********************************************************************************************************************
 * @author Accenture
 * @date 04-Dec-2017
 * @description - Schedule Class for MA_DeleteLeadValidations
 **********************************************************************************************************************/

global class MA_DeleteLeadValidationsSchedule implements Schedulable {
    global void execute(SchedulableContext sc) {
        Integer scopeSize = 5000;
        Database.executeBatch(new MA_DeleteLeadValidations(), scopeSize);  
    } 
}