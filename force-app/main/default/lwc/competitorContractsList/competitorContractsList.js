import { LightningElement, track, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';
import ContractType from '@salesforce/label/c.Contract_type';
import Competitor from '@salesforce/label/c.Competitor';
import ContractExpiryDate from '@salesforce/label/c.Contract_Expiry_Date';
import OtherContractDuration from '@salesforce/label/c.Other_Contract_Duration';
import NoOfMobiles from '@salesforce/label/c.Number_of_Mobiles';
import NoOfAccessLines from '@salesforce/label/c.Number_of_Access_Lines';
import Comments from '@salesforce/label/c.Comments';

export default class competitorContractsList extends NavigationMixin(LightningElement) {
    @api records;
    @api selectedRows;
    @api isRowSelected = false;
    @api maxRowsSelected = 10;
    @track currentRecordId;
    @track preSelectedRows = [];
    @track config;

    connectedCallback() {
        if(this.records.length == 1)
            this.preSelectedRows.push(this.records[0].Id);

        this.config = {
            height: '12rem',
            objectName: "Competitor_Contract__c",
            queryFilters: "",
            pageSize: 5,
            sortBy: '',
            tableConfig: {
                columns: [
                    { api: 'Competitor__c', initialWidth: 190, label: Competitor, fieldName: 'Competitor__c'},
                    { api: 'Contract_Type__c', initialWidth: 220, label: ContractType, fieldName: 'Contract_Type__c', sortable: true, hideDefaultActions: true },
                    { api: 'Contract_Expiry_Date__c', initialWidth: 172, label: ContractExpiryDate, fieldName: 'Contract_Expiry_Date__c', sortable: true, hideDefaultActions: true },
                    { api: 'Other_Contract_Duration__c', initialWidth: 190, label: OtherContractDuration, fieldName: 'Other_Contract_Duration__c'},
                    { api: 'Number_of_Mobiles__c', initialWidth: 127, label: NoOfMobiles, fieldName: 'Number_of_Mobiles__c'},
                    { api: 'Number_of_Access_Lines__c', initialWidth: 151, label: NoOfAccessLines, fieldName: 'Number_of_Access_Lines__c'},
                    { api: 'Comments__c', initialWidth: 143, label: Comments, fieldName: 'Comments__c'}
                ],
                hideCheckboxColumn: false,
                showRowNumberColumn: false,
                cacheable: true,
                resizeColumnDisabled: false,
                maxRowSelection: this.maxRowsSelected,
                selectedRows: this.preSelectedRows
            }
        };
        let inputRecords = this.records.length == 1 ? this.records : [];
        const attributeChangeEvent = new FlowAttributeChangeEvent('selectedRows', inputRecords);
        this.dispatchEvent(attributeChangeEvent);
    }

    renderedCallback() {
        let isRowSelected = this.records.length == 1 ? true : false;
        const isRowSelectedChangeEvent = new FlowAttributeChangeEvent('isRowSelected', isRowSelected);
        this.dispatchEvent(isRowSelectedChangeEvent);
    }
    @api
    validate() {
        if(!this.isRowSelected) {
            return {
                isValid: false,
                errorMessage: 'This is a required entry. At least 1 row must be selected.'
            };
        }
    }

    rowSelection(evt) {
        const attributeChangeEvent = new FlowAttributeChangeEvent('selectedRows', evt.detail.selectedRows);
        this.dispatchEvent(attributeChangeEvent);

        let isRowSelected = evt.detail.selectedRows.length == 0 ? false : true;
        const isRowSelectedChangeEvent = new FlowAttributeChangeEvent('isRowSelected', isRowSelected);
        this.dispatchEvent(isRowSelectedChangeEvent);
    }

    handleRowAction(event) {

        let actionName = event.detail.action.name;
        let row = event.detail.row;
        this.currentRecordId = row.Id;
        this.currentRow = row;

        switch (actionName) {
            case 'view':
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.currentRecordId,
                        actionName: 'view'
                    },
                });
                break;
            case 'edit':
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.currentRecordId,
                        actionName: 'edit'
                    },
                });
                break;
        }
    }
}