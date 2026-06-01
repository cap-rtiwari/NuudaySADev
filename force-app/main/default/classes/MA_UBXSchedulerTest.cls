/**
* Test class for MA_UBXScheduler
**/
/**********************************************************************************************************************
* @author Accenture
* @date 04-Dec-2017
* @description - This test class is written for MA_UBXScheduler
**********************************************************************************************************************/

@isTest 
public class MA_UBXSchedulerTest {
   
    //string CRON_EXP = '0 00 05 ? * 2';
   public static testMethod void testScheduledJob() {
        DateTime currTime = DateTime.now();
        Integer min = currTime.minute();
        Integer hour = currTime.hour();
        String sch;
        
        if(min <= 58)
            sch = '0 '+ (min + 1) + ' ' + hour + ' * * ?';
        else          
            sch = '0 0 '+ (hour + 1) + ' * * ?';
        MA_UBXScheduler masc = new MA_UBXScheduler();
       system.schedule('Test scheduler', sch, masc);       

     }

}