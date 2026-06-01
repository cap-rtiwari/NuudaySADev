//Accenture	- Srinath vallab
public class FAS_TroubleTicketWrapper {	//implements Comparable{
    //Fields used in the table to hold tickets' data
    @AuraEnabled
    public String customerName{get;set;}
    @AuraEnabled
    public String fasId{get;set;}
    @AuraEnabled
    public String lId{get;set;}
    @AuraEnabled
    public String product{get;set;}
    //@AuraEnabled
    //public String reportedBy{get;set;}
    @AuraEnabled
    public String createdDate{get;set;}
    @AuraEnabled
    public String expectedClosedDate{get;set;}
    @AuraEnabled
    public String closedDate{get;set;}
    @AuraEnabled
    public String KISID{get;set;}
    @AuraEnabled
    public String Progress{get;set;}
    //For open tickets
    public FAS_TroubleTicketWrapper(String customerName,String fasId,String lId, String Progress, String product, String reportedBy, String createdDate, String expectedClosedDate,String KISID){
        this.customerName = customerName;
        this.fasId=fasId;
        this.lId = lId;
        this.Progress = Progress;
        this.product = product;
        //this.reportedBy = reportedBy;
        this.createdDate = createdDate;
        this.expectedClosedDate = expectedClosedDate;
        this.KISID = KISID;
    }
    //For closed tickets
    public FAS_TroubleTicketWrapper(String customerName,String fasId,String lId, String product, String reportedBy, String createdDate, String closedDate,String KISID){
        this.customerName = customerName;
        this.fasId=fasId;
        this.lId = lId;
        this.product = product; 
        //this.reportedBy = reportedBy;
        this.createdDate = createdDate;
        this.closedDate = closedDate;
        this.KISID = KISID;
    }
    /*Unused method
    public Integer compareTo(Object objToCompare) {
        Integer result = customerName.compareTo(((FAS_TroubleTicketWrapper)objToCompare).customerName);
        if(result == 0){
            return createdDate.compareTo(((FAS_TroubleTicketWrapper)objToCompare).createdDate);
        }
        else{
            return result;
        }
    }*/
}