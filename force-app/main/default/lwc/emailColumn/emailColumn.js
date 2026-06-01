import { LightningElement, api, wire } from 'lwc';
import EMAILBOUNCED_FIELD from '@salesforce/schema/Contact.IsEmailBounced';
import EMAILBOUNCED_LABEL from '@salesforce/label/c.Email_bounced'
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
const fields = [EMAILBOUNCED_FIELD];
export default class EmailColumn extends LightningElement {
    @api emailAddress;
    @api contactId;

    label = { emailBounced: EMAILBOUNCED_LABEL }
    @wire(getRecord, { recordId: '$contactId', fields })
    contact;

    get hasEmailBounced() {
        return getFieldValue(this.contact.data, EMAILBOUNCED_FIELD);
    }
}