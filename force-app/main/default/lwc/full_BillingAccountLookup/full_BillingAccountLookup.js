import { LightningElement, track, api, wire } from 'lwc';  
import { CurrentPageReference } from 'lightning/navigation';
import fetchBillingAccounts from '@salesforce/apex/BillingAccountLookupController.fetchBillingAccounts'; 
import getBillingAccountToBeRemoved from '@salesforce/apex/BillingAccountLookupController.getBillingAccountToBeRemoved';  
import associateBillingAccountWithParent from '@salesforce/apex/BillingAccountLookupController.associateBillingAccount';
import BILLINGACCOUNTOBJ from '@salesforce/schema/Billing_account__c';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';  
import NoResultsFound from '@salesforce/label/c.NoResultsFound'; 
import SearchBillingAccount from '@salesforce/label/c.SearchBillingAccount'; 
import SelectOnlyOneBillingAccount from '@salesforce/label/c.SelectOnlyOneBillingAccount'; 
import All from '@salesforce/label/c.All';
import WithinAccount from '@salesforce/label/c.Within_Account_Filter';
import WithinAccountInHierarchy from '@salesforce/label/c.Within_Account_in_Hierarchy_Filter';
import Save from '@salesforce/label/c.Save'; 
import FilterBillingAccount from '@salesforce/label/c.Filter_Billing_Account';
import SelectBillingAccount from '@salesforce/label/c.SelectBillingAccount';
import RemoveBillingAccount from '@salesforce/label/c.RemoveBillingAccount';
import ChooseOption from '@salesforce/label/c.ChooseOption';
import NoBillingAccountAssociated from '@salesforce/label/c.NoBillingAccountAssociated';
import BillingAccountBANId from '@salesforce/label/c.BillingAccountBANId';
import BillingAccountRemoved from '@salesforce/label/c.BillingAccountRemoved';
import Remove from '@salesforce/label/c.Remove';

  
export default class Full_BillingAccountLookup extends LightningElement {  

    @track columns = [];

    @track value = 'withinAccount';

    @track removeOption = false;

    @track showDatatable = true;

    @track selectOrRemove = 'select';

    @track billingAccToBeRemoved;

    @track billingAccSelected ='' ;

    @track searchKey;

    @track errorMessage;

    @track errorMessageBoolean = false;

    @track noBillingAccount = false;

    @track isRowsSelected = true;

    get options() {
        return [
                { label: WithinAccount, value: 'withinAccount' },
                { label: WithinAccountInHierarchy, value: 'withinAssoAccount' },
                { label: All, value: 'all' },
            ];
    }

    get selectOrRemoveBillingAccount(){
        return [
            { label: SelectBillingAccount, value: 'select' },
            { label: RemoveBillingAccount, value: 'remove' },
           
        ];
    }

    @track filterOption = 'withinAccount';
    
    label = {
        NoResultsFound,
        SearchBillingAccount,
        Save,
        SelectOnlyOneBillingAccount,
        FilterBillingAccount,
        Remove,
        ChooseOption,
        NoBillingAccountAssociated,
        BillingAccountBANId,
        BillingAccountRemoved,
    };
    
    @wire(getObjectInfo, { objectApiName: BILLINGACCOUNTOBJ })
    wiredOI({error, data}) {
        if (data) {
            this.columns = [  
                { label: data.fields.BAN_id__c.label, fieldName: 'BAN_id__c' },
                { label: data.fields.BAN_Name__c.label, fieldName: 'BAN_Name__c' },  
                { label: data.fields.Billing_Circuit__c.label, fieldName: 'Billing_Circuit__c' }, 
                { label: data.fields.Concerning__c.label, fieldName: 'Concerning__c' }, 
                { label: data.fields.Method__c.label, fieldName: 'Method__c' },
                { label: data.fields.Payment_Term__c.label, fieldName: 'Payment_Term__c' },
                { label: data.fields.Email__c.label, fieldName: 'Email__c' },  
                { label: data.fields.EAN__c.label, fieldName: 'EAN__c' }, 
                { label: data.fields.EDI_Address_Ref__c.label, fieldName: 'EDI_Address_Ref__c' },  
                { label: data.fields.Manual_Address__c.label, fieldName: 'Manual_Address__c' },
            ];  
        }
    } else (error) {
        console.error('error');
    }

    @wire(fetchBillingAccounts, {searchKey:'',parentId:decodeURIComponent(window.location.search).substring(13,28),filterCriteria:'withinAccount'})
    wireOutput({error,data}){
        if(data){
            if(data.length > 0){
                this.billingAccounts = data;  
                this.datatableVisible = true;
                this.noResultsMessage = false;
            }else{
                this.datatableVisible = false;
                this.noResultsMessage = true;
            }
        } else if(error){
            this.error = error;  
        }
    }
  
    @track billingAccounts;  
    @track error;     
    @track datatableVisible = false;
    @track noResultsMessage = false;
   
    handleKeyChange( event ) {  
          
        this.searchKey = event.target.value;  

        if ( this.searchKey && this.searchKey.length >= 2) {  
            this.fetchBillingAccountFromSF(this.searchKey,decodeURIComponent(window.location.search).substring(13,28),this.filterOption);
        } else  {
            this.fetchBillingAccountFromSF('',decodeURIComponent(window.location.search).substring(13,28),this.filterOption);  
        }
    } 

    handleSave(event) {
        this.clickedButtonLabel = event.target.title;
        this.isRowsSelected = true;
        if(this.clickedButtonLabel !== 'Remove'){
            var el = this.template.querySelector('lightning-datatable');
            var selected = el.getSelectedRows();
            var noRowsSelected = false;
            if(selected.length === 0){
                this.isRowsSelected = false; 
            }else{
                this.billingAccSelected = selected[0].Id;
            }
        }
        if(this.isRowsSelected === true){
            var urlStr = decodeURIComponent(window.location.search);
            const parentId = urlStr.substring(13,28);
            associateBillingAccountWithParent( { billingAccSelected:this.billingAccSelected,parentId:decodeURIComponent(window.location.search).substring(13,28) } )    
                .then(result => {  
                    if(result === 'Success'){
                        window.location.href = '/'+decodeURIComponent(window.location.search).substring(13,28);
                    }else{
                        this.errorMessage = result;
                        this.errorMessageBoolean = true;
                    }

                })  
                .catch(error => {  
                    console.log('error');
                });
        }
            
        
    }

    handleFilterChange(event){
        const selectedOption = event.detail.value;
        this.filterOption = selectedOption;
        if(selectedOption === 'all'){
            this.fetchBillingAccountFromSF(this.searchKey,decodeURIComponent(window.location.search).substring(13,28),'all');
        }
        else if (selectedOption === 'withinAccount'){
            this.fetchBillingAccountFromSF(this.searchKey,decodeURIComponent(window.location.search).substring(13,28),'withinAccount');
        } else if(selectedOption === 'withinAssoAccount'){
            this.fetchBillingAccountFromSF(this.searchKey,decodeURIComponent(window.location.search).substring(13,28),'withinAssoAccount');
        }
    }
    
    fetchBillingAccountFromSF(searchKey,parentId,filterCriteria){
        fetchBillingAccounts( { searchKey:searchKey,parentId:parentId, filterCriteria : filterCriteria } )    
            .then(result => {  
                if(result.length > 0){
                    this.billingAccounts = result;  
                    this.datatableVisible = true;
                    this.noResultsMessage = false;
                }else{
                    this.datatableVisible = false;
                    this.noResultsMessage = true;
                }
                
            })  
            .catch(error => {  
                this.error = error;  
            });  

    }

    handleSelectRemove(event){
        const selectedRadioOption = event.detail.value;
            if(selectedRadioOption === 'remove'){
                this.selectOrRemove = 'remove';
                this.showDatatable = false;
                this.errorMessageBoolean = false;
                getBillingAccountToBeRemoved( {parentId: decodeURIComponent(window.location.search).substring(13,28) } )    
                    .then(result => {  
                        if(result === null){
                            this.noBillingAccount = true;
                        }else{
                            this.billingAccToBeRemoved = result;
                            this.removeOption = true;
                        }
                        
                    })  
                    .catch(error => {  
                        console.log('error');
                    });
            }else{
                this.selectOrRemove = 'select';
                this.showDatatable = true;
                this.errorMessageBoolean = false;
            }
    }
  
}