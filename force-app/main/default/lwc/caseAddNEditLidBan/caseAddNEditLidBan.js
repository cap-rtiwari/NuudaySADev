import { LightningElement,track,wire,api } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import updateLIDOrBANForCase from '@salesforce/apex/CaseLIDAndBANAdditionCtrl.updateLIDOrBANForCase'; 
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import AddLIDs from '@salesforce/label/c.AddLIDs';
import AddBANs from '@salesforce/label/c.AddBANs';
import LIDTextHelp from '@salesforce/label/c.LIDTextHelp';
import BANTextHelp from '@salesforce/label/c.BANTextHelp';
import AllLIDs from '@salesforce/label/c.AllLIDs';
import AllBANs from '@salesforce/label/c.AllBANs';
import EditLIDs from '@salesforce/label/c.EditLIDs';
import EditBANs from '@salesforce/label/c.EditBANs';
import EditBANHelp from '@salesforce/label/c.EditBANHelp';
import EditLIDHelp from '@salesforce/label/c.EditLIDHelp';
import AllBANHelp from '@salesforce/label/c.AllBANHelp';
import AllLIDHelp from '@salesforce/label/c.AllLIDHelp';
import Save from '@salesforce/label/c.Save';
import NewValueSuccessMessage from '@salesforce/label/c.NewValueSuccessMessage';
import ExistingValueSuccessMessage from '@salesforce/label/c.ExistingValueSuccessMessage';
import InvalidInput from '@salesforce/label/c.InvalidInput';
import CaseUpdateFailed from '@salesforce/label/c.CaseUpdateFailed';
import BANNumber from '@salesforce/label/c.BANNumber';
import ValidationMessageEmptyLID from '@salesforce/label/c.ValidationMessageEmptyLID';
import ValidationMessageEmptyBAN from '@salesforce/label/c.ValidationMessageEmptyBAN';

const FIELDS = ['Case.All_LIDs__c', 'Case.All_Account_Numbers__c'];

export default class LIDDisplayDemo extends LightningElement {
    @api recordId;
    @track newlid = '';
    @track newBillingAccount = '';
    @track lidvalues;
    @track accountIdvalues;
    @track editExistingLids = false;
    @track editExistingBillingAcc = false;
    @track invalidinput = false;
    @track invalidinputBAN = false;
    @track saveSpinner = false;
    @track showsavebutton = false;

    label = {
        AddLIDs,
        AddBANs,
        LIDTextHelp,
        BANTextHelp,
        AllLIDs,
        AllBANs,
        EditLIDs,
        EditBANs,
        EditBANHelp,
        EditLIDHelp,
        AllBANHelp,
        AllLIDHelp,
        Save,
        NewValueSuccessMessage,
        ExistingValueSuccessMessage,
        InvalidInput,
        CaseUpdateFailed
    };
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredRecord({ error, data }) {
        if (data) {
            this.lidvalues = data.fields.All_LIDs__c.value;
            this.accountIdvalues = data.fields.All_Account_Numbers__c.value;
        }
    }
    // Reset the error flag on focus.
    onFocusInputField(event){
        this.invalidinput = false;
        this.invalidinputBAN = false;
        this.showsavebutton = true;
    }
   // Method on the LID and BAN save.
    updateLIDOrBAN(event){
        var buttonClicked = event.target.title;
        var inptextarea=this.template.querySelectorAll('textarea');
        var inptext=this.template.querySelectorAll('lightning-textarea');
        var newLIDOrBAN;
        var existingLIDOrBAN;
        // Get the value of the input text or text area based on the option of edit.
        if(buttonClicked === 'SaveLID'){
            if(this.editExistingLids){
                inptextarea.forEach(function(element){
                    if(element.name==="LIDtextarea"){
                        existingLIDOrBAN=element.value;
                    }
                },this);
                    this.updateLIDOrBANForCase(existingLIDOrBAN,'LID',this.lidvalues, false);
            }else{
                inptext.forEach(function(element){
                    if(element.name=="LIDText"){
                        newLIDOrBAN=element.value;
                        
                    }
                },this);
                if(this.validateInputLidorBan(newLIDOrBAN, ValidationMessageEmptyLID)){
                    this.updateLIDOrBANForCase(newLIDOrBAN,'LID',this.lidvalues,true);
                }
            }
        } else if(buttonClicked === 'SaveBAN'){
            if(this.editExistingBillingAcc){
                inptextarea.forEach(function(element){
                    if(element.name==="BANtextarea"){
                        existingLIDOrBAN=element.value;
                    }
                },this);
                this.updateLIDOrBANForCase(existingLIDOrBAN,BANNumber,this.accountIdvalues, false);
            }else{
                inptext.forEach(function(element){
                    if(element.name=="BANText"){
                        newLIDOrBAN=element.value;
                    }
                },this);
                
                if(this.validateInputLidorBan(newLIDOrBAN,ValidationMessageEmptyBAN)){
                    this.updateLIDOrBANForCase(newLIDOrBAN,BANNumber,this.accountIdvalues,true);   
                }    
            }
        }
    }
    updateLIDOrBANForCase(lidorbanvalue,LIDOrBAN,existingLIDOrBAN,isNew){
        var toastMessageValue;
        this.saveSpinner = true;
        updateLIDOrBANForCase( { caseId:this.recordId, lidorbanvalue :lidorbanvalue, existingLIDOrBAN : existingLIDOrBAN,LIDOrBAN :LIDOrBAN, isNew:isNew} )    
            .then(result => { 
                var inptext = this.template.querySelectorAll('lightning-textarea');	
                inptext.forEach(function(element){	
                    element.value = '';	
                },this);
                if(isNew){ 
                    toastMessageValue = NewValueSuccessMessage;
                }else{
                    this.editExistingLids = false;
                    this.editExistingBillingAcc = false;
                    toastMessageValue = ExistingValueSuccessMessage;
                }
                if(LIDOrBAN === 'LID'){
                    if(typeof result.All_LIDs__c !== 'undefined' && result.All_LIDs__c !== null){
                        this.lidvalues =  result.All_LIDs__c.trim();
                    }
                }else{
                    if(typeof result.All_Account_Numbers__c !== 'undefined' && result.All_Account_Numbers__c !== null){
                        this.accountIdvalues = result.All_Account_Numbers__c.trim();
                    }
                }
                this.showsavebutton = false;
                this.saveSpinner = false;
                const evt = new ShowToastEvent({
                    title: 'Record Update',
                    message: LIDOrBAN + ' ' + toastMessageValue,
                    variant: 'success',
                    mode: 'dismissable'
                });
                this.dispatchEvent(evt);
            })
            .catch(error => { 
               
                this.saveSpinner = false;
                const evt = new ShowToastEvent({
                    title: 'Error',
                    message: error.body.message,
                    variant: 'error',
                    mode: 'dismissable'
                });
                this.dispatchEvent(evt);
            });  
        }
        
    // Method performs action on clicking Edit LIDs and BANs.
    oncheckboxchecked(event){
        this.invalidinput = false;
        this.caseUpdateFailed = false;
        const checked = event.target.checked;
        const lidOrAccIdEdit = event.target.name;
        if(lidOrAccIdEdit === 'EditLIDCheckbox'){
            if(checked === true){
                this.editExistingLids = true;
                this.showsavebutton = true;
            }else{
                if(typeof this.lidvalues !== 'undefined' && this.lidvalues !== null){
                    this.lidvalues = this.lidvalues;
                }
                this.editExistingLids = false;
            }
        }else{
            if(checked === true){
                this.editExistingBillingAcc = true;
                this.showsavebutton = true;
            }else{
                if(typeof this.accountIdvalues !== 'undefined' && this.accountIdvalues !== null){
                    this.accountIdvalues = this.accountIdvalues;
                }
                this.editExistingBillingAcc = false;
            }
        }
    }
    validateInputLidorBan(inputString,validationMessage){
        if(typeof inputString == 'undefined' || inputString == ''){
            const evt = new ShowToastEvent({
                title: 'Error',
                message: validationMessage,
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
            return false;
        }else {
            return true;
        }
    }
}