/** c/confirmPriceBookChange.js
 * @description       : The component implements a lightning modal that can be called from other components
 *                      to alert the user about the consequences of changing the price book and elicit their acceptance.
 * @author            : rasmus.josefsen@accenture.com
 * @group             : 
 * @last modified on  : 24-04-2023
 * @last modified by  : rasmus.josefsen@accenture.com
**/


import { api } from 'lwc';
import LightningModal from 'lightning/modal';
import updatePriceBook from '@salesforce/apex/ConfirmPriceBookChangeCntrl.updatePriceBook';

export default class ConfirmPriceBookChange extends LightningModal {

    @api recordId;
    @api priceBookName; // Either price book name or Id must be supplied
    @api priceBookId

    approvePricebookChange() {
        updatePriceBook({oppId: this.recordId, priceBookName: this.priceBookName, priceBookId: this.priceBookId}) 
            .then(result => {
                this.close('success');
            })
            .catch(error => {
                this.close('error');
            });
    }

    cancelAction() {
        this.close('cancelled');
    }
}