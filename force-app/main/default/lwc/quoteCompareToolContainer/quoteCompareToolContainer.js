import { LightningElement ,api, wire,track} from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { NavigationMixin } from 'lightning/navigation';
import { getRecord ,getFieldValue} from 'lightning/uiRecordApi';
import NAME_FIELD from '@salesforce/schema/SBQQ__Quote__c.Name';
import mytitle from '@salesforce/label/c.Compare_Campaign_Titel';
export default class QuoteCompareToolContainer extends NavigationMixin(LightningElement) {
    @api recordId;
    @api groupNumber;
    @track quoteNumber;
    @track noOfChildComponent =[1,2];

    currentPageReference = null;

    label = {
        mytitle
    };

    //To get the recordId from the Lightning Tab
    @wire(CurrentPageReference) 
    getStateParameters(currentPageReference) {
       if (currentPageReference) {
          this.recordId=currentPageReference.state.c__recordId;
       }
    }
    //Getting the QuoteNumber to display on the component
    @wire(getRecord, { recordId: '$recordId', fields: [NAME_FIELD] })
    record( { error, data }) {
        if( data ){
          this.quoteNumber=getFieldValue(data,NAME_FIELD);
          console.log("Hest");
          console.log('Quote Number: ' + this.quoteNumber);
          this.template.querySelector("c-quote-compare-default-tool").refreshWire();
        }
        else if( error ){
          console.error( "error: ", error );
        }

        
    }

    mygroupNumber(event){
        console.log("Event from child: " + JSON.stringify(event.detail));
        this.groupNumber = event.detail;
    }

    //Redircting to the Quote viewpage 
    navigateToRecordPage() {
        console.log(this.recordId);
        console.log(this.sfdcBaseURL = window.location.origin);
        this[NavigationMixin.Navigate]({
         type: 'standard__recordPage',
            attributes: {
                recordId:this.recordId,
                actionName: 'view'
            } 
        });
    }
}