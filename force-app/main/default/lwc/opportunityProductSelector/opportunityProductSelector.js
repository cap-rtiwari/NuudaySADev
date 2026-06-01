/**
 * @description       :
 * @author            : rasmus.josefsen@accenture.com
 * @group             :
 * @last modified on  : 02-05-2023
 * @last modified by  : rasmus.josefsen@accenture.com
**/
import { LightningElement, api,wire} from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import getProductEntries from '@salesforce/apex/OpportunityProductSelectorCntrl.getProductEntries';
import createOpportunityLineItems from '@salesforce/apex/OpportunityProductSelectorCntrl.createOpportunityLineItems';
import getPicklistEntries from '@salesforce/apex/OpportunityProductSelectorCntrl.getPicklistEntries';

import SearchProduct from '@salesforce/label/c.Search_Product';
import ErrorMsgFetchProducts from '@salesforce/label/c.ErrorMsgFetchProducts';
import ModalSuccessUpdate from '@salesforce/label/c.ModalSuccessUpdate';
import ErrorMsgCouldnotaddproducts from '@salesforce/label/c.ErrorMsgCouldnotaddproducts';
import ErrorMsgNeedAtLeastOnePrice  from '@salesforce/label/c.ErrorMsgNeedAtLeastOnePrice';

const SEARCH_DELAY = 400;

export default class OpportunityProductSelector extends NavigationMixin(LightningElement) {
    @api oppId;
    @api duration;
    @api priceBookId;

    connectedCallback() {
        this.availableProducts = [];
        this.selectedProducts = [];
        this.fetchProductEntries();
    }

    products = [];
    selectedProducts = [];
    draftValues = [];
    searchKey;
    loading;
    _searchThrottlingTimeout;
    _searchThrottlingTimeout;

    availableProducts;  //store the results that matches the search key

    selectedProducts = []; // if "show selected" button is clicked, save all selected rows here
    selectedIds  = [];
    lstSelectedRecords;

    label = {SearchProduct, ErrorMsgFetchProducts, ModalSuccessUpdate, ErrorMsgCouldnotaddproducts, ErrorMsgNeedAtLeastOnePrice};

    columns = [
        { label: 'Produkt Navn', type: 'text', fieldName: 'productName', wrapText:true}, //wrap text
        { label: 'Antal', type: 'number', fieldName: 'quantity', editable: true},
        { label: 'Engangspris/Salgspris',  type: 'currency', fieldName: 'oneTimeCharge', editable: true},
        { label: 'Kvartalspris', type: 'currency', fieldName: 'recurringCharge', editable: true},
        { label: 'Varighed', type: 'number', fieldName: 'duration', editable: false, fixedWidth:1, hideLabel:true}, //hide the "Varighed" (duration) column
        //TM_Forecast_Type__c
        { label: 'Salgstype', type: 'customComboBox', fieldName: 'forecastType', editable: true,
            typeAttributes: {
                options: {fieldName: 'salgstypeOptions'},
                value: {fieldName: 'forecastType'}
            }
        },

        { label: 'Producent', type: 'customComboBox', fieldName: 'vendor', editable: true,
            typeAttributes: {
                options: {fieldName: 'vendorOptions'},
                value: {fieldName: 'vendor'}
            }
        },
    ];


/*
    @wire(getObjectInfo, { objectApiName: OPPORTUNITYLINEITEM_OBJECT })
    wireObjInfo({ data, error }){
        //console.table(Object.entries(data));
        if (data)  {
            //console.log(data.fields);
            const fields = data.fields;
            console.log(fields);
            //console.table(Object.keys(fields));
            for(const key in Object.keys(fields)) {
                console.log('key is ' + key);
                console.log(fields.key.value);
            }/*
            const fieldMap = Object.keys(fields).map(key => ({
                [fields[key].value]: fields[key].label
            }));

            for(const obj in fieldMap) {
                console.log(obj);
            }*/
        /*
        } else if(error){
            //handleError
            console.log('wire error');
            console.log(error);
        }
    }
*/

    async fetchProductEntries() {
        this.loading = true;
        Promise.all(
            [
                getPicklistEntries({objectName: 'OpportunityLineItem', fieldApiName: 'Vendor1__c'}),
                getProductEntries({priceBookId: this.priceBookId, oppId: this.oppId, duration: this.duration, searchKey: this.searchKey}),
                //TM_Forecast_Type__c
                getPicklistEntries({objectName: 'OpportunityLineItem', fieldApiName: 'TM_Forecast_Type__c'}),
            ]
        ).then((response) => {
            const vendorPicklistValues = response[0];
            let vendorOptionList = Object.entries(vendorPicklistValues).map(([key, value]) => ({label: key, value})); // Create object for vendor picklist values
            //TM_Forecast_Type__c
            const salgstypePicklistValues = response[2];
            let salgstypeOptionList = Object.entries(salgstypePicklistValues).map(([key, value]) => ({label: key, value})); //
            // Add helper columns to the response and assign to available products
            this.availableProducts = response[1].map((row, index) => {
                let checkboxId = 'checkbox-' + index;
                let checkboxButtonId = 'check-button-label-' + index;
                let vendorOptions = vendorOptionList;
                //TM_Forecast_Type__c
                let salgstypeOptions = salgstypeOptionList;
                //added salgstypeOptions below
                return {...row, checkboxId, checkboxButtonId, salgstypeOptions, vendorOptions};
            });

            // Build a map of selected products = current opportunity line items
            let selectedTemp = this.availableProducts.filter(product => product.isSelected).map(product => product.product2Id);
            this.selectedProducts = selectedTemp;

            this.loading = false;
        }).catch((error) => {
            console.log(error);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: this.label.ErrorMsgFetchProducts,
                    variant: 'error'
                })
            );
            this.loading = false;
        });
    }


    @api
    handleSave() {
        this.loading = true;
        let dataTable = this.template.querySelector("c-datatable-picklist");
        let selectedOppProducts = dataTable.getSelectedRows();
        // Build Object as lookup for draft values
        let selectedOppProductObj = selectedOppProducts.reduce((accumulator, product) => {
            accumulator[product.product2Id] = product;
            return accumulator;
        }, {});

        // Get draft values and remove any potential blank fields
        let draftedValues =  dataTable.draftValues.filter(draft => {
            return Object.values(draft).some(field => field !== '');
        });
        draftedValues.forEach(obj => {
            Object.keys(obj).forEach(key => {
                if (obj[key] === '')  {
                    delete obj[key];
                }
            });
        });

        // Combine draft and selected products to return only selected products with new draft values
        let productsToUpdate = draftedValues.map(draft => {
            let productLineMatches = selectedOppProductObj[draft.product2Id];
            if (!productLineMatches) {
                return null;
            }
            return Object.assign(productLineMatches, draft);
        }).filter(Boolean);

        const invalidProducts = productsToUpdate.filter(element => (!element.oneTimeCharge && !element.recurringCharge));

        if(invalidProducts.length > 0){
            this.loading = false;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: this.label.ErrorMsgNeedAtLeastOnePrice,
                    variant: 'error'
                })
            );
        }else{
            // Update or Insert opportunityLineItems with supplied values
            createOpportunityLineItems({opportunityId: this.oppId, products: productsToUpdate, priceBookId: this.priceBookId})
                .then(result => {
                    // Report success with a toast
                    this.loading = false;
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Success',
                            message: this.label.ModalSuccessUpdate,
                            variant: 'success'
                        })
                    );
                    // Navigate to record
                    this.navigateToRecord();
                })
                .catch(error => {
                    this.loading = false;
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: this.label.ErrorMsgCouldnotaddproducts,
                            variant: 'error'
                        })
                    );
                });
        }
    }



    handleSearch(event){
        this.searchKey = event.target.value.toLowerCase();
        if (this._searchThrottlingTimeout) {
            clearTimeout(this._searchThrottlingTimeout);
        }
        this._searchThrottlingTimeout = setTimeout(() => {
            this.fetchProductEntries();
            this._searchThrottlingTimeout = null;
        }, SEARCH_DELAY);
    }

    navigateToRecord() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.oppId,
                actionName: 'view'
            }
        });
    }



}