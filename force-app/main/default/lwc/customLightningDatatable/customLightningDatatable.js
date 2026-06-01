import LightningDatatable from 'lightning/datatable';
import childClickToCall from './childClickToCall.html';
import emailColumn from './emailColumn.html';

export default class CustomLightningDatatable extends LightningDatatable {
    
    static customTypes = {
        childClickToCall: {
            template: childClickToCall,
            typeAttributes: ['customid','phone','conid']
        },
        emailColumn: {
            template: emailColumn,
            typeAttributes: ['emailAddress', 'contactId']
        }
    }
}