/** c/guidedSalesFlow.js
 * @description       :
 * @author            : rasmus.josefsen@accenture.com
 * @group             :
 * @last modified on  : 01-05-2023
 * @last modified by  : rasmus.josefsen@accenture.com
**/
import { LightningElement, api, wire, track } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import OPPORTUNITY_OBJECT from '@salesforce/schema/Opportunity';

import getDefaultPriceBook from '@salesforce/apex/GuidedSalesFlowCntrl.getDefaultPriceBook';
import confirmPriceBookChange from 'c/confirmPriceBookChange';

import DURATION_FIELD from '@salesforce/schema/Opportunity.Duration__c';
import PRICEBOOKID_FIELD from '@salesforce/schema/Opportunity.Pricebook2Id';

// Labels
import Next from '@salesforce/label/c.Next';
import Cancel from '@salesforce/label/c.Cancel';
import Previous from '@salesforce/label/c.Previous';
import Save from '@salesforce/label/c.Save';
import ErrorMsgCannotFindPricebook from '@salesforce/label/c.ErrorMsgCannotFindPricebook';
import ErrorMsgCannotFindEnterprisRecordType from '@salesforce/label/c.ErrorMsgCannotFindEnterprisRecordType';
import ErrorMsgUnableUpdatePricebook from '@salesforce/label/c.ErrorMsgUnableUpdatePricebook';

export default class GuidedSalesFlow extends LightningElement {
    @api recordId;
    @api oppId = null;
    @api name; //used for aura component
    @track priceBookId = null;
    isReady = false;
    opportunityRtId;
    duration;
    isFirstScreen = true; // variables helping to control which screen is visible
    isSecondScreen = false;

    steps = [  //Indicator label
        { label: 'Basis Info', value: 'BaseInfo' },  
        { label: 'Tilføj Produkter', value: 'AddProducts' }
    ];

    // Expose the labels to use in the template.
    label = {
        Next,
        Cancel,
        Previous,
        Save,
        ErrorMsgCannotFindPricebook,
        ErrorMsgCannotFindEnterprisRecordType,
        ErrorMsgUnableUpdatePricebook
    };

    get currentStep(){
        if(this.isFirstScreen){
            return 'BaseInfo';
        }else{
            return 'AddProducts';
        }
    }

    get isAppPage(){
        return !this.recordId
    }

    @wire(getObjectInfo, { objectApiName: OPPORTUNITY_OBJECT })
    wiredOpportunityInfo({ error, data }) {
        if (data) {
            const rtis = data.recordTypeInfos;
            const rtId = Object.keys(rtis).find(rti => rtis[rti].name === 'Enterprise Sales');
            this.opportunityRtId = rtId;
            this.isReady = true;
        } else if (error) {
            const evt = new ShowToastEvent({
                title: 'Fejl',
                message: this.label.ErrorMsgCannotFindEnterprisRecordType,
                variant: 'error',
                mode: 'sticky'
            });
            this.dispatchEvent(evt);
            console.log(error.body.message);
        }
    }

    @wire(getRecord, { recordId: '$recordId', fields: [DURATION_FIELD, PRICEBOOKID_FIELD] })
    targetRecord({ error, data }) {
        if (data && this.recordId.startsWith('006')) { //Id starts with 006 is opportunity
            this.oppId = this.recordId;
            this.priceBookId = data.fields.Pricebook2Id.value;
            this.duration = data.fields.Duration__c.value;
        }
    }

    @wire(getDefaultPriceBook, {defaultPriceBook: 'TDC Product Categories'})
    wiredHistory2({ error, data }) {
        if (data) {
            this.priceBookId = data.Id;
        } else if (error) {
            const evt = new ShowToastEvent({
                title: 'Fejl',
                message: this.label.ErrorMsgCannotFindPricebook,
                variant: 'error',
                mode: 'sticky'
            });
            this.dispatchEvent(evt);
            console.log(error.body.message);
        }
    }

    switchScreen() {
        this.isFirstScreen = !this.isFirstScreen;
        this.isSecondScreen = !this.isSecondScreen;
    }

    cancelAction() {
        if(!this.isAppPage){
            this.dispatchEvent(new CloseActionScreenEvent());
        }
    }

    handleSubmit() {
        const priceBookvalue = this.template.querySelector('lightning-input-field[data-name="Pricebook2Id"]');
        this.duration = this.template.querySelector('lightning-input-field[data-name="duration"]').value;
        let doSubmit = true;

        if (priceBookvalue.value != this.priceBookId && this.oppId != null) {
            doSubmit = false;
            this.openConfirmPriceBookChange(priceBookvalue.value);
        }else if (!this.oppId){ //else if launch from Account page without an oppId
            this.priceBookId = priceBookvalue.value;
        }

        if (doSubmit) {
            this.template.querySelector('lightning-record-edit-form').submit();
        }
    }

    async openConfirmPriceBookChange(priceBookId) {
        // Open lightningModal to warn user of the effect of changing the price book and request them to accept
        const result = await confirmPriceBookChange.open({
            size: 'small',
            description: 'Approve price book change for opportunity',
            recordId: this.oppId,
            priceBookId: priceBookId,
        });


        if (result == 'success') {
            this.priceBookId = priceBookId;
            this.template.querySelector('lightning-record-edit-form').submit(); // After price book is changed, submit form to update other values
        } else if (result == 'error') {
            const evt = new ShowToastEvent({
                title: 'Fejl',
                message: this.label.ErrorMsgUnableUpdatePricebook,
                variant: 'error',
                mode: 'sticky'
            });
            this.dispatchEvent(evt);
        } else {
            this.template.querySelector('lightning-input-field[data-name="Pricebook2Id"]').reset(); // Reset the price book on cancel of price book change
        }
    }

    handleFormSuccess(event) {
        this.oppId = event.detail.id;
        this.switchScreen();
    }

    handleSave() {
        // Call the save function on the child component to save all products as opportunityLineItems and navigate to record.
        const productSelector = this.template.querySelector('c-opportunity-product-selector');
        if (productSelector) {
            productSelector.handleSave();
        }
    }
}