({
	LoadColumns : function(cmp) {
        //Colum definitions
		cmp.set('v.columns', [
               {label: $A.get("$Label.c.OnlineOrder_DeliveryDate"), fieldName: 'deliveryDate', type: 'date', sortable: true},
               {label: $A.get("$Label.c.OnlineOrder_ProductType"), fieldName: 'productType', type: 'text', sortable: true},
               {label: $A.get("$Label.c.OnlineOrder_ProductName"), fieldName: 'productName', type: 'text', sortable: true},
               {label: $A.get("$Label.c.OnlineOrder_SubscriptionName"), fieldName: 'subscriptionName', type: 'text', sortable: true},
               {label: $A.get("$Label.c.OnlineOrder_Subsidy"), fieldName: 'discount', type: 'currency', sortable: true,typeAttributes: { currencyCode: 'DKK'}},
               {label: $A.get("$Label.c.OnlineOrder_ListPrice"), fieldName: 'listPrice', type: 'currency', sortable: true},
               {label: $A.get("$Label.c.OnlineOrder_Voucher"), fieldName: 'voucher', type: 'text', sortable: true},
               {label: $A.get("$Label.c.OnlineOrder_VoucherAmount"), fieldName: 'voucherAmount', type: 'currency', sortable: true},
               {label: $A.get("$Label.c.OnlineOrder_PhoneNumber"), fieldName: 'phoneNumber', type: 'text', sortable: true}   
            ]);
		
	},
    sortData: function (cmp, fieldName, sortDirection) {
        var data = cmp.get("v.data");
        var reverse = sortDirection !== 'asc';
        //sorts the rows based on the column header that's clicked
        data.sort(this.sortBy(fieldName, reverse))
        cmp.set("v.data", data);
    },
    sortBy: function (field, reverse, primer) {
        var key = primer ?
            function(x) {return primer(x[field])} :
            function(x) {return x[field]};
        //checks if the two rows should switch places
        reverse = !reverse ? 1 : -1;
        return function (a, b) {
            return a = key(a), b = key(b), reverse * ((a > b) - (b > a));
        }
    },
    //Client-side function to call APEX controloller to make API callout and get JSON response
    fetchRecords : function (cmp) {
        console.log('---accountRecordId:'+cmp.get("v.accountRecordId"));
        // create a one-time use instance of the makeAPICall action
        var action = cmp.get("c.makeAPICall");
        if(cmp.get("v.CVR") != undefined && cmp.get("v.CVR")!=''){
            action.setParams({"CVR" : cmp.get("v.CVR")});
        }
        else{
            action.setParams({"accountId" : cmp.get("v.accountRecordId")});
        }
        
        
        // Create a callback that is executed after
        // the server-side action returns
        action.setCallback(this, function(response){
        	var state = response.getState();
            var lenght = response.getReturnValue().length;
            console.log('Lenght ' + lenght);
            //console.log('lenght ' + lenght);
            if (cmp.isValid() & state === "SUCCESS" & lenght > 0){
                console.log('res---->' + response.getReturnValue());
                var result = response.getReturnValue();
                console.log('resAsJSON---->' + result);   
                cmp.set("v.data", result);
                //stop spinner
                cmp.set("v.IsSpinner",false);
            } else if (state === "ERROR") {
                //stop spinner
                cmp.set("v.IsSpinner",false);
                //show error message
                cmp.set("v.IsErrorMessage",true);
                cmp.set("v.Message", $A.get("$Label.c.OnlineOrder_ErrorMessage"));
            } else if (state === "SUCCESS" & lenght === 0) {
                //stop spinner
                cmp.set("v.IsSpinner",false);
                //show error message
                cmp.set("v.IsErrorMessage",true);
                cmp.set("v.Message", $A.get("$Label.c.OnlineOrder_NoOrders"));
            }
        });
        // $A.enqueueAction adds the server-side action to the queue.
        $A.enqueueAction(action);
        
    },
 
})