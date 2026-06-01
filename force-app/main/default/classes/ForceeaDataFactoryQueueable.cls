/**
 * Created by pigulaks on 2022-07-27.
 */

public class ForceeaDataFactoryQueueable implements Queueable {
    public Integer NumOfObjectsToProcess;
    public ForceeaDataFactoryQueueable(Integer numOfObjectsToProcess) {
        this.NumOfObjectsToProcess = numOfObjectsToProcess;
    }
    public void execute(QueueableContext context) {
        // Your processing logic here
        ForceeaDataFactory.insertAccountsContactsCasesContractsOpportunityACM();
        NumOfObjectsToProcess--;

        if(NumOfObjectsToProcess > 0) {
            // Chain this job to next job by submitting the next job
            System.enqueueJob(new ForceeaDataFactoryQueueable(NumOfObjectsToProcess));
        }
    }
}