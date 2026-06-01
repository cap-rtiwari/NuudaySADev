/* eslint-disable no-console */
import { LightningElement ,api,wire, track } from 'lwc';

import getAssociatedAccounts from '@salesforce/apex/Full_AssociatedAccountsOnABSCtrl.getAssociatedAccounts';

import Accounts_Association from '@salesforce/label/c.Accounts_Association';
import Full_Related_Type from '@salesforce/label/c.Full_Related_Type';
import Full_Account_name from '@salesforce/label/c.Full_Account_name';

const accountColumns = [ 
    {   label: Full_Account_name, fieldName: 'linkUrl', type: 'url', 
        typeAttributes: {label: { fieldName: 'accountName' }, target: '_blank'}},
    { label: Full_Related_Type, fieldName: 'isPrimaryOrSec'}
];


export default class Full_AssociatedAccountsOnABS extends LightningElement {
    
    @api recordId;
    @api absPlanId;
    @track accountRecords;
    @track error;
    @track accountColumns = accountColumns;
   
    Accounts_Association = Accounts_Association;
    @wire(getAssociatedAccounts,{ absPlanProductId: '$absPlanId' }) wiredAccounts({ error, data }) {
       
        if (data) {
            console.log('data::Full_AssociatedAccountsOnABS:'+data);
            this.accountRecords = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.accountRecords = undefined;
        }
    }
}