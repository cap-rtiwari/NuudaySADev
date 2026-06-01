import { LightningElement, api,track } from 'lwc';
import { subscribe, unsubscribe, onError, setDebugFlag, isEmpEnabled }  from 'lightning/empApi';

export default class AutoRefreshPage extends LightningElement {
    
    subscription = {};
    @api channelName = '/event/AutoRefreshPage__e';

    // Initializes the component
    connectedCallback() {       
        // Register error listener     
        this.registerErrorListener();
        this.handleSubscribe();
    }

    // Handles subscribe button click
    handleSubscribe() {
        // Callback invoked whenever a new event message is received
        const messageCallback = function(response) {
            
            var obj = JSON.parse(JSON.stringify(response));
            if(window.location.href.includes(obj.data.payload.ACM_Record_Id__c)){
                window.location.href = '/'+obj.data.payload.ACM_Record_Id__c;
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
}