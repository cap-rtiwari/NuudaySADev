public virtual class CalloutFailuresQueueableMock extends CalloutFailuresQueueable {
    private Logger log = new Logger(CalloutFailuresQueueableMock.class.getName());
    private final Boolean succeeds;
    private final String jobName;
    private final CalloutFailuresQueueable.Status resultStatus;

    static Integer jobCount = 0;

    public static CalloutFailuresQueueableMock newInstance(Boolean succeeds) {
        jobCount++;
        return new CalloutFailuresQueueableMock(succeeds, 'Job ' + jobCount);
    }

    public static CalloutFailuresQueueableMock newInstance(CalloutFailuresQueueable.Status expectedStatus) {
        jobCount++;
        return new CalloutFailuresQueueableMock(expectedStatus, 'Job ' + jobCount);
    }

    protected CalloutFailuresQueueableMock(CalloutFailuresQueueable.Status status, String jobName) {
        this.jobName = jobName;
        this.resultStatus = status;
        firstExecution = Datetime.newInstance(2019, 1, 1, 8, 0, 0);
        retryScheduleInMinutes = new List<Integer>{5,10,30};
    }

    protected CalloutFailuresQueueableMock(Boolean succeeds, String jobName) {
        this.succeeds = succeeds;
        this.jobName = jobName;
        firstExecution = Datetime.newInstance(2019, 1, 1, 8, 0, 0);
        retryScheduleInMinutes = new List<Integer>{5,10,30};
    }

    protected virtual override JobResult startJob() {
        log.d(jobName + ' STARTED!');
        if (resultStatus != null){
            return new JobResult(resultStatus, 'Mock result');
        }
        return succeeds
                ? JobResult.success('Mock Job Success', null)
                : JobResult.retry('Mock Job Failed',null);
    }
}