import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import { getRecord} from 'lightning/uiRecordApi';
import confirmPriceBookChange from 'c/confirmPriceBookChange';
//import myQuote from '@salesforce/schema/SBQQ__Quote__c';
import ACC_ID from "@salesforce/schema/Opportunity.AccountId";
import SUBSCRIPTION_TERM from "@salesforce/schema/Opportunity.Duration__c";
import PRICEBOOK_NAME from "@salesforce/schema/Opportunity.Pricebook_Name__c";
import PRIMARYCONTACT_ID from "@salesforce/schema/Opportunity.Primary_Contact_Id_on_Account__c";

import save from '@salesforce/label/c.Save';
import cancel from '@salesforce/label/c.Cancel';
import newQuote from '@salesforce/label/c.Create_new_quote';
import quoteCreated from '@salesforce/label/c.QuoteCreated';

const fields =[ACC_ID,SUBSCRIPTION_TERM,PRICEBOOK_NAME,PRIMARYCONTACT_ID];

export default class RecordFormExample extends LightningElement {
    // Expose a field to make it available in the template    
    @api recordId;
    @track name;
    @track opportunityId;
    @track accountId;
    @track primary;
    @track duration;
    @track startDate;
    @track primaryContact;
    

    primary = true;

    @api disabled = false;
    @api spinnerSave = false;

    label = {save, cancel,newQuote, quoteCreated};
    
    //Fetching different field values from Opportunity to be copied to the quote
    @wire(getRecord, {
        recordId: "$recordId",
        fields
      })
    getOpportunityData({data,error}) {
        console.log(data);
        if(data){
            if(data.fields.Pricebook_Name__c.value === 'TDC Erhverv  Priser' || data.fields.Pricebook_Name__c.value === null || data.fields.Pricebook_Name__c.value === ''){
            this.setDefaults(data);
            
            } else {
                this.setDefaults(data);
                this.openConfirmPriceBookChange('TDC Erhverv  Priser');
            }
        } else if(error){
            console.log(error);
            const evt = new ShowToastEvent({
                title: 'Fejl',
                message: 'Det var ikke muligt finde data og skabe et tilbud!',
                variant: 'error',
                mode: 'sticky'
            });
            this.dispatchEvent(evt);
        }
    }

    async openConfirmPriceBookChange(priceBookName) {
        // Open LightningModal component to warn user of the effect of changing the price book and require user acceptance. 
        const result = await confirmPriceBookChange.open({
            size: 'small',
            description: 'Approve price book change for opportunity',
            recordId: this.recordId,
            priceBookName: priceBookName,
        });
        if (result == 'success') {
            //this.navigateToNewQuoteWithDefaults();
        } else if (result == 'error') {
            const evt = new ShowToastEvent({
                title: 'Fejl',
                message: 'Det var ikke muligt at opdatere prisliste!',
                variant: 'error',
                mode: 'sticky'
            });
            this.dispatchEvent(evt);
        } else {
            this.cancelAction();
        }
    }

    cancelAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }


    setDefaults(data) {
            var newDate = new Date(); 
            this.accountId = data.fields.AccountId.value;
            this.opportunityId = this.recordId;
            this.duration = data.fields.Duration__c.value;
            this.startDate = newDate.toISOString().slice(0,10);
            this.primaryContact = data.fields.Primary_Contact_Id_on_Account__c.value;
    }

    handleSubmit(){
       this.disabled = true;
       this.spinnerSave = true;

    }

    handleSuccess(event){
        this.spinnerSave = false;
        console.log("Fields: " + JSON.stringify(event.detail.fields));
        console.log("Submit: " + JSON.stringify(event.detail.fields.Name.value));
        const even = new ShowToastEvent({
            message: this.label.quoteCreated + ' ' + event.detail.fields.Name.value,
            variant: 'success'
        });
        this.dispatchEvent(even);
        this.cancelAction();

    }

    handleCancel(){
        console.log("Cancel");
        this.cancelAction();
    }

    handleError(){
        console.log("Error");
        this.disabled = false;
        this.spinnerSave = false;
        
    }

    handleChange(event){
        
        // check report validity
        const allValid = [...this.template.querySelectorAll("lightning-input-field")].reduce((validSoFar, field) => {
            field.reportValidity();
            return validSoFar && field.reportValidity();
            }, true);
        console.log("allValid: " + allValid);

        if (allValid) {
            this.disabled = false;
            this.spinnerSave = false; 
        } else {
            this.disabled = true;
        }
    }
}