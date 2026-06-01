import { LightningElement, api } from 'lwc';
import TokenTitel from '@salesforce/label/c.Order_Entitlement';
import TokenLabel from '@salesforce/label/c.Token';

export default class Full_showTokenOnAccount extends LightningElement {
    @api recordId;
   
    label = {
        TokenTitel,
        TokenLabel
    }
}