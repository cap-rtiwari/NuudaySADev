/**
 * @description       :
 * @author            : Sebastian Pigulak
 * @group             :
 * @last modified by  : Sebastian Pigulak
 * Modifications Log
 * Ver   Date         Author              Modification
 * 1.0   16-02-2022   Sebastian Pigulak   Initial Version
**/

public class CHUBProductWrapper {
    public String Lid;    //EF514531
    public Integer AftaleNr;    //101706740
    @AuraEnabled
    public cls_CustomerServiceProducts[] CustomerServiceProducts;
    @AuraEnabled
    public cls_ReplyInfo ReplyInfo;


    public class cls_CustomerServiceProducts {
        @AuraEnabled
        public String ProductNumber;    //7610000
        @AuraEnabled
        public String ProductName;    //Bredbånd
        public Integer ProductCount;    //1
        public String SalesType;    //ABONNEMENT
        public String AccountNo;    //510852774
        @AuraEnabled
        public String Service;
        @AuraEnabled
        public Boolean isService;
    }

    public class cls_ReplyInfo {
        public String ReplyTimestamp;    //2022-01-12 11:10.32.000190 +0100
        public String ServerId;    //saltholm2.tdk.dk:8760:2021-11-30T14:05:30.336Z[/apps/chub/udv/Tomcat]
        public Integer SeverityLevel;    //1
        @AuraEnabled
        public Integer StatusCode;    //0
        @AuraEnabled
        public String StatusMessage;    //{columbusRead=ORACLE:CHUB_READ@TOSLAMB, columbusUpdate=DB2:SYSTV1@KTASDSN, gdprLogUpdate=ORACLE:NOMAMASTER@POPCHUBDB, kiss=ORACLE:PCRM@TODCTCRM, lambdaRead=ORACLE:CHUB_READ@TOSLAMB, online=http://online.tdk.dk:80, osm=http://osm-wls-pet.tdk.dk:9004/orderManager/OrderManagerService, statistic=ORACLE:NOMAMASTER@POPCHUBDB, terminal=ORACLE:CUSPC@TOCUSPC} zH09PErc19FQcyrv No access token found! GDPR entry point: null did NOT have the required roles. requiredRoles: {CHUB} accessRoles: {}
        public Integer TransactionDuration;    //158
    }
}