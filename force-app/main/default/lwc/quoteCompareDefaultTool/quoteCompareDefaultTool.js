import { LightningElement,track,api,wire } from 'lwc';
import fetchValues from '@salesforce/apex/CampaignPriceApplicator.fetchValues';
import fetchGroupValues from '@salesforce/apex/CampaignPriceApplicator.fetchQuoteGroups';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
//import SUBSCRIPTION_FIELD from '@salesforce/schema/SBQQ__Quote__c.SBQQ__SubscriptionTerm__c';
//import STANDARDDISCOUNT_FIELD from '@salesforce/schema/SBQQ__Quote__c.ApplyStandardDiscount__c';
//import CAMPAIGNID_FIELD from '@salesforce/schema/SBQQ__Quote__c.Campaign_Price_Agreement__c';
//import CAMPAIGN_FIELD from '@salesforce/schema/SBQQ__Quote__c.CampaignName__c';
import standardDiscount from '@salesforce/label/c.Standard_Discount';
import subscriptionTerm from '@salesforce/label/c.Subscription_Term';
import chooseCampaign from '@salesforce/label/c.Choose_Campaign';
import selectSubscriptionTerm from '@salesforce/label/c.Select_Subscription_Term';
import selectCampaign from '@salesforce/label/c.Select_Campaign';
import changeTheSelection from '@salesforce/label/c.Change_the_selection';
import fieldName from '@salesforce/label/c.Field_Name';
import value from '@salesforce/label/c.Value';
import annualSubscriptionPrice from '@salesforce/label/c.AnnualSubscriptionPrice';
import monthlySubscriptionPrice from '@salesforce/label/c.MonthlySubscriptionPrice';
import oneTimePrice from '@salesforce/label/c.OneTimePrice';
import totalSubscriptionPrice from '@salesforce/label/c.TotalSubscriptionPrice';
import max_Subsidy_Without_Approval from '@salesforce/label/c.Max_Subsidy_Without_Approval';
import max_Subsidy_With_Approval from '@salesforce/label/c.Max_Subsidy_With_Approval';
import subTitle from '@salesforce/label/c.subTitle';
import { refreshApex } from '@salesforce/apex';

export default class QuoteCompareDefaultTool extends LightningElement {
    //List of Custom Labels used in the  component
    label = {
        standardDiscount,
        subscriptionTerm,
        chooseCampaign,
        selectSubscriptionTerm,
        selectCampaign,
        changeTheSelection,
        fieldName,
        value,
        annualSubscriptionPrice,
        monthlySubscriptionPrice,
        oneTimePrice,
        totalSubscriptionPrice,
        max_Subsidy_With_Approval,
        max_Subsidy_Without_Approval,
        subTitle
    };

    customStandardDiscount=false;
    showResultFlag=false;
    str;

    @api recordId;
    @api recordGroupId;
    @track wiredData;
    campaignId; 
    @track subscriptionTermValue;
    @track standardCheckbox;
    @track campaignValue;
    @track subScriptionTermOptions = [];
    @track campaignOptions = [];
    @track displayResult;
    @track campaignGroupName;
    @track groupName;
    @track groupNumber;
    @track displayColumns=[ {label:fieldName , fieldName:'label' ,type:'text' ,wrapText:true ,action:'left',hideDefaultActions :true }, 
                            {label:value , fieldName:'value', type:'currency' ,hideDefaultActions :true ,wrapText:true} ];
                           
                         


    @wire(fetchGroupValues, {recordId: '$recordId' })
    wireFetchGroupValues(myValue) {
        this.wiredData = myValue;
        const { data, error } = myValue;
        if( data ){
            console.log("Data: " +  JSON.stringify(data));

            
            if(data[0].groupRecord!='undefined'){
                this.recordGroupId = data[0].groupRecord;
                console.log("recordGroupId: " + this.recordGroupId);
            }

            if(data[0].groupName!='undefined'){
                this.groupName = data[0].groupName;
            }

            if(data[0].groupNumber!='undefined'){
                this.groupNumber = data[0].groupNumber;

                // custom event passing the groupNumber to quoteCompareToolContainer
                this.dispatchEvent(new CustomEvent('group', {
                    detail: this.groupNumber 
                 }));


            }
        
            if(data[0].campaignName!='undefined'){
                this.campaignGroupName = data[0].campaignName;
            } 

            if(data[0].campaignAgreementId!='undefined'){
                this.campaignId  = data[0].campaignAgreementId;
            }

            if(data[0].campaignName!='undefined'){
                this.campaignValue = data[0].campaignName;
                this.campaignOptions = [
                    { label: this.campaignValue, value: this.campaignValue }
                ];

               
            }

            if(data[0].subscriptionTerm!='undefined'){  
                this.subscriptionTermValue = data[0].subscriptionTerm;
                this.subScriptionTermOptions = [
                    { label: this.subscriptionTermValue, value: this.subscriptionTermValue }
                    ];
            }

            if(data[0].applyStandardDiscount!='undefined'){ 
                this.standardCheckbox = data[0].applyStandardDiscount;
            }            
            
            
            if(this.campaignId !== null || this.campaignId!= 'undefined'){            
                this.getCampaignValues();
              }

        }
        else if( error ){
              console.error( "error: ", error );
        }
        
    }

    @api
    refreshWire() {
        console.log("Refresh");
        return refreshApex(this.wiredData);
    }
    

    getCampaignValues(){
            this.displayResult=null;

            console.log("Get Campaign value: " + this.recordId, this.subscriptionTermValue, this.campaignId, this.standardCheckbox, this.groupNumber );
            //This Method will call the apext method CampaignPriceApplicator.fetchValues and return the values to be displyed
            fetchValues({ 
                recordId             : this.recordId,
                subscriptionTerm     : this.subscriptionTermValue,
                campaignId           : this.campaignId,
                standardDiscount     : this.standardCheckbox,
                groupNumber          : this.groupNumber
            }).then(result => {
                let returnValue =[];
                let x;
                if(Object.keys(result).length> 0 ) {
                    this.showResultFlag=true
                    Object.values(result).forEach(function(currentItem){ 
                    x= Object.entries(currentItem).map(( [k, v] ) => ({ [k]: v }));
                    })
                    Object.values(x).forEach(function(currentItem){
                        let element = {};
                        let L;
                        let V;
                        L=customLabel(Object.keys(currentItem).toString());
                        //L=Object.keys(currentItem).toString();
                        V=Object.values(currentItem).toString();
                        element={
                            value:V,
                            label:L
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
            //logic to show the translation and custom Label using below class
            function customLabel(str){
                if(str==='AnnualSubscriptionPrice'){
                    return annualSubscriptionPrice;
                }
                else if(str==='MonthlySubscriptionPrice'){
                    return monthlySubscriptionPrice;
                }
                else if(str==='OneTimePrice'){
                    return oneTimePrice;
                }
                else if(str==='TotalSubscriptionPrice'){
                    return totalSubscriptionPrice;
                }
                else if(str==='SubsidyAmountWithApproval'){
                    return max_Subsidy_With_Approval;
                }
                else if(str==='SubsidyAmountWithoutApproval'){
                    return max_Subsidy_Without_Approval;
                }
                else{
                    return str;
                }
            }
    }

}