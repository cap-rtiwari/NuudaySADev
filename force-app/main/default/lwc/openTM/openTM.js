/**
 * @description       : 
 * @author            : rasmus.josefsen@accenture.com
 * @group             : 
 * @last modified on  : 24-04-2023
 * @last modified by  : rasmus.josefsen@accenture.com
**/
import { LightningElement, api, wire } from 'lwc';
import { getRecord, updateRecord  } from 'lightning/uiRecordApi';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent'; 
import openTmURL from '@salesforce/label/c.openTM';
import customTmWarning from '@salesforce/label/c.Duration_Should_be_filled_before_launching_TM';
import confirmPriceBookChange from 'c/confirmPriceBookChange';

import DURATION from '@salesforce/schema/Opportunity.Duration__c';
import IS_NOT_CLOSED_OPP from '@salesforce/schema/Opportunity.Is_Not_Closed_opportunity__c';
import PRICEBOOK_NAME from "@salesforce/schema/Opportunity.Pricebook_Name__c";
import ID_FIELD from '@salesforce/schema/Opportunity.Id';


export default class OpenTM extends LightningElement {

    @api recordId;
    durationErrMsg;
    opportunity;
    isTMopen = false;

    @wire(getRecord, { recordId: '$recordId', fields: [DURATION, IS_NOT_CLOSED_OPP, PRICEBOOK_NAME]})
    wiredRecord({ error, data }) {
        if (data) {
            this.opportunity = data;
            if (data.fields.Is_Not_Closed_opportunity__c.value && (data.fields.Duration__c.value == null || data.fields.Duration__c.value == 0)) {
                this.durationErrMsg = customTmWarning;
            } else if (!this.isPriceBookValid()) {
                this.openConfirmPriceBookChange('Standard Price Book');
            } else {
                if ( !this.isTMopen ) {
                    this.navigateToTM();
                    this.isTMopen = true;
                }
            }
        } else if (error) {
            const evt = new ShowToastEvent({
                title: 'Fejl',
                message: 'Det var ikke muligt at evaluere salgsmuligheden!',
                variant: 'error',
                mode: 'sticky'
            });
            this.dispatchEvent(evt);
        }
    }

    async openConfirmPriceBookChange(priceBookName) {
        const result = await confirmPriceBookChange.open({
            size: 'small',
            description: 'Approve price book change for opportunity',
            recordId: this.recordId,
            priceBookName: priceBookName,
        });
        if (result == 'success') {
            this.navigateToTM();
            this.isTMopen = true;
            this.cancelAction(); // unload component after successful navigation to TM
        } else if (result == 'error') {
            const evt = new ShowToastEvent({
                title: 'Fejl',
                message: 'Det var ikke muligt at opdatere prisliste!',
                variant: 'error',
                mode: 'sticky'
            });
            this.dispatchEvent(evt);
        } else {
            this.cancelAction(); // Unload component if user cancels price book change
        }
    }

    isPriceBookValid() {
        if(this.opportunity.fields.Pricebook_Name__c.value != 'Standard Price Book' || this.opportunity.fields.Pricebook_Name__c.value === null || this.opportunity.fields.Pricebook_Name__c.value === '') {
            return false;
        } 

        return true;
    }

    cancelAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    handleSubmit() {
        this.template.querySelector('lightning-record-edit-form').submit();
    }

    handleSuccess(event) {
        if(this.isPriceBookValid()) {
            if ( !this.isTMopen ) {
                this.navigateToTM();
                this.isTMopen = true;
            }
        } else {
            this.openConfirmPriceBookChange('Standard Price Book'); 
        }
    }

    navigateToTM() {
        // Update opportunity
        const fields = {};
        fields[ID_FIELD.fieldApiName] = this.recordId;
        const recordInput = { fields };
        updateRecord(recordInput)
            .then(() => {
                window.open(openTmURL, "_blank"); // open TM link
                this.cancelAction(); // Close modal
            })
            .catch(error => {
                const evt = new ShowToastEvent({
                    title: 'Fejl',
                    message: 'Det var ikke muligt at opdatere salgsmuligheden!',
                    variant: 'error',
                    mode: 'sticky'
                });
                this.dispatchEvent(evt);
            });
        
    }

}