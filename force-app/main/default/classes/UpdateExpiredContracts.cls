/*****************************************************************
*   Author  :Accenture-Robbert Dekker
*   Date    :22/Feb/2019
*   Purpose :Schedule to call the batch class for updating active contracts to expired when the end date 
*	is less than today and to set the expiry notice 180 days before. 
*	The schedule can be mutted through the custom setting GlobalConfig.
******************************************************************/
global class UpdateExpiredContracts implements Schedulable {
    global void execute(SchedulableContext sc){      
    	//Find custom setting.
        GlobalConfig__c mhc = GlobalConfig__c.getInstance();
		Boolean muted = mhc.Mute_Contracts_Batch__c;
        
        //Execute Contracts batch if the the custom setting has not been muted.
        if(!muted)
        {
            database.executeBatch(new ContractsBatch()); //Execute the contracts batch.
        }
        else
        {
            System.debug('The batch has been muted in the custom setting GlobalConfig.'); //Log debug that batch has been muted
        }
        
    }
}