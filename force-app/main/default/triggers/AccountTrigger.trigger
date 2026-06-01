/*
*   Author  :Accenture-Srinath Vallab
*   Date    :15/Mar/2018
*   Purpose :Updates the Deletion Date on given record
*/
trigger AccountTrigger on Account (after undelete) {
    //Handles delete and undelete scenarios for given record
    GDPR_Util.handleGDPRProcessFromTrigger(Trigger.old, Trigger.new,Trigger.isDelete,Trigger.isUnDelete,Trigger.isAfter);
}