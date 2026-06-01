import { LightningElement , track, api } from 'lwc';
import fetchCampaignList from '@salesforce/apex/CampaignPriceApplicator.fetchCampaignList';
import fetchValues from '@salesforce/apex/CampaignPriceApplicator.fetchValues';
import { getRecord } from 'lightning/uiRecordApi';
import subTitle from '@salesforce/label/c.subTitle';

export default class QuoteCompareTool extends LightningElement {
    @track subscriptionTermValue;
    @track availableCampaignList;
    @track displayResult;// need to be commented
    customStandardDiscount=false

    showStandardDiscountFlag=false;
    showCampaignFlag=false;
    showResultFlag=false;
    rowOffset = 0;

    label = {
        subTitle
    };

    @api group;

    @api recordId;
    @track displayColumns=[ {label:'Field Name' , fieldName:'label' ,type:'text' ,wrapText:false ,action:'left' }, 
                            {label:'Value' , fieldName:'value', type:'currency' ,wrapText:false ,action:'left'} ];


    handleSubscriptionTermChange(event) {

        console.log("Group Number: " + this.group);

        this.availableCampaignList=null;
        this.subscriptionTermValue=event.detail.value;
        if((this.subscriptionTermValue !== null || this.subscriptionTermValue !== undefined)&& this.subscriptionTermValue.length >0){
            this.showStandardDiscountFlag=true;
            this.showCampaignFlag=true;
            fetchCampaignList({ 
                recordId : this.recordId,
                subscriptionTerm     : this.subscriptionTermValue,
            }).then(result => {
                if(Object.keys(result).length> 0 /* || result !== null || result !== undefined */) {
                    let returnValue =[];
                    Object.values(result).forEach(function(currentItem){
                        var element = {};
                        var Label=currentItem.Name;
                        var Value=currentItem.Id;
                        element={
                            value:Value,
                            label:Label
                        }
                        returnValue.push(element);
                    });
                    this.availableCampaignList=({},returnValue); 
                    console.log(this.availableCampaignList);                  
                }
                else {
                    //Update thCe logic for no Campaign
                }
            })
            .catch(error => {
                console.error('Error:', error);
            })
            .finally( ()=>{
                //this.isLoading = false;
            });
        }
        else{
            this.showCampaignFlag=false;
            this.showCustomStandardDiscountFlag=false;
        }
    }
    handleInputChange(event){

        console.log("handleInputChange");
        let value;
        if(event.target.type === 'checkbox' || event.target.type === 'checkbox-button' || event.target.type === 'toggle'){
            value = event.target.checked;
        }else{
            value = event.target.value;
        }
        if(event.target.dataset.id === 'standardDiscount'){
            this.customStandardDiscount = value;  
        }else if(event.target.dataset.id === 'promotionCampaign'){
            this.customCampaignId=value;
        }
        console.log(value);
        console.log("Parametres: " + this.recordId + ":" + this.subscriptionTermValue + ":" + ":" + this.customCampaignId + ":" + this.customStandardDiscount + ":" + this.groupNumber);

        if(this.customCampaignId !== null  || this.customStandardDiscount !== false){
            fetchValues({ 
                recordId             : this.recordId,
                subscriptionTerm     : this.subscriptionTermValue,
                campaignId           : this.customCampaignId,
                standardDiscount     : this.customStandardDiscount,
                groupNumber          : this.group
            }).then(result => {
                let returnValue =[];
                let x;
                if(Object.keys(result).length> 0 /* || result !== null || result !== undefined */) {
                    this.showResultFlag=true
                    Object.values(result).forEach(function(currentItem){ 
                    x= Object.entries(currentItem).map(( [k, v] ) => ({ [k]: v }));
                    })
                    Object.values(x).forEach(function(currentItem){
                        let element = {};
                        let Label=Object.keys(currentItem).toString();
                        let Value=Object.values(currentItem).toString();
                        element={
                            value:Value,
                            label:Label
                        }
                        returnValue.push(element);
                    });
                    this.displayResult=({},returnValue);
                    console.log(this.displayResult); 
                }
               })
               .catch(error => {
                   console.error('Error:', error);
               })
               .finally( ()=>{
                   //this.isLoading = false;
               });
            }

    }
    get subScriptionTermOptions() {
        return [
            { label: '0', value: '0' },
            { label: '12', value:'12' },
            { label: '24', value:'24' },
            { label: '36', value:'36' },
        ];
    }
    get campaignOptions() {
        return  this.availableCampaignList;
    }


}