/* eslint-disable no-console */
import { LightningElement, api, wire,track} from 'lwc';
import { CurrentPageReference } from 'lightning/navigation'
import getTermOverview from '@salesforce/apex/Full_TermOverview.getTermOverviewData';
import Non_Standard_Terms from '@salesforce/label/c.Non_Standard_Terms';
import Term_Information from '@salesforce/label/c.Term_Information';
import Information from '@salesforce/label/c.Information';
import Pricing_Information from '@salesforce/label/c.Pricing_Information';
import Pricing_Terms from '@salesforce/label/c.Pricing_Terms';
import Finans_Information from '@salesforce/label/c.Finans_Information';
import Finans_Terms from '@salesforce/label/c.Finans_Terms';
import Customer_First_Information from '@salesforce/label/c.Customer_First_Information';
import Customer_First_Approvals from '@salesforce/label/c.Customer_First_Approvals';


export default class Full_TermOverview extends LightningElement {

@api NameId;
@api objectApiName;
@api objectInfo;
@track termsInfo= [];
@track pricingInfo= [];
@track financeInfo= [];
@track customerFirstInfo= [];
@track activeBoolean= [];
@track customerFirstInfoString= [];
@track InformationSection = true;
@track pricingSection = true;
@track finansSection = true;
@track customerfirstSection = true;
@track productGroupName;
@track AccName;

label = {
    Non_Standard_Terms,
    Term_Information,
    Information,
    Finans_Information,
    Finans_Terms,
    Pricing_Information,
    Pricing_Terms,
    Customer_First_Information,
    Customer_First_Approvals,
};



// Values
@wire(getTermOverview,{ nonStandardName: '$NameId'}) 
wiredCustomFirst({error, data}) {
    if(data) {

        if(Object.keys(data.termsInfo).length > 0){
            for(var key in  data.termsInfo){
                if(key === 'Other Non Standard Term'){
                    this.customerFirstInfoString.push({value: data.termsInfo[key], key:key});
                } else{
                    this.termsInfo.push({value: data.termsInfo[key], key:key}); 
                }
                if(key === 'Product Group'){
                    this.productGroupName = data.termsInfo[key];
                } 
            }
        }else{
            this.InformationSection = false;
        }


        if(Object.keys(data.pricingInfo).length > 0){
            for(var key in  data.pricingInfo){
                this.pricingInfo.push({value: data.pricingInfo[key], key:key}); 
            } 
        } else{
            this.pricingSection = false;
        }

        if(Object.keys(data.financeInfo).length > 0){
            for(var key in  data.financeInfo){
                this.financeInfo.push({value: data.financeInfo[key], key:key}); 
            } 
        } else {
            this.finansSection = false;
        }
        if(Object.keys(data.customerFirstInfo).length > 0){
            for(var key in  data.customerFirstInfo){
                this.customerFirstInfo.push({value: data.customerFirstInfo[key], key:key}); 
            } 
        } else {
            this.customerfirstSection = false;
        }
        for(var key in  data.isActive){
            this.activeBoolean.push({value: data.isActive[key], key:key}); 
        } 
        this.AccName = data.accountName;
    }
    else if(error) {
        this.error = error;
    }
}

get productGroup(){
    return this.productGroupName;
}

get AccountName(){
    return this.AccName;
}   

}