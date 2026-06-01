/**
 * @Description        : This component is originally created to control navigation behavior of the "Submit to TDC" flow.
 *                       Further development is needed to make it more generic and reusable for other use cases.
 * @Author             : Marco Parisi
 * @Group              : Sales Optimization
 * @Last Modified By   : Marco Parisi
 * @Last Modified On   : 30.4.2026 13.55.14
 * @Modification Log   : 
**/

import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

export default class NavigateToRecord extends NavigationMixin(LightningElement) {

    @api listViewName;

    connectedCallback() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Lead',
                actionName: 'list'
            },
            state: {
                filterName: this.listViewName
            }   
        });
    }

}