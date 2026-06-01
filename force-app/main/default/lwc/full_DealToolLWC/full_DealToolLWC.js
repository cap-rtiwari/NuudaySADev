/* eslint-disable no-console */
import { LightningElement,api,wire,track } from 'lwc';
import accountsBelow from '@salesforce/resourceUrl/AccountsBelow';
import getAccountLIDWrapperList from '@salesforce/apex/Full_DealToolLightningCtrl.getAccountLIDWrapperList';

const accountColumns = [ 
    {   label: 'Account navn', fieldName: 'linkUrl', type: 'url', 
        typeAttributes: {label: { fieldName: 'accountName' }, target: '_self'}},
    { label: 'KIS nummer', fieldName: 'KISNumber'},
    { label: 'Aktive Lids', fieldName: 'LidsCount', initialWidth:100},
    {   label: 'Ovenliggende account', fieldName: 'parentAccountURL', type: 'url', 
        typeAttributes: {label: { fieldName: 'parentAccountName' }, target: '_self'}}
];


export default class DealToolLWC extends LightningElement {
    @api accountId;
    @api showSpinner = false;
    @track AcctsNLidswrapperList;
    accountsBelowImage = accountsBelow;
    @track accountColumns = accountColumns;
    @track cssDisplay = '';
    @track hasRecords=false;

    @wire(getAccountLIDWrapperList,{ accountId: '$accountId' }) wiredAccRecords({ error, data }) {
        this.showSpinner = true;
        console.log('in wire method');
        if (data) {
            console.log('data:::'+data);
            this.AcctsNLidswrapperList = data;
            if(data.length!==0){this.hasRecords = true;}
            else{this.hasRecords = false;}
            this.error = undefined;
            this.cssDisplay = 'hidemodel';
        } else if (error) {
            console.log('error::::'+JSON.stringify(error));
            this.error = error;
            this.AcctsNLidswrapperList = undefined;
            this.hasRecords = false;
            this.cssDisplay = 'hidemodel';
        }
    }

    
}