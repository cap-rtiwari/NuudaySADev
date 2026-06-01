/*****
* Author     : Chaitali Mistry
* Date       : 24 June, 2025
* Purpose    : NPSW-17230 - SFT-8530 Schedule batch job to archive old email messages to Tasks
* Test Class : Test_SchedulerEmailArchive
*****************************************************************************************/

public class Scheduler_BatchEmailArchive implements Schedulable {

    public void execute(SchedulableContext sc) {
        // Instantiate the batch class
        BatchEmailArchiveToTask batch = new BatchEmailArchiveToTask();

        // Execute the batch with a scope size of 200
        Database.executeBatch(batch, 200);
    }
}