({
	doInit : function(component, event, helper) {
		var varSobject = component.get("v.objSobject");
        var api = component.get("v.fieldapi");
		component.set("v.fieldvalue", varSobject[api]);
        component.set("v.customerName", varSobject['customerName']);
        //console.log('customername::::'+varSobject['customerName']);
		var csvStringResult='';
		
		var counter = 0;
		var apiNames = component.get("v.lstFieldApi");
		//console.log('apiNames;;;'+apiNames);
		var columnDivider = ';';
        var danishlocale = "da";
        var localestr = $A.get("$Locale.language");
        if(localestr.localeCompare(danishlocale) == 0){
        	columnDivider = ';';
        }else{
            columnDivider = ',';
        }
		//var columnDivider = ',';
		for(var sTempkey in apiNames) {
			var skey = apiNames[sTempkey] ; 
			//console.log('skey;;;'+skey); 
			// add , [comma] after every String value,. [except first]
			if(counter > 0){ 
				csvStringResult += columnDivider; 
			}   
			csvStringResult += varSobject[skey]; 
			//console.log('csvStringResult;;;'+csvStringResult);
			counter++;
		}
		component.set("v.csvStringResult", csvStringResult);
	},
	
	navigateToRecord : function(component, event, helper) {
        var device = $A.get("$Browser.formFactor");
        var customerNamestr = component.get("v.customerName");
        //console.log('customerNamestr in navigate:::'+customerNamestr);
        customerNamestr = encodeURI(customerNamestr);
        //console.log('customerNamestr in navigate after:::'+customerNamestr);
        console.log('----device::'+device);
        if(device != 'DESKTOP'){
            console.log('in mobile');
            var url='/one/one.app#/alohaRedirect/apex/FAS_TroubleTicketDetailsViewPage?fasId='+component.get("v.fieldvalue")+"&customerName="+customerNamestr+"&requestType="+component.get("v.requestType");
            console.log('url in phone::'+url);
            if(typeof sforce != 'undefined'){
                console.log(' ----sforce is available');
                sforce.one.navigateToURL(url);
            }else{
                console.log('sforce is not available');
                window.open(component.get("v.redirectURL")+"/apex/FAS_TroubleTicketDetailsViewPage?fasId="+component.get("v.fieldvalue")+"&customerName="+customerNamestr+"&requestType="+component.get("v.requestType"));
            }
            
            /*var navEvent = $A.get("e.force:navigateToURL");
            
            navEvent.setParams({
                "url": component.get("v.redirectURL")+"/apex/FAS_TroubleTicketDetailsViewPage?fasId="+component.get("v.fieldvalue")+"&customerName="+customerNamestr+"&requestType="+component.get("v.requestType")
            });
            navEvent.fire(); 
            */
        }
        else{
            console.log('--------entered desktop');
            window.open(component.get("v.redirectURL")+"/apex/FAS_TroubleTicketDetailsViewPage?fasId="+component.get("v.fieldvalue")+"&customerName="+customerNamestr+"&requestType="+component.get("v.requestType"));
        }
	}
})