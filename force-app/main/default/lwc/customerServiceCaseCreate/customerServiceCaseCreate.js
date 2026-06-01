import { api, LightningElement, wire, track } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi'
import { NavigationMixin } from 'lightning/navigation';
import { encodeDefaultFieldValues } from 'lightning/pageReferenceUtils';
import recordTypeId from '@salesforce/label/c.Customer_Care_Service_Request';
import subjectline from '@salesforce/label/c.Case_Subject_Line';
import ACCOUNT_ID from '@salesforce/schema/Lead.Account_name__c';
import CONTACT_ID from '@salesforce/schema/Lead.Contact__c';
import DESCRIPTION from '@salesforce/schema/Lead.Description';
import LEAD_TYPE from '@salesforce/schema/Lead.Lead_Type__c';
import PRODUCT_OF_INTEREST from '@salesforce/schema/Lead.Product_of_Interest__c';
import NAME from '@salesforce/schema/Lead.Name';
import WEB_MAIL from '@salesforce/schema/Lead.Web_Email__c';
import PHONE from '@salesforce/schema/Lead.Phone';
import LEAD_SOURCE from '@salesforce/schema/Lead.LeadSource';
import COMPANY from '@salesforce/schema/Lead.Company';
import WEB_CVR from '@salesforce/schema/Lead.Web_CVR__c';
import INSTALLATION_ADDR from '@salesforce/schema/Lead.Installation_Address__c';
import SOURCE_LINK from '@salesforce/schema/Lead.Source_URL__c';
import PRODUCT_INFO from '@salesforce/schema/Lead.Product_Information__c';

export default class CustomerServiceCaseCreate extends NavigationMixin(LightningElement) {

    @api recordId;
    data;
    error;
    @track records;

    @wire(getRecord,{recordId: '$recordId', fields: [ACCOUNT_ID,CONTACT_ID,DESCRIPTION,LEAD_TYPE,PRODUCT_OF_INTEREST,NAME,WEB_MAIL,PHONE,LEAD_SOURCE,COMPANY,WEB_CVR,INSTALLATION_ADDR,SOURCE_LINK,PRODUCT_INFO] })
    wiredLead({ error, data }) {
        if (data){
            try{
               this.weburl = this.formURL(data);
               if(this.weburl){
               this.navigateToCaseCreate(this.weburl)
               this.error = undefined;
               }
            }catch(e){
                console.error('*exception occured'+e);
            }           
           } else if (error) {
               this.error = error;
               this.data = undefined;
           }
    }

    
    //form redirect url for customer case service request record type along with pre-defined values
    formURL(data){
        this.records = data;
        const accountId = getFieldValue(this.records, ACCOUNT_ID);
        const contactId = getFieldValue(this.records, CONTACT_ID);
        const leadDescription = getFieldValue(this.records, DESCRIPTION);
        const prodInfo = getFieldValue(this.records,PRODUCT_INFO) !==null ? 'Produkt information: ' + getFieldValue(this.records,PRODUCT_INFO) : '';
        const leadSource = getFieldValue(this.records,LEAD_SOURCE) !==null ? 'Emnekilde: ' + getFieldValue(this.records,LEAD_SOURCE) : '';
        const sourceLink = getFieldValue(this.records,SOURCE_LINK) !==null ? 'Kilde link: ' + getFieldValue(this.records,SOURCE_LINK) : '';
        const description = leadDescription !==null ? encodeURIComponent(leadDescription +'\n\n'+ leadSource + '\n' + sourceLink + '\n' + prodInfo): ''; // encodeURIComponent handles special characters in URL        
        const subject = encodeURIComponent(subjectline + ' - ' +getFieldValue(this.records, LEAD_TYPE) + ' - ' +getFieldValue(this.records, PRODUCT_OF_INTEREST));
        const leadId = this.recordId;
        const suppliedName = getFieldValue(this.records, NAME);
        const suppliedEmail = getFieldValue(this.records,WEB_MAIL);
        const suppliedPhone = getFieldValue(this.records,PHONE);
        const webAccountName = getFieldValue(this.records,COMPANY);
        const webCVR = getFieldValue(this.records,WEB_CVR);
        const installationAddr = getFieldValue(this.records,INSTALLATION_ADDR);

        
        const defaultValues = encodeDefaultFieldValues({
            AccountId: accountId,
            ContactId: contactId,
            Description: description,
            Subject:subject,
            Lead__c: leadId,
            SuppliedName : suppliedName,
            SuppliedEmail : suppliedEmail,
            SuppliedPhone : suppliedPhone,
            Web_Account_Name__c : webAccountName,
            CVR_number__c : webCVR,
            Installation_Address__c : installationAddr
        });
          console.log('**defaultValues'+defaultValues);
          this.url = '/lightning/o/case/new?&nooverride=1&recordTypeId='+recordTypeId+'&defaultFieldValues='+defaultValues+'&navigationLocation=LOOKUP';
          return this.url;
    }
   
    // navigate to case creation page using passed url and web page navigation
    navigateToCaseCreate(createURL){
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: createURL
            }
          });
    
    }
}