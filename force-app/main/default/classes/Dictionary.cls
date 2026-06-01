/***************************************************************************************************************
* Author    : Nicky Torstensson
* Date      : 26-08-2019
* Purpose   : Contains all 'constants' such as record type developer names and picklist api names
                These constants are placed here and referenced in coding and test classes
                such that if a change is made via the UI to one of the values, then only in this class the change has to be made
* Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Lars Østergaard           16-11-2020          SFT-4298: Added variables for Leads
* Lars Østergaard           11-06-2021          SFT-5182: Added USERROLE_DEVELOPERNAME_CC_MANAGER_QUALITY_TEAM

**********************************************************************************************************************/
public class Dictionary {
    public Dictionary() {
        // this constructor is written for code coverage as every variable here are static final        
    }
    // Leads
    public static final String LEAD_STATUS_NEW = 'New';

    public static final String LEAD_SOURCE_WEB = 'Web';
    public static final String LEAD_SOURCE_WEBOPENPAGES = 'Web - Open Pages';
    public static final String LEAD_SOURCE_PARTNER_SUBMITTED = 'Partner Submitted';

    public static final String LEAD_LEADTYPE_IOT = 'IoT';
    public static final String LEAD_LEADTYPE_OTHER = 'Other';
    public static final String LEAD_LEADTYPE_DIGITALDEMANDENGINE = 'Digital Demand Engine';

    public static final String LEAD_RECORDTYPE_DEVNAME_LEAD_RECORD_TYPE = 'Lead_Record_Type';

    // Accounts
    public static final String ACCOUNT_RECORDTYPE_DEVNAME_SMALL = 'Small_Accounts';
    public static final String ACCOUNT_RECORDTYPE_DEVNAME_MEDIUM = 'Medium_Accounts';
    public static final String ACCOUNT_RECORDTYPE_DEVNAME_LARGE = 'Large_Accounts';

    public static final String ACCOUNT_STATUS_STRING_AKTIV = 'AKTIV';

    //public static final String ACCOUNT_HEAD_SEGMENT_SOHO = 'SOHO';
    public static final String ACCOUNT_SEGMENT_LEVEL2_SOHO = 'SEL';

    // Opportunities
    public static final String OPPORTUNITY_STAGENAME_NEW = 'New';
    public static final String OPPORTUNITY_STAGENAME_CREDIT_NOTE = 'Credit note';
    public static final String OPPORTUNITY_STAGENAME_CREDIT_NOTE_APPROVED = 'Credit Note Approved';
    public static final String OPPORTUNITY_STAGENAME_CREDIT_NOTE_NOT_APPROVED = 'Credit Note Approved';
    public static final String OPPORTUNITY_STAGENAME_CREDIT_NOTE_PROCESSED = 'Credit note processed';
    public static final String OPPORTUNITY_STAGENAME_CLOSED_WON = 'Closed Won';

    public static final String OPPORTUNITY_WOW_CATEGORIZATION_NON_STANDARD = 'Non-standard';

    public static final String OPPORTUNITY_REASON_FOR_CREDIT_NOTE_ERROR_BY_CUSTOMER = 'Error by Customer';

    public static final String OPPORTUNITY_RECORDTYPE_DEVNAME_CREDITNOTE = 'Credit_note';
    public static final String OPPORTUNITY_RECORDTYPE_DEVNAME_ACTIMIZER = 'Actimizer_Record_Type';
    public static final String OPPORTUNITY_RECORDTYPE_DEVNAME_PROVISION = 'Provision';
    public static final String OPPORTUNITY_RECORDTYPE_DEVNAME_SALES_OPPTY = 'Default_Record_Type';
    public static final String OPPORTUNITY_RECORDTYPE_DEVNAME_SKYPE_FOR_BUISNESS = 'Skype_for_Business';

    // Profiles
    public static final String PROFILE_NAME_TDC_SALES_USER = 'TDC: Sales User';
   // public static final String PROFILE_NAME_TDC_PARTNER_USER = 'TDC: Partner User';
    public static final String PROFILE_NAME_TDC_STANDARD_USER = 'TDC: Standard User'; // Note this is used for customer center users
    public static final String PROFILE_NAME_SYSTEM_ADMINISTRATOR = 'System Administrator';
    public static final String PROFILE_NAME_MINIMUM_ACCESS = 'Minimum Access - Salesforce';

    // User roles
    public static final String USERROLE_DEVELOPERNAME_BS_SALESREP_ZEALAND = 'BS_Sales_Rep_Zealand';
    public static final String USERROLE_DEVELOPERNAME_BS_HEAD_OF_BUSINESS_SOLUTIONS = 'BS_Head_of_Business_Solutions';
    public static final String USERROLE_DEVELOPERNAME_CC_MANAGER_BILLING = 'CC_Manager_Billing';
    public static final String USERROLE_DEVELOPERNAME_CC_MANAGER_QUALITY_TEAM = 'CC_Manager_Quality_Team';

    // Group Queues
    public static final String GROUP_QUEUE_DEVELOPERNAME_IOTQUEUE = 'IoT_Queue';
    public static final String GROUP_QUEUE_DEVELOPERNAME_CLOUDSOLUTIONQUEUE = 'Cloud_Solution';
    public static final String GROUP_QUEUE_DEVELOPERNAME_SECRETLEADS = 'Secret_Leads';

    // Events
    public static final String EVENT_TYPE_CLIENT_VISITS = 'Client visits';

    // Activities
    public static final String ACTIVITY_STATUS_BOOKED = 'Booked';

    //Subsidy and Subsidy Line Item
    public static final String SUBSIDY_RECORDTYPE_DEVNAME_SMB = 'Subsidy_SMB_Customers';
    public static final String SUBSIDYLINEITEM_RECORDTYPE_DEVNAME_SMB = 'Subsidy_Line_Item_SMB';


    // Account Campaign Members
    public static final String ACM_STATUS_NEW = 'New';
    public static final String ACM_STATUS_PLANNED = 'Planned';
    public static final String ACM_STATUS_RESCHEDULED = 'Rescheduled';
    public static final String ACM_STATUS_INTERESTED = 'Interested';
    public static final String ACM_STATUS_REQUIRED_ASSISTANCE = 'Required Assistance';
    public static final String ACM_STATUS_NOT_INTERESTED = 'Not Interested';

    public static final String ACM_PRIORITY_URGENT = 'Urgent';
    public static final String ACM_PRIORITY_HIGH = 'High';
    public static final String ACM_PRIORITY_MEDIUM = 'Medium';

    public static final String ACM_RECORDTYPE_DEVNAME_TELE_SALES = 'Tele_Sales';

    public static final String ACM_NO_INTEREST_REASON_OTHER = 'Other';

    public static final String ACM_NO_INTEREST_REASON_DETAIL_CANNOT_REACH_CUSTOMER = 'Cannot reach customer';

    public static final String ACM_SUCCESS_REASON_CONTRACT_NEGOTIATED = 'Contract renegotiated';

    //Case
    public static final String CASE_RECORDTYPE_DEVNAME_ORDER_HANDLING = 'Order_Handling';
    public static final String CASE_RECORDTYPE_DEVNAME_ORDER_REQUEST = 'Order_Request';
    public static final String CASE_RECORDTYPE_BCM_IMPLEMENTATION_HANDLING = 'BCM_Implementation_Handling';
    public static final String CASE_RECORDTYPE_BCM_IMPLEMENTATION_REQUEST = 'BCM_Implementation_Request';
    public static final String CASE_RECORDTYPE_BID_INTELLIGENCE_HANDLING = 'Bid_Intelligence_Handling';
    public static final String CASE_RECORDTYPE_ADMINISTRATIVE_TASK_REQUEST = 'Administrative_Task_Request';

    public static final String CASE_STATUS_NEW = 'New';
    public static final String CASE_STATUS_IN_PROGRESS = 'In Progress';
    public static final String CASE_STATUS_CLOSED = 'Closed';

    public static final String CASE_ORDERHANDLING_BCMIMPLEMENT = 'BCM – Implementering';
    public static final String CASE_ORDERHANDLING_BCMOFFBOARDING = 'BCM – Offboarding';
    public static final String CASE_TYPE_COMPLAINT = 'Complaint';

    // Task
    public static final String TASK_CALLTYPE_OUTBOUND = 'Outbound';
    public static final String TASK_CALLTYPE_INBOUND = 'Inbound';

    public static final String TASK_RECORD_TYPE_AVAYA = 'Avaya_tasks';
    public static final String TASK_RECORD_TYPE_AVAYA_CALL = 'Call_Task';

    // Contract
    public static final String CONTRACT_STATUS_DRAFT = 'Draft';
    public static final String CONTRACT_STATUS_ACTIVE = 'Active';
    public static final String CONTRACT_STATUS_EXPIRED = 'Expired';
    public static final String CONTRACT_STATUS_TERMINATED = 'Terminated';

    public static final String CONTRACT_MAIN_CONTRACT_YES = 'Yes';
    public static final String CONTRACT_MAIN_CONTRACT_NO = 'No';

    public static final String CONTRACT_SUBTYPE_STANDARD_PROPOSAL = 'Standard Proposal';

    public static final String CONTRACT_EXTENSION_OPTION_0 = '0';

    public static final String CONTRACT_PRODUCT_GROUPS_MOBILE_TELEPHONY = 'Mobile Telephony';

    // ContentDocumentLink
    public static final String CONTENT_DOCUMENT_LINK_SHARETYPE_VIEW = 'V';
    public static final String CONTENT_DOCUMENT_LINK_SHARETYPE_COLLABORATOR = 'C';
    public static final String CONTENT_DOCUMENT_LINK_SHARETYPE_INFERRED = 'I';

    // ContentVersion
    public static final String CONTENT_VERSION_CONTENTLOCATION_SALESFORCE = 'S';

    // Tick mark(true) icon Name
    public static final String TRUE_VALUE = 'action:approval';

}