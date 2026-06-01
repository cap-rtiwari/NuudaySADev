/****************************************************************************************************************************
*  @description : Wrapper class for GenesysAccountService and GenesysServiceHelper Class
   @author : Chaitali Mistry
*  @date : May 2024
*****************************************************************************************************************************/

public class GenesysWrapper {
    /**
     * @description : Wrapper class
    */
    public class AccountWrapper {
        //Account info Wrapper
        public String accountId;
        public String ownerMid;
        public String segmentLevel;
    }
    
   /**
     * @description :Record info wrapper
    */
    public class RecordInfo {

        public Datetime lastModifiedDate;
        public Id accountId;
        public String ownMid;
        
        /**
        * @description :Record info wrapper for most recently modified
        * @param accountId
        * @param ownMid
        * @param lastModifiedDate
        */
        public RecordInfo(Id accountId, String ownMid,  Datetime lastModifiedDate) {
            this.lastModifiedDate = lastModifiedDate;
            this.accountId = accountId;
            this.ownMid = ownMid;
        }
    }
}