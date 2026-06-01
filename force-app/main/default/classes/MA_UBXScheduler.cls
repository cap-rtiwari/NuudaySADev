/**********************************************************************************************************************
* @author Accenture
* @date 31-MAy-2019
* @description - Scheduler class for MA_UBXBatchClass
**********************************************************************************************************************/


public class MA_UBXScheduler implements Schedulable {
    
    public void execute(SchedulableContext sc){
        
        MA_UBXBatchClass a = new MA_UBXBatchClass();
        Id batchJobId = Database.executeBatch(new MA_UBXBatchClass(), 10);

    }
    
    }