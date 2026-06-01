public class GDPR_Stamping_Finalizer implements Finalizer {
    private List<Id> sObjIds;

    public GDPR_Stamping_Finalizer(List<Id> sobjIds){
        this.sObjIds = sobjIds;
    }
    
    public void execute(FinalizerContext ctx) {
        String parentJobId = '' + ctx.getAsyncApexJobId();
        System.debug('Begin: executing finalizer attached to queueable job: ' + parentJobId);

        if (ctx.getResult() != ParentJobResult.SUCCESS) {
            System.debug('Parent queueable job [' + parentJobId + '] failed due to unhandled exception: ' + ctx.getException().getMessage());
            ProcessTransaction__c pt = UtilityController.createProcessTransactionRecord('Salesforce GDPR', ctx.getException().getMessage(), null, parentJobId);
            List<ProcessTransaction__c> errorlogsToInsert = new List<ProcessTransaction__c>();
            errorlogsToInsert.add(pt);
            insert errorlogsToInsert;

            if (!GDPR_Util.retryAllRecordsIfPossible(this.sObjIds, ctx.getException().getMessage())) {
                GDPR_Util.updateBufferTableData(this.sObjIds,null,null,true);
            }
        }
        System.debug('Completed: execution of finalizer attached to queueable job: ' + parentJobId);
    }
}