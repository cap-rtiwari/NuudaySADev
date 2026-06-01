import { LightningElement, track, api,wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import Name from '@salesforce/label/c.Name';
import Email from '@salesforce/label/c.Email';
import Phone from '@salesforce/label/c.Phone_column_name_for_component_ContactByRecordByAccount';
import Mobile from '@salesforce/label/c.Mobile_column_name_for_component_ContactByRecordByAccount';
import IsPrimary from '@salesforce/label/c.Is_Primary';
import Cancel from '@salesforce/label/c.Cancel';
import Edit from '@salesforce/label/c.EditAgreementHeader'; 
import NoPrimaryContactLinkedAccount from '@salesforce/label/c.No_Primary_contact_linked_to_account'; 
import Primary from '@salesforce/label/c.Primary'; 
import NewButton from '@salesforce/label/c.New';
import Contacts from '@salesforce/label/c.Contacts';  
import View from '@salesforce/label/c.View';
import RefreshHelpText from '@salesforce/label/c.RefreshHelpText';
import EmailOptIn from '@salesforce/label/c.Email_Opt_In';
import { NavigationMixin } from 'lightning/navigation';
import My_Resource from "@salesforce/resourceUrl/primarycontact";

export default class Contactslist extends NavigationMixin(LightningElement) {

    @api recordId;
    @api get objectApiName() {
        return this._objectApiName;
    }

    set objectApiName(apiName) {
        this._objectApiName = apiName;
        // Now we have the API name we can generate the required fields array
       this.fields = [ apiName + '.' + 'Primary_Contact_on_Account__c', apiName + '.' + this._pathToAccount ]; // updated to support SFT-5194
    }

    @api get pathToAccount() {
        return this._pathToAccount;
    }

    set pathToAccount(path) {
        this._pathToAccount = path;
    }

    // Tracked to make the getRecord reactive to changes
    @track fields;

    @track record = [];
    @track currentRecordId;
    @track totalContactRecords;
    @track lightningCardTitle = Contacts;

    @api LayoutName = 'Contact-TDC: Contact Layout';
    @api SectionNames = 'Contact Information,Privacy Settings';
    @api firstName = 'Contact-TDC: Contact Layout';
    @api cardTitle = 'Contact Information,Privacy Settings';
    
    @track AccountId;
    @track primaryContact;
    @track primaryContactImage = My_Resource; 
    @track primaryContactAvailable = true; 
    @track config;

    label = {
        Name,
        Email,
        EmailOptIn,
        Phone,
        Mobile,
        IsPrimary,
        Cancel,
        Edit,
        NewButton,
        Contacts,
        View,
        RefreshHelpText,
        NoPrimaryContactLinkedAccount,
        Primary 
    }

    @track rowaction = [
        { label: View, name: 'view' },
        { label: Edit, name: 'edit' },
    ];

    @wire(getRecord, { recordId: '$recordId', fields: '$fields' })
    wiredRecord({ error, data }) {
        if (data) {
          this.AccountId = data.fields[this._pathToAccount].value;
          this.primaryContact = data.fields['Primary_Contact_on_Account__c'].value; // added for SFT-5194
           
          if(!this.primaryContact){
            this.primaryContactAvailable = false;
          }
        }
    }
    
    connectedCallback() {
       
        let relatedObjectFilter = this._objectApiName === 'Account_Campaign_Member__c' ?
            "(Select Account__c from Account_Campaign_Member__c where Id = '"
            : (this._objectApiName === 'Opportunity' ?
                "(Select AccountId from Opportunity where Id = '" : "");
        this.config = {
            height: '12rem',
            objectName: "Contact",
            queryFilters: "Inactive__c = FALSE AND Created_by_assisted_contact_creation__c = FALSE AND AccountId IN " + relatedObjectFilter + this.recordId + "')",
            pageSize: 5,
            sortBy: 'Is_Primary_Contact__c',
            layoutName: this.LayoutName , 
            sectionNames: this.SectionNames,
            tableConfig: {
                columns: [
                    { api: 'Name', label: this.label.Name, fieldName: 'Name', sortable: true, hideDefaultActions: true },
                    {
                        api: 'Email',
                        label: this.label.Email,
                        fieldName: 'Email',
                        type: 'emailColumn',
                        sortable: true,
                        hideDefaultActions: true,
                        typeAttributes: {
                            emailAddress: { fieldName: 'Email' },
                            contactId: { fieldName: 'Id' }
                        }
                    },
                    {
                        api: 'MobilePhone', label: this.label.Mobile, fieldName: 'MobilePhone', hideDefaultActions: true, type: 'childClickToCall', typeAttributes: {
                            phone: { fieldName: 'MobilePhone' },
                            customid: this.recordId,
                            conid: { fieldName: 'Id' },
                            Name:{fieldName: 'Name'}
                        }
                    },
                    {
                        api: 'Phone', label: this.label.Phone, fieldName: 'Phone', hideDefaultActions: true, type: 'childClickToCall', typeAttributes: {
                            phone: { fieldName: 'Phone' },
                            conid: { fieldName: 'Id' },
                            customid:  this.recordId,
                            Name:{fieldName: 'Name'}
                        }
                    },
                    
                    { api: 'Email_Opt_In__c', label: this.label.EmailOptIn, fieldName: 'Email_Opt_In', type: 'boolean', initialWidth: 98},
                    {
                        type: 'action', typeAttributes: {
                            rowActions: this.rowaction
                        }
                    }
                ],
                hideCheckboxColumn: true,
                showRowNumberColumn: false,
                cacheable: true,
                resizeColumnDisabled: false
            }

        };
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
                        objectApiName: 'Contact',
                        actionName: 'view'
                    },
                });
                break;
            case 'edit':
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.currentRecordId,
                        objectApiName: 'Contact',
                        actionName: 'edit'
                    },
                });
                break;
        }
    }

    refreshTable(){
        this.template.querySelector('c-datatablelwc').refreshtable();
    }

    handleNewButtonStandard(){
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Contact',
                actionName: 'new'
            },
            state : {
                defaultFieldValues:"AccountId="+this.AccountId
            }
        });
    }

    totalRecordsCount(event){
        this.totalContactRecords = event.detail;
        this.lightningCardTitle = Contacts +'(' + this.totalContactRecords + ')';
        
    }
}