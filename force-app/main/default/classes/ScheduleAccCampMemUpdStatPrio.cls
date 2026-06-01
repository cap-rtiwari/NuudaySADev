global class ScheduleAccCampMemUpdStatPrio implements Schedulable {
    global void execute(SchedulableContext sc) {
        AccountCampaignMemberService acmService = new AccountCampaignMemberService();
        acmService.updateAcmsCloseToRescheduledTime();
    }
}