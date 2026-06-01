import { LightningElement, api, track } from 'lwc';
import { FlowNavigationNextEvent,FlowNavigationBackEvent } from 'lightning/flowSupport';
import Next from '@salesforce/label/c.Next';
import Previous from '@salesforce/label/c.Previous';
import numberOfLinesAcceptedLabel from '@salesforce/label/c.Error_message_number_of_lines_accepted'

export default class RichTextArea extends LightningElement {
    @api fieldValue =" ";
    @api fieldLabel;
    @api required; 
    @api fieldLength;
    @api visibleLines;
    @api numberOfLinesAccepted;
    @api recordId;
    @api validity;
    @api error;
    label={
        Next,
        Previous,
        numberOfLinesAcceptedLabel
    };
    

    allowedFormats = [
        'font',
        'size',
        'bold',
        'italic',
        'underline',
        'strike',
        'list',
        'indent',
        'align',
        'link',
        'image',
        'clean',
        'table',
        'header',
        'color',
        'background',
        'code',
        'code-block',
        'script',
        'blockquote',
        'direction',
    ];

    connectedCallback() {
        this.validity=true;
        document.documentElement.style.setProperty('--rta-visiblelines', (this.visibleLines * 2) + 'em');
    }
    handleNext(event){
        const nextNavigationEvent = new FlowNavigationNextEvent();       
        this.dispatchEvent(nextNavigationEvent);
    }

    handlePrevious( event ) {
       
        const nextNavigationEvent = new FlowNavigationBackEvent();       
        this.dispatchEvent(nextNavigationEvent);

    }

    handleChange(event) {
        //if(true){
        if(((event.target.value.split('</p><p>').length > this.numberOfLinesAccepted))){
            this.validity=false;
            this.error=true;
            //var noOfLines=document.querySelector('textarea').value.split("\n").length;
            this.errorMessage = numberOfLinesAcceptedLabel+this.numberOfLinesAccepted;
            //this.errorMessage= event.target.value.split('</p><p>').length;
        }
       else{
        this.validity = true;
        this.fieldValue = event.target.value;
        this.error=false;
       }
    }
}