import { LightningElement,track,wire,api } from 'lwc';
import generateCongaDocument from '@salesforce/apex/GenerateCongaDocumentCtrl.generateCongaDocument'; 
import { subscribe, unsubscribe, onError, setDebugFlag, isEmpEnabled }  from 'lightning/empApi';
import { NavigationMixin } from 'lightning/navigation';
import { FlowNavigationFinishEvent,FlowNavigationNextEvent } from 'lightning/flowSupport';
import { CloseActionScreenEvent } from 'lightning/actions';
import contractExtensionDocumentComplete from '@salesforce/label/c.contractExtensionDocumentComplete';
import contractExtensionDocPreview from '@salesforce/label/c.contractExtensionDocPreview';
import SendWithDocusign from '@salesforce/label/c.SendWithDocusign';
import contractGenerationInProgress from '@salesforce/label/c.contractGenerationInProgress';
import Preview from '@salesforce/label/c.Preview';
import Exit from '@salesforce/label/c.Exit'; 
import quoteDocumentGenerationComplete from '@salesforce/label/c.quoteDocumentGenerationComplete'; 
import congaDocumentGenerationCounter from '@salesforce/label/c.congaDocumentGenerationCounter';
import next from '@salesforce/label/c.Next_button';


export default class GenerateCongaDocument extends NavigationMixin(LightningElement) {
    @api recordId;
    @api docLanguage;
    @api noDocusign = false;
    @api documentStandard;
    @api stopSpinner = false;
    @api additionalDocs;
    @api msDocument = false;
    contractrecid;
    subscription = {};
    fileId;
    @api channelName = '/event/Conga_Document_Status__e';
    startURL;
    downloadUrl;
    isContractRecord = false;
    progress = 0;
    isProgressing = false;
    redirectVFPageURL;
    @api error;
    @api stacktrace;
    @api errorExists = false;

    availableActions = [];

    label = {
        contractExtensionDocumentComplete,
        contractExtensionDocPreview,
        SendWithDocusign,
        contractGenerationInProgress,
        Preview,
        Exit,
        quoteDocumentGenerationComplete,
        congaDocumentGenerationCounter,
        next
    };

    // Initializes the component
    connectedCallback() {  
        if(this.recordId.substring(0, 3) === '800'){
            this.isContractRecord = true;
        }     
        // Register error listener     
        this.registerErrorListener();
        this.handleSubscribe();
        this.startProgressBar();
        generateCongaDocument({ recordId: this.recordId, docLanguage: this.docLanguage, documentStandard: this.documentStandard, additionalDocs: this.additionalDocs, msDocument: this.msDocument })
        .then(result => {
                if(result!=null){
                    console.log('Success!');
                }
        })
        .catch(error => {
            console.log('ERROR: ', error);
            this.error = error.body.message;
            this.stacktrace = error.body.stackTrace;
            this.errorExists = true;
            this.closeAction();
        });
    }

    handleGoNext(){
         // check if NEXT is allowed on this screen
         console.log("Next");
         // navigate to the next screen
         const navigateNextEvent = new FlowNavigationNextEvent();
         this.dispatchEvent(navigateNextEvent);
        
    }

    updateProgress() {
        this.progress =
            this.progress === 100 ? this.resetProgress() : this.progress + 10;
    }

    resetProgress() {
        this.progress = 0;
        clearInterval(this._interval);
    }

    disconnectedCallback() {
        clearInterval(this._interval);
    }
    // Dummy progress bar to show progress of the document being generated.
    startProgressBar() {
        if (this.isProgressing) {
            // stop
            this.isProgressing = false;
            if (!this.progress) {
                this.progress = 0;
            }
            clearInterval(this._interval);
        } else {
            // start
            this.isProgressing = true;
            this._interval = setInterval(this.updateProgress.bind(this), congaDocumentGenerationCounter);
        }
    }

    // Handles subscribe button click
    handleSubscribe() {
        // Invoke subscribe method of empApi. Pass reference to messageCallback
        subscribe(this.channelName, -1, this.messageCallback).then(response => {
            // Response contains the subscription information on subscribe call
            console.log('Subscription request sent to: ', JSON.stringify(response.channel));
            this.subscription = response;
            this.stopSpinner = false;
            this.handleNotification(response);
        });
    }

    // Callback invoked whenever a new event message is received
    messageCallback = (response) =>{
            
        var obj = JSON.parse(JSON.stringify(response));
        console.log(obj);
        //window.location.href.includes(obj.data.payload.Record_id__c)
        //this.stopSpinner = true;
        this.handleNotification(response);
    };
   
    registerErrorListener() {
        // Invoke onError empApi method
        onError(error => {
            console.log('Received error from server: ', JSON.stringify(error));
            // Error contains the server-side error
        });
    }

    handleNotification(response){
        if(response.hasOwnProperty('data') && response.data.payload.Record_id__c === this.recordId){
            this.stopSpinner = true;
            this.fileId = response.data.payload.File_Id__c;
            this.redirectVFPageURL = '/apex/RedirectToDocuSignNewTabPage?id='+this.recordId+'&fileId='+this.fileId;
        }
    }

    callDocusign(){
        // navigate to the next screen
        const navigateNextEvent = new FlowNavigationNextEvent();
        this.dispatchEvent(navigateNextEvent);
    }

    previewDoc(){
        let downloadUrl = 'https://'+location.host+'/lightning/r/ContentDocument/'+this.fileId + '/view';
        window.open(downloadUrl);
      
    }

    closeAction(){
        this.dispatchEvent(new CloseActionScreenEvent());
    }

}