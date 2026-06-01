/*
 * @auther: Carsten Stage
 * @purpose: SFT-4210 CRON to delete ATMs not created by Jitterbit
 * @usage:This scheduler initiates the Account Team Member cleanup class which is requested to run once every quarter.
 * @schedule:
 * System.schedule('AccountTeamMemberCleanup March', '0 0 3 1 3 ?', new ScheduleAccountTeamMemberCleanup()); //3 AM Day 1 Month 3 Any day of the week
 * System.schedule('AccountTeamMemberCleanup June', '0 0 3 1 6 ?', new ScheduleAccountTeamMemberCleanup()); //3 AM Day 1 Month 6 Any day of the week
 * System.schedule('AccountTeamMemberCleanup September', '0 0 3 1 9 ?', new ScheduleAccountTeamMemberCleanup()); //3 AM Day 1 Month 9 Any day of the week
 * System.schedule('AccountTeamMemberCleanup December', '0 0 3 1 12 ?', new ScheduleAccountTeamMemberCleanup()); //3 AM Day 1 Month 12 Any day of the week
 * 
 */

global class ScheduleAccountTeamMemberCleanup implements Schedulable {
 	global void execute(SchedulableContext SC)	{
		new AccountTeamMemberCleanup().cleanup();
 	}
}