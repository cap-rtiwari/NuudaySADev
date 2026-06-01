import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
const FIELDS = ['Account.IsPartner'];
const DISPLAY_MESSAGE = 'This account is a partner';

export default class PartnerAccountBanner extends LightningElement {

    @api recordId;
    display;
    displayMex;
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredAccount({ error, data }) {
        if (data) {
            this.display = data?.fields?.IsPartner.value ? true : null;
            this.displayMex = this.display ? DISPLAY_MESSAGE : null;
        }
    }

}