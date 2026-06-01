import { api, LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

export default class RedirectToUrl extends NavigationMixin(LightningElement) {
  @api recordId;

  connectedCallback() {
    this[NavigationMixin.Navigate]({
        type: 'standard__recordRelationshipPage',
        attributes: {
            recordId: this.recordId,
            objectApiName: 'Account',
            relationshipApiName: 'Contracts',
            actionName: 'view'
        },
    });
  }
}