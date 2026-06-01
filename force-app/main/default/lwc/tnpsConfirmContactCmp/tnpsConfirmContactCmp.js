import { LightningElement,track,wire,api } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import tnspsSurveyObj from '@salesforce/schema/tNPS_Survey__c';
import reasonForNoConfirmation from '@salesforce/schema/tNPS_Survey__c.Reason_for_no_confirmation__c';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import { encodeDefaultFieldValues } from 'lightning/pageReferenceUtils';
//import getContactRecords from '@salesforce/apex/TnpsProcessController.getContactRecords';
//import createtnpsRecord from '@salesforce/apex/TnpsProcessController.createtnpsRecord';
import Name from '@salesforce/label/c.Name';
import Phone from '@salesforce/label/c.Phone_column_name_for_component_ContactByRecordByAccount';
import MobilePhone from '@salesforce/label/c.Mobile_column_name_for_component_ContactByRecordByAccount';
import Email from '@salesforce/label/c.Email';
import ConfirmTheContact from '@salesforce/label/c.Confirm_the_Contact';
import NewContact from '@salesforce/label/c.NewContact';
import CantConfirmContact from '@salesforce/label/c.CantConfirmContact';
import ConfirmContactButton from '@salesforce/label/c.ConfirmContactButton';
import ReasonForNoConfirmation from '@salesforce/label/c.ReasonForNoConfirmation';
import NoContactsFound from '@salesforce/label/c.NoContactsFound';
import Back from '@salesforce/label/c.Back_Button';
import Save from '@salesforce/label/c.Save';
import ConfirmContactSuccessMessage from '@salesforce/label/c.ConfirmContactSuccessMessage';
import CantConfirmContactSuccessMessage from '@salesforce/label/c.CantConfirmContactSuccessMessage';
import ConfirmContactNoReasonValidation from '@salesforce/label/c.ConfirmContactNoReasonValidation';
import { subscribe, unsubscribe, onError, setDebugFlag, isEmpEnabled }  from 'lightning/empApi';

const COLS=[
    {label:Name,fieldName:'Name', type:'text'},
    {label:Phone,fieldName:'Phone', type:'text'},
    {label:MobilePhone,fieldName:'MobilePhone', type:'text'},
    {label:Email,fieldName:'Email', type:'text'}

];
const ACMFIELDS = [
    'Account_Campaign_Member__c.Account__c', 'Account_Campaign_Member__c.IsOverTime__c',
    'Account_Campaign_Member__c.Status__c', 'Account_Campaign_Member__c.CampaignType__c',
    'Account_Campaign_Member__c.TnpsRecordCreated__c'
];
const OPPFIELDS = [
    'Opportunity.AccountId', 'Opportunity.IsOverTime__c', 'Opportunity.TnpsRecordCreated__c'
];

export default class TnpsConfirmContactCmp extends NavigationMixin(LightningElement) {
    contList;
    cols = COLS;
    value ='';

    @api recordId;
    @track preSelectedRows;
    @track selectedContact;
    @track bShowModal = false;
    @track isnoconfirm = false;
    @track isNoContacts = false;
    @track noDataFound = false;
    @track AccountId;
    @track pickvalue;
    @track selectedRows = [];
    @track callTimeStamp;
    @track callDuration;
    @track isOverTime;

    label = {
        Name,
        Phone,
        MobilePhone,
        Email,
        ConfirmTheContact,
        NewContact,
        CantConfirmContact,
        ConfirmContactButton,
        ReasonForNoConfirmation,
        NoContactsFound,
        Back,
        Save,
        ConfirmContactSuccessMessage,
        CantConfirmContactSuccessMessage
    };

    subscription = {};
    @api channelName = '/event/AutoRefreshPage__e';

    // Initializes the component
    connectedCallback() {
        // Register error listener
        this.registerErrorListener();
        this.handleSubscribe(this);
    }

    renderedCallback() {
        this.fetchContactRecordsOnACM(this.recordId);
    }

    fetchContactRecordsOnACM(recordId){
        getContactRecords({ relatedObjId: recordId, accountId: this.AccountId })
            .then(result => {
                if(result.contList.length > 0){
                    console.log(result);
                    this.isNoContacts = false;
                    this.contList=result.contList;
                    this.noDataFound = false;
                }else{
                    this.noDataFound = true;
                }
                this.callDuration = result.callDuration;
                this.callTimeStamp = result.callTimeStamp;
                this.preSelectedRows = result.selectedIdSet;
                this.selectedContact = this.preSelectedRows[0];
                this.errorList=undefined;
             })
            .catch(error => {
                console.log(error);
            });

    }

    // Handles subscribe button click
    handleSubscribe(compRef) {
        // Callback invoked whenever a new event message is received
        const messageCallback = function(response) {

            var obj = JSON.parse(JSON.stringify(response));
            if(obj.data.payload.ACM_Record_Id__c === compRef.recordId){
                console.log('event:' + response);
                compRef.bShowModal = true;
            }
        };

        // Invoke subscribe method of empApi. Pass reference to messageCallback
        subscribe(this.channelName, -1, messageCallback).then(response => {
            // Response contains the subscription information on subscribe call
            console.log('Subscription request sent to: ', JSON.stringify(response.channel));
            this.subscription = response;
        });
    }

    registerErrorListener() {
        // Invoke onError empApi method
        onError(error => {
            console.log('Received error from server: ', JSON.stringify(error));
            // Error contains the server-side error
        });
    }

    @wire(getRecord, { recordId: '$recordId', fields: ACMFIELDS })
    wiredRecordACM({ error, data }) {
        if (data) {
            let status = data.fields.Status__c.value;
            let campaignType = data.fields.CampaignType__c.value;
            let tnpsRecordCreated = data.fields.TnpsRecordCreated__c.value
            this.AccountId = data.fields.Account__c.value;
            this.isOverTime = data.fields.IsOverTime__c.value;
            if (
                (this.isOverTime && campaignType === 'Fiber')
                || (this.isOverTime && campaignType !== 'Fiber' && status === 'Not Interested' && !tnpsRecordCreated)
            ) {
                this.bShowModal = true;
            }
        }
    }

    @wire(getRecord, { recordId: '$recordId', fields: OPPFIELDS })
    wiredRecordOpp({ error, data }) {
        if (data) {
            this.AccountId = data.fields.AccountId.value;
            this.isOverTime = data.fields.IsOverTime__c.value;
            let tnpsRecordCreated = data.fields.TnpsRecordCreated__c.value

            if(this.isOverTime && tnpsRecordCreated == false)
                this.bShowModal = true;
        }
    }

    handleChange(event) {
        this.value = event.detail.value;
        this.pickvalue = event.detail.value;
    }

    // to get the default record type id, if you dont' have any recordtypes then it will get master

    @wire(getObjectInfo, { objectApiName: tnspsSurveyObj })

    accountMetadata;

    // now get the industry picklist values

    @wire(getPicklistValues,
        {recordTypeId: '$accountMetadata.data.defaultRecordTypeId',
        fieldApiName: reasonForNoConfirmation
        }
    )
    industryPicklist;

    handleNewButtonStandard(){
        const defaultValues = encodeDefaultFieldValues({
            AccountId: this.AccountId,
            ACM_Record_Id__c: this.recordId
        });
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Contact',
                actionName: 'new'
            },
            state : {
                defaultFieldValues:defaultValues
            }
        });
    }

    openModal() {
        // to open modal window set 'bShowModal' tarck value as true
        this.bShowModal = true;
    }

    rowSelection(evt) {
        this.selectedContact = evt.detail.selectedRows[0].Id;
    }

    confirmContact(){
          this.createtnpsRecord(true,this.selectedContact,null)
    }


    cantconfirm(){
        this.isnoconfirm = true;

    }

    Saverecord(){
        if(this.pickvalue === null || this.pickvalue === undefined){
            const evt = new ShowToastEvent({
                title: 'Error',
                message: ConfirmContactNoReasonValidation,
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
        }else{
            this.createtnpsRecord(false,null,this.pickvalue);
        }
    }

    createtnpsRecord(isConfirmed,confirmedContact,noConfirmReason){
        var successMessage;
        if(isConfirmed){
            this.successMessage = ConfirmContactSuccessMessage;
        }else{
            this.successMessage = CantConfirmContactSuccessMessage;
        }
        createtnpsRecord({recordId: this.recordId, ContactId: confirmedContact, noConfirmReason: noConfirmReason , callDuration: this.callDuration ,callTimeStamp: this.callTimeStamp })
        .then(result=>{
            this.isnoconfirm = false;
            this.bShowModal = false;
            if(isConfirmed){
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.recordId,
                        objectApiName: 'Account_Campaign_Member__c',
                        actionName: 'view'
                    }
                });
            }
            const evt = new ShowToastEvent({
                title: 'Success',
                message: this.successMessage,
                variant: 'Success',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
        })
        .catch(error=>{
            const evt = new ShowToastEvent({
                title: 'Error',
                message: error,
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
        })

    }


    closeModal(){
        this.isnoconfirm = false;
    }
    gobacktomodel(){
        this.isnoconfirm = false;
    }

}