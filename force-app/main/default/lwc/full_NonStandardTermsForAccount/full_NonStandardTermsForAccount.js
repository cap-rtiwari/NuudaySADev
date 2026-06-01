/**
 * @File Name          : full_NonStandardTermsForAccount.js
 * @Description        : Custom related list for Non standard terms
 * @Author             : Mads Dupont Heidemann
 * @Group              : Squad Sales Fulfillment
 * @Last Modified By   : Mads Dupont Heidemann
 * @Last Modified On   : 6.3.2020 13.55.14
 * @Modification Log   : 
 * Ver       Date            Author      		    Modification
 * 1.0    6.3.2020   Mads Dupont Heidemann          A simpler table with fewer columns
**/

/* eslint-disable no-console */
import { LightningElement ,api,wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

//import getActiveNonStdTermsWrapper from '@salesforce/apex/Full_NonStdTermsOnABSPlanCtrl.getActiveNonStdTermsWrapper';
import getAllNonStdTermsWrapper from '@salesforce/apex/Full_NonStdTermsOnABSPlanCtrl.getAllNonStdTermsWrapper';

import Non_Standard_Terms from '@salesforce/label/c.Non_Standard_Terms';
import Name from '@salesforce/label/c.Name';
import Product_Group_Name from '@salesforce/label/c.Product_Group_Name';
import Payment_Terms from '@salesforce/label/c.Payment_Terms';
import Commitment_Terms from '@salesforce/label/c.Commitment_Terms';
import Active from '@salesforce/label/c.Active';
import All from '@salesforce/label/c.All';
import Cancellation_Terms from '@salesforce/label/c.Cancellation_Terms';
import Opportunity_Number from '@salesforce/label/c.Opportunity_Number';
import CustomerFirst_Approval from '@salesforce/label/c.CustomerFirst_Approval';
//import Immediate_Credit from '@salesforce/label/c.Immediate_Credit';
//import RTILBA from '@salesforce/label/c.RTILBA';
//import Self_Service_Exemption from '@salesforce/label/c.Self_Service_Exemption';
//import Whitelisted from '@salesforce/label/c.Whitelisted';
//import Withhold_Invoice from '@salesforce/label/c.Withhold_Invoice';
//import Fee_Waiver from '@salesforce/label/c.Fee_Waiver';
//import Other_Service_Non_Standard_Terms from '@salesforce/label/c.Other_Service_Non_Standard_Terms';


const termColumns = [
    //{ label: Name, fieldName: 'Name', type: 'url'},
    { label: Name , type: 'button',
             typeAttributes: {label:{ fieldName: 'Name'}, name: 'Term_Action', variant: 'base' },
             title: { fieldName: 'Name' }, target: '_self'},
    { label: Product_Group_Name, fieldName: 'ProductGroupName'},
    { label: Payment_Terms, fieldName: 'PaymentTerm'},
    { label: Commitment_Terms, fieldName: 'CommitmentTerm'},
    { label: Cancellation_Terms, fieldName: 'CancellationTerm'},
    //{ label: Payment_Terms, type: 'button', 
    //    typeAttributes: {label: { fieldName: 'PaymentTerm'},
    //    title: { fieldName: 'OpportunityName' },  target: '_self',variant: 'base'}},
    //{ label: Commitment_Terms, type: 'button',
    //    typeAttributes: {label: { fieldName: 'CommitmentTerm' },
    //    title: { fieldName: 'OpportunityName' }, target: '_self',variant: 'base'}},
    //{ label: Cancellation_Terms, type: 'button',
    //    typeAttributes: {label: { fieldName: 'CancellationTerm' },
    //    title: { fieldName: 'OpportunityName' }, target: '_self',variant: 'base'}},
    // { label: Immediate_Credit, type: 'button',
	//	typeAttributes: {iconName:{ fieldName: 'Immediate_Credit' },
    //    title: { fieldName: 'OpportunityName' }, target: '_self',variant: 'base'}},
    // { label: RTILBA, type: 'button',
    //        typeAttributes: {iconName:{ fieldName: 'RTILBA' },
    //        title: { fieldName: 'OpportunityName' }, target: '_self',variant: 'base'}},
    // { label: Self_Service_Exemption, type: 'button',
    //        typeAttributes: {iconName:{ fieldName: 'Exemption_from_using_SE' },
    //        title: { fieldName: 'OpportunityName' }, target: '_self',variant: 'base'}},
    // { label: Whitelisted, type: 'button',
    //        typeAttributes: {iconName:{ fieldName: 'Whitelisted_Customers' },
    //        title: { fieldName: 'OpportunityName' }, target: '_self',variant: 'base'}},
    // { label: Withhold_Invoice, type: 'button',
    //        typeAttributes: {iconName:{ fieldName: 'Wait_Listed' },
    //        title: { fieldName: 'OpportunityName' }, target: '_self',variant: 'base'}},
    //{ label: Fee_Waiver, type: 'button',
    //        typeAttributes: {iconName:{ fieldName: 'Exemption_for_specific_fees' },
    //        title: { fieldName: 'OpportunityName' }, target: '_self',variant: 'base'}},

    // { label: Other_Service_Non_Standard_Terms, type: 'button',
    //        typeAttributes: {iconName:{ fieldName: 'Other_Non_Standard_Term' },
    //        title: { fieldName: 'OpportunityName' }, target: '_self',variant: 'base'}},
    { label: CustomerFirst_Approval, fieldName: 'CustomerFirstApproval', type: 'boolean'},
    { label: Opportunity_Number , type: 'button', 
             typeAttributes: {label:{ fieldName: 'OpportunityName'}, name: 'Opportunity_Action', variant: 'base'},
             title: { fieldName: 'OpportunityName' }, target: '_self'},
    { label: Active, fieldName: 'isActive', type: 'boolean', initialWidth:70}
    //{ label: Active, type: 'button',
    //        typeAttributes: {iconName:{ fieldName: 'isActive' },
    //        title: { fieldName: 'OpportunityName' }, target: '_self',variant: 'base'}}
];  


export default class Full_NonStdTermsForAccount extends NavigationMixin(LightningElement)  {
    
    buttonClicked;
    
    @api recordId;
    @api headerText;
    @api headerTextDanish;
    @track isLanguageDanish;
    @track isLanguageEnglish;
    @track totalRecords;
    
    @track termRecords;
    @track termRecordsOriginal;
    @track termRecordsActive = [];

    @track isCheck = true;
    @track error;
    @track termColumns = termColumns;

    @track i=1; 

    label = {
        Non_Standard_Terms,
        Name,
        Product_Group_Name,
        Payment_Terms,
        Commitment_Terms,
        Cancellation_Terms,
        Active,
        All,
        Opportunity_Number,
        CustomerFirst_Approval
        
    };

    @wire(getAllNonStdTermsWrapper,{ accountId: '$recordId' }) wiredAccounts2({ error, data }) {
        if (data && this.isCheck ) {
            
            this.termRecordsOriginal = data;
            for(let i=0; i < data.length;i++) {
                if(data[i].isActive === 'action:approval'){
                    this.termRecordsActive.push(data[i]);
                }
            }   
            this.termRecords = this.termRecordsActive;
            this.totalRecords = this.termRecordsActive.length;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.termRecords = undefined;
        }
    }

    //toggle will update the records here
    handleToggleClick() {
        this.isCheck = !this.isCheck;

         if(this.isCheck){
           this.termRecords = this.termRecordsActive;
           this.totalRecords = this.termRecordsActive.length;
        }else {
            this.termRecords = this.termRecordsOriginal;
            this.totalRecords = this.termRecordsOriginal.length;
        }
    }

    // Navigate to Opportunity record page on click on buttons
    handleRowActions(event) {

        console.log('Mads' + JSON.stringify(event.detail.action.name));

        if (event.detail.action.name==='Opportunity_Action') {
            var oppid = JSON.stringify(event.detail.row.OpportunityId);
            oppid = oppid.slice(1, -1);
                if(oppid) {
                    // Navigate to the opportunity record page
                    this[NavigationMixin.Navigate]({
                        type: 'standard__recordPage',
                        attributes: {
                            recordId: oppid,
                            objectApiName: 'Opportunity', 
                            actionName: 'view'
                     }
                });
            }
        } else if (event.detail.action.name==='Term_Action') {

            console.log('Hest2' + JSON.stringify(event.detail.row));
            console.log('Hest2' + JSON.stringify(event.detail.row.Name));

            var NonStdr = JSON.stringify(event.detail.row.Name);
            var NonStdrName = NonStdr.slice(1, -1);


            this[NavigationMixin.Navigate]({
                type: "standard__component",
                attributes: {
                    componentName: "c__Full_TermOverviewCmp",
                },
                state: {
                    c__NameId: NonStdrName
                }

            });

        }
    } 
}