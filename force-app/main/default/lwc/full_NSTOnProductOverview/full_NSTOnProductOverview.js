/* eslint-disable no-console */
import { LightningElement ,api,wire, track } from 'lwc';

import getNonStdTerms from '@salesforce/apex/Full_NonStdTermsOnABSPlanCtrl.getNonStdTerms';
import Terms_Information from '@salesforce/label/c.Terms_Information';
import Non_Standard_Terms from '@salesforce/label/c.Non_Standard_Terms';
import Product_Group_Name from '@salesforce/label/c.Product_Group_Name';
import Payment_Terms from '@salesforce/label/c.Payment_Terms';
import Commitment_Terms from '@salesforce/label/c.Commitment_Terms';
import Cancellation_Terms from '@salesforce/label/c.Cancellation_Terms';

const NSTColumns = [
    
   { label: Product_Group_Name, fieldName: 'ProductGroupName'},
   { label: Cancellation_Terms, fieldName: 'CancellationTerm'},
   { label: Commitment_Terms, fieldName: 'CommitmentTerm'},
   { label: Payment_Terms, fieldName: 'PaymentTerm'}

    //{   label: Product Group, fieldName: 'linkUrl', type: 'url', 
   //     typeAttributes: {label: { fieldName: 'accountName' }, target: '_blank'}},
   // { label: Full_Related_Type, fieldName: 'isPrimaryOrSec'}
];
export default class Full_NSTOnProductOverview extends LightningElement {
    @api accountId;
    @api absPlanId;
    @track NSTRecords;
    @track hasRecords=false;
    @track NSTColumns = NSTColumns;
    @track error;
   
    label = {
        Terms_Information,
        Non_Standard_Terms
    }
    //console.log('in Full_NSTOnProductOverview....');
    @wire(getNonStdTerms,{ accountId: '$accountId',absPlanId: '$absPlanId'}) wiredNST({ error, data }) {
        
        if (data) {
            console.log('data:getNonStdTerms::'+JSON.stringify(data));
            
            console.log('data.size()LLLL'+data.length);
            this.NSTRecords = data;
            if(data.length!==0){this.hasRecords = true;}
            else{this.hasRecords = false;}
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.hasRecords = false;
            this.NSTRecords = undefined;
        } 
    }

}