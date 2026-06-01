/**************************************************************
Author: Bhushan Puri
Date: 19 May 2016
Release: Production Hotfix
Description: This class is the Scheduler class of UserUpdateBatch
**************************************************************/
global class ScheduleUserUpdateBatch implements Schedulable
{
	/**************************************************************
	Author: Bhushan Puri
	Date: 19 May 2016
	Release: Production Hotfix
	Param: SchedulableContext
	Return: N/A
	Description: This method updates the executes the Batch: UserUpdateBatch
	**************************************************************/
	global void execute(SchedulableContext SC)
	{
		//Batch: UserUpdateBatch
		UserUpdateBatch batch = new UserUpdateBatch();
		database.executebatch(batch);
	}
}