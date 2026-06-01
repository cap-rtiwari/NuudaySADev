import { LightningElement, api, wire, track } from 'lwc';
import getAbsPlanListOnToggle from '@salesforce/apex/Full_ABSPlanListOnAccountCtrl.getAbsPlanListOnToggle';
import getSecurity from '@salesforce/apex/AccountsAssociationController.validateUserAccess';
import { NavigationMixin } from 'lightning/navigation';

import Customer_Agreement_Products from '@salesforce/label/c.Customer_Agreement_Products';
import Name from '@salesforce/label/c.Name';
import Record_Type from '@salesforce/label/c.Record_Type';
import Product_List from '@salesforce/label/c.Product_List';
import Association_Type from '@salesforce/label/c.Association_Type';
import isDocumentAvailable from '@salesforce/label/c.isDocumentAvailable';
import Active from '@salesforce/label/c.Active';
import All from '@salesforce/label/c.All';
import Special_Notes from '@salesforce/label/c.Special_Notes';
import NewAgreement from '@salesforce/label/c.NewAgreement';
import NewAgreementTitel from '@salesforce/label/c.NewAgreementTitel';
import EditAgreementHeader from '@salesforce/label/c.EditAgreementHeader';
import { refreshApex } from '@salesforce/apex';

// Not SPOC users
const absColumns1 = [
    { label: Name , type: 'button',
             typeAttributes: {label:{ fieldName: 'absName'}, name: 'CA_Action', variant: 'base' },
             title: { fieldName: 'absName' }, target: '_self'},
    { label: Record_Type, fieldName: 'RecordType',initialWidth:120},
    { label: Product_List, fieldName: 'ProductList'},
    { label: Special_Notes, fieldName: 'SpecialNotes'},
    { label: Association_Type, fieldName: 'AssociationType',initialWidth:100},
    { label: isDocumentAvailable, fieldName: 'isDocumentAvailable',type: 'boolean',initialWidth:90},
    { label: Active, fieldName: 'isActive',type: 'boolean',initialWidth:70}  
   
 ];


// SPOC users
 const absColumns2 = [
    { label: Name , type: 'button',
             typeAttributes: {label:{ fieldName: 'absName'}, name: 'CA_Action', variant: 'base' },
             title: { fieldName: 'absName' }, target: '_self'},
    { label: Record_Type, fieldName: 'RecordType',initialWidth:110},
    { label: Product_List, fieldName: 'ProductList'},
    { label: Special_Notes, fieldName: 'SpecialNotes'},
    { label: Association_Type, fieldName: 'AssociationType',initialWidth:100},
    { label: isDocumentAvailable, fieldName: 'isDocumentAvailable',type: 'boolean',initialWidth:90},
    { label: Active, fieldName: 'isActive',type: 'boolean',initialWidth:70},
    { label: EditAgreementHeader, type: 'button-icon', initialWidth: 80, typeAttributes: {
        iconName: 'action:edit',
        title: EditAgreementHeader,
        variant: 'border-filled',
        alternativeText: 'Edit'
    } 
 }
   
 ];

export default class ABSPlanListOnAccountLWC extends NavigationMixin(LightningElement)  {
    
    @api recordId;
    @track absRecords;
    @track absOriginalRecords;
    @track totalRecords;
    @track ActiveRecords = [];
    @track error;
    @track isCheck = true;
    @track absColumns=absColumns1;
    @track security;
    
    wiredABSplanData;
    
    label = {
        Customer_Agreement_Products,
        Name,
        Record_Type,
        Product_List,
        Association_Type,
        Active,
        All,
        NewAgreement,
        NewAgreementTitel,
        EditAgreementHeader
    };

    @wire(getSecurity) wiredGetSecurity ({ error, data})  {

        window.console.log('Hello Security: ' + data);

        if (data) {

            this.security = data;
            this.error = undefined;
            
            if (this.security===true) {

                this.absColumns = absColumns2

            } else {

                this.absColumns = absColumns1
            }

            
        } else if (error) {

            this.error = error;
            this.security = undefined;
        }

    }

    @wire(getAbsPlanListOnToggle,{ accountId: '$recordId'}) 
    imperativeWiring(result) {

        this.wiredABSplanData = result; 
        const { data, error } = result;
        this.ActiveRecords = [];
        this.absOriginalRecords = [];

        if (data) {

            this.absOriginalRecords = data;
            console.log('Hello antal total:' + data.length);
            this.error = undefined;
            
            for(let i=0; i < data.length;i++) {
                if(data[i].isActive === true){
                    this.ActiveRecords.push(data[i]);
                }
            }  

            console.log('Hello antal active: ' + this.ActiveRecords.length);
            
            if(this.isCheck===true) {
            this.absRecords = this.ActiveRecords;
            this.totalRecords = this.ActiveRecords.length;
            } else {
            this.absRecords = this.absOriginalRecords;
            this.totalRecords = this.absOriginalRecords.length;
            }
            
        } else if (error) {
            this.error = error;
            this.absRecords = undefined;
        }
    }
    

    renderedCallback(){
        
        console.log('Hello Refresh'); 
        refreshApex(this.wiredABSplanData); 
        
    }

    handleToggleClick() {

        console.log('Hello Toogle');
        this.isCheck  = !this.isCheck;

         if(this.isCheck){
            this.absRecords = this.ActiveRecords;
            this.totalRecords = this.ActiveRecords.length;

        }else {
            this.absRecords = this.absOriginalRecords;
            this.totalRecords = this.absOriginalRecords.length;
        }

    }
   
  
    handleRowAction(event) {

        if (event.detail.action.name==='CA_Action') {
            console.log('Hest2' + JSON.stringify(event.detail.row));
            var absPlanRecord = JSON.stringify(event.detail.row.absRecord).slice(1, -1);
            var accountRecord = JSON.stringify(event.detail.row.accountRecord).slice(1, -1);
            var token = JSON.stringify(event.detail.row.token);

            this[NavigationMixin.Navigate]({
                type: "standard__component",
                attributes: {
                    componentName: "c__full_ProductoverviewMainCmp",
                },
                state: {
                    c__absPlanId: absPlanRecord,
                    c__accountId: accountRecord,
                    c__TokenId: token
                },

            });

        } else {

            var absPlanRecordId = JSON.stringify(event.detail.row.absRecord).slice(1, -1);

            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    "recordId": absPlanRecordId,
                    "actionName": "edit"
                },
            });
        }

        
    }

    handleNew() {

        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                "objectApiName": "ABSplan_Product__c",
                "actionName": "new"
            },
            state: {
                nooverride: '1',
                useRecordTypeCheck: '1',
                navigationLocation: 'MRU_LIST'
            }

        });

        

    }

    
}