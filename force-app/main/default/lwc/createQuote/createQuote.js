/**
 * @description       : 
 * @author            : rasmus.josefsen@accenture.com
 * @group             : 
 * @last modified on  : 24-04-2023
 * @last modified by  : rasmus.josefsen@accenture.com
**/
import { LightningElement ,api ,wire} from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { encodeDefaultFieldValues } from 'lightning/pageReferenceUtils';
import { getRecord,getFieldValue} from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import confirmPriceBookChange from 'c/confirmPriceBookChange';

import ACC_ID from "@salesforce/schema/Opportunity.AccountId";
import SUBSCRIPTION_TERM from "@salesforce/schema/Opportunity.Duration__c";
import PRICEBOOK_NAME from "@salesforce/schema/Opportunity.Pricebook_Name__c";

const fields=[ACC_ID,SUBSCRIPTION_TERM,PRICEBOOK_NAME];

 
export default class CreateQuote extends NavigationMixin(LightningElement) {
    
    accId;
    subscriptionTerms;
    primaryQuote;
    currentDate;

    @api recordId;
    //Fetching different field value from Opportunity to be copied to the quote
    @wire(getRecord, {
        recordId: "$recordId",
        fields
      })
    getOpportunityData({data,error}) {
        console.log(data);
        if(data){
            if(data.fields.Pricebook_Name__c.value === 'TDC Erhverv  Priser' || data.fields.Pricebook_Name__c.value === null || data.fields.Pricebook_Name__c.value === ''){
            var newDate = new Date(); 
            this.setDefaults(data);
            this.navigateToNewQuoteWithDefaults();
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
            this.navigateToNewQuoteWithDefaults();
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
        this.accId=getFieldValue(data,ACC_ID);
        this.subscriptionTerms=getFieldValue(data,SUBSCRIPTION_TERM);
        this.currentDate = newDate.toISOString().slice(0,10);
    }

    navigateToNewQuoteWithDefaults() {
        let defaultValues = encodeDefaultFieldValues({
            SBQQ__Opportunity2__c:this.recordId,
            SBQQ__Account__c:this.accId,
            SBQQ__SubscriptionTerm__c:this.subscriptionTerms,
            SBQQ__Primary__c:true,
            SBQQ__StartDate__c:this.currentDate
        });
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'SBQQ__Quote__c',
                actionName: 'new'
            },
            state: {
               defaultFieldValues: defaultValues,
               nooverride: "0"
            }, 
        }, true);
    }
}