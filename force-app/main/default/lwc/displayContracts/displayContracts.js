import { LightningElement, api ,track} from 'lwc';
import STATUS_LABEL from '@salesforce/label/c.Status';
import DRAFT_LABEL from '@salesforce/label/c.StatusDraft';
import AUTO_EXPIRED_LABEL from '@salesforce/label/c.StatusAutoExpired';
import ACTIVE_LABEL from '@salesforce/label/c.StatusActive';
import CONTRACT_NAME from '@salesforce/label/c.ContractName';
import CONTRACT_NUMBER from '@salesforce/label/c.ContractNumber';
import CONTRACT_START_DATE from '@salesforce/label/c.ContractStartDate';
import CONTRACT_END_DATE from '@salesforce/label/c.ContractEndDate';
import CONTRACT_TOTAL_VALUE from '@salesforce/label/c.ContractTotalValue';
import CONTRACT_EXPIRE_AFTER_END_DATE from '@salesforce/label/c.ContractExpireAfterEndDate';


export default class DisplayContracts extends LightningElement {
    
    cols = [
        {label : CONTRACT_NAME, fieldName : "Name", type : "text"},
        {label : CONTRACT_NUMBER, fieldName : "ContractNumber", type : "text"},
        {label : STATUS_LABEL, fieldName : "Status", type : "text"},
        {label : CONTRACT_START_DATE, fieldName : "StartDate", type : "date"},
        {label : CONTRACT_END_DATE, fieldName : "EndDate", type : "date"},
        {label : CONTRACT_TOTAL_VALUE, fieldName : "Total_Contract_Value__c", type : "number",
            cellAttributes: {
                alignment: 'center'
            },
        },
        {label : CONTRACT_EXPIRE_AFTER_END_DATE, fieldName : "Expire_after_Contract_End_Date__c", type : "boolean", 
            cellAttributes: {
                alignment: 'center'
            },
        }
    ];
    columns = this.cols;
    @api contractList = [];
    @track displayResult=[];
    @track dataResult;
    @api selectedContractRecord;
    

    handleRowSelection(event) {
        this.selectedContractRecord = event.detail.selectedRows;
    }

    connectedCallback() {
        this.selectedContractRecord = null;
        this.displayResult=null;
        let tempValueArrayObj=[];
        let varArray=[];
        console.log('Flow Contract List ',this.contractList);
        Object.values(this.contractList).forEach(function(currentItem){
            let tempValue ;
 
            tempValue =Object.assign({},Object.entries(currentItem));
            tempValueArrayObj.push(tempValue);
            })
            varArray=tempValueArrayObj.map(function(currentValue, index, arr){
                var returnValue=[];
                Object.values(currentValue).forEach(function(currentItem){
                    var element=[];
                    let L;
                    let V;
                    L=Object.values(currentItem)[0];
                    V=Object.values(currentItem)[1];
                    if(L=='Status'){
                        if(V=='Draft'){
                            element[0]='Status';
                            element[1]=DRAFT_LABEL;
                        }
                        else if(V=='Auto Expired'){
                            element[0]='Status';
                            element[1] = AUTO_EXPIRED_LABEL;
                        }
                        else if(V=='Active'){
                            element[0]='Status';
                            element[1] = ACTIVE_LABEL;
                        }  
                        
                    }
                    else{
                        element=currentItem;
                    }
                    returnValue.push(element);
                })
                return ({}, Object.fromEntries(returnValue));
            })


    this.displayResult=(varArray);     
    console.log('Display Contract List :',this.displayResult);
       
    }
}