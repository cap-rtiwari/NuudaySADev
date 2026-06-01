import { LightningElement, api } from 'lwc';
 
export default class ChildClickToCall extends LightningElement {

    @api phone;
    @api customid;
    @api conid;
    @api Name;
    params;
    
    connectedCallback(){
        var jsonParam={
     
            
            interactionAttributes: {
               // whoid: this.conid
            },
            interactionType: 'call',
            associations: [
                
                {
                    Id: this.conid,
                    Name: `${this.Name}`,
                    attributes: {
                        type: 'Contact'
                    }
                }
            ]
            };
       this.params=JSON.stringify(jsonParam);

       console.log(this.params);
    }  
    
}