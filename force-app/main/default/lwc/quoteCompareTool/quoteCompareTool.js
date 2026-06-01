import { LightningElement , track, api } from 'lwc';
import fetchCampaignList from '@salesforce/apex/CampaignPriceApplicator.fetchCampaignList';
import fetchValues from '@salesforce/apex/CampaignPriceApplicator.fetchValues';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import standardDiscount from '@salesforce/label/c.Standard_Discount';
import subscriptionTerm from '@salesforce/label/c.Subscription_Term';
import chooseCampaign from '@salesforce/label/c.Choose_Campaign';
import selectSubscriptionTerm from '@salesforce/label/c.Select_Subscription_Term';
import selectCampaign from '@salesforce/label/c.Select_Campaign';
import changeTheSelection from '@salesforce/label/c.Change_the_selection';
import noCampaignAvailableForThisSelection from '@salesforce/label/c.No_Campaign_available_for_this_selection';
import fieldName from '@salesforce/label/c.Field_Name';
import value from '@salesforce/label/c.Value';
import annualSubscriptionPrice from '@salesforce/label/c.AnnualSubscriptionPrice';
import monthlySubscriptionPrice from '@salesforce/label/c.MonthlySubscriptionPrice';
import oneTimePrice from '@salesforce/label/c.OneTimePrice';
import totalSubscriptionPrice from '@salesforce/label/c.TotalSubscriptionPrice';
import max_Subsidy_Without_Approval from '@salesforce/label/c.Max_Subsidy_Without_Approval';
import max_Subsidy_With_Approval from '@salesforce/label/c.Max_Subsidy_With_Approval';
import QuoteCampaignNoBinding from '@salesforce/label/c.QuoteCampaignNoBinding';
import subTitle from '@salesforce/label/c.subTitle';


export default class QuoteCompareTool extends LightningElement {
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
        QuoteCampaignNoBinding,
        subTitle
    };

    @track subscriptionTermValue;
    @track availableCampaignList;
    @track displayResult;
    @track campaignValue;
    customStandardDiscount=false
    showStandardDiscountFlag=false;
    showCampaignFlag=false;
    showResultFlag=false;
    disableStandardDiscount=false;
    standardDiscountChecked;
    str;

    @api group;

    @api recordId;
    @track displayColumns=[ {label:fieldName , fieldName:'label' ,type:'text' ,wrapText:true ,action:'left',hideDefaultActions :true }, 
                            {label:value , fieldName:'value', type:'currency' ,hideDefaultActions :true ,wrapText:true} ];
    handleSubscriptionTermChange(event) {

        console.log("handleSubscriptionTermChange");
        console.log("Group Number: " + this.group);
        this.availableCampaignList=null;
        this.displayResult=null;
        this.subscriptionTermValue=event.detail.value;
        if((this.subscriptionTermValue !== null || this.subscriptionTermValue !== undefined)&& this.subscriptionTermValue.length >0){
            this.showStandardDiscountFlag=true;
            this.showCampaignFlag=true;
            //This will retrive the list of campaign list available for the selected Term
            fetchCampaignList({ 
                recordId : this.recordId,
                subscriptionTerm     : this.subscriptionTermValue,
            }).then(result => {
                if(Object.keys(result).length> 0 ) {
                    let returnValue =[];
                    Object.values(result).forEach(function(currentItem){
                        var element = {};
                        var Value=currentItem.Id;
                        var Label=currentItem.Name;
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
                        const event = new ShowToastEvent({
                            title: changeTheSelection,
                            message:noCampaignAvailableForThisSelection,
                            variant:'info',
                            mode:'pester'
                        });
                        this.dispatchEvent(event);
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
        let value;
        if(event.target.type === 'checkbox' || event.target.type === 'checkbox-button' || event.target.type === 'toggle'){
            value = event.target.checked;
        }else{
            value = event.target.value;
        }
        if(event.target.dataset.id === 'standardDiscount'){
            this.customStandardDiscount = value; 
            this.displayResult=null; 
        }else if(event.target.dataset.id === 'promotionCampaign'){
            this.campaignValue = event.target.options.find(opt => opt.value === event.detail.value).label;
            if(this.campaignValue.includes(QuoteCampaignNoBinding)){
                this.disableStandardDiscount=true;
                this.standardDiscountChecked = false;
                this.customStandardDiscount = false;
            }
            this.customCampaignId=value;
            this.displayResult=null;
        }
        if(this.customCampaignId !== null  || this.customStandardDiscount !== false){
            //This Method will call the apext method CampaignPriceApplicator.fetchValues and return the values to be displyed
            fetchValues({ 
                recordId             : this.recordId,
                subscriptionTerm     : this.subscriptionTermValue,
                campaignId           : this.customCampaignId,
                standardDiscount     : this.customStandardDiscount,
                groupNumber          : this.group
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
               .finally( ()=>{
                   //this.isLoading = false;
               });
            }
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
    // List of Subscripion Term
    get subScriptionTermOptions() {
        return [
            { label: '12', value:'12' },
            { label: '24', value:'24' },
            { label: '36', value:'36' },
        ];
    }
     // List of Cmpaign List
    get campaignOptions() {
        //console.log("Campaignes: " + JSON.stringify(this.availableCampaignList));
        return  this.availableCampaignList;
    }

}