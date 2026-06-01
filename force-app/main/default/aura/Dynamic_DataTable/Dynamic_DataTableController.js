({
    //Method initialises the table data and toggles the its visibility
	init : function(component, event, helper) {
        helper.showSpinner(component);
        console.log('---in init:'+component.get("v.hierarchy")+'\n::'+component.get("v.kisNumber")+'\n::'+component.get("v.motherKisNumber"));
        helper.loadSobjects(component,event);  
        
	},
    //Method to download the csv data. 
    downloadCsv : function(component,event,helper){
    	var recordIdsStr='';
		var stockData ;
        if(component.get("{!v.hierarchy}")=='true'){
        	stockData= component.get("v.ttWrapperListWithHierarchy");
        }else{
            stockData= component.get("v.ttWrapperList");
        }
		var labels = component.get("v.lstFieldLabel");
		var apiNames = component.get("v.lstFieldApi");
		
		console.log('stockData:::'+stockData+'\nlabels:::'+labels+'\napiNames:::'+apiNames);
		  
		var csv = helper.convertArrayOfObjectsToCSV(component,stockData,labels,apiNames);   
		if (csv == null){return;} 
		
        //console.log('---------csv:;:'+csv);
        var data = encodeURIComponent($A.get("$Label.c.FAS_Internal_Use_Only")+ '\n\n'+csv);//'Customer%20name%2CCreated%20Date%2CTrouble%20ticket%20Id%2CLID%2CProgress%2CProduct';

        // Internet Explorer 6-11
        var isIE = /*@cc_on!@*/false || !!document.documentMode;
        
        // Edge 20+
        var isEdge = !isIE && !!window.StyleMedia;
        
        // Chrome 1+
        var isChrome = !!window.chrome && !!window.chrome.webstore;
        console.log('isIE:::'+isIE+'\nisEdge:::'+isEdge+'\nisChrome::::'+isChrome);
        if(isChrome){
            download('data:text/csv;charset=utf-8,%EF%BB%BF'+data, "FASO Export Data.csv", "text/csv");
        }else if(isIE){
            download('data:text/csv;charset=utf-8,'+data, "FASO Export Data.csv", "text/csv");
        }else{
            download('data:text/csv;charset=utf-8,'+data, "FASO Export Data.csv", "text/csv");
        }
        
        
        //download('data:text/csv;charset=utf-8,%EF%BB%BF,'+data, "FASO Export Data.csv", "text/csv");

        //download("data:text/csv;charset=utf-8,%EF%BB%BF" + encodeURI($A.get("$Label.c.FAS_Internal_Use_Only")+ '\n\n'+csv), "FASO Export Data.csv", "text/csv");

	},
    //Method called on toggling the toggler
    checkBoxToggled:function(cmp,event,helper){
        console.log('------');
        //Resetting message
        cmp.set("v.Message","");
        console.log('------cmp.get("v.Message"):'+cmp.get("v.Message"));
        console.log('cmp.get("{!v.hierarchy}"):::'+cmp.get("{!v.hierarchy}"));
        //Toggling the checkbox and setting message accordingly
        if(cmp.get("{!v.hierarchy}")=='true'){
            helper.accountUpdateHelper(cmp,'false');
            if(cmp.get("v.Message") ==''){
                cmp.set("{!v.hierarchy}","false");
                console.log('setting false');
                //Hiding table with hierarchy data when toggle is deactivated
               	var tableWithHierarchyHolder = cmp.find('tableWithHierarchyHolder');
                console.log('tableWithHierarchyHolder::::'+tableWithHierarchyHolder);
            	$A.util.addClass(tableWithHierarchyHolder, 'slds-hide');
                console.log('added class');
                //Showing table without hierarchy data when toggle is deactivated
                var tableHolder = cmp.find('tableHolder');
            	$A.util.removeClass(tableHolder, 'slds-hide');
                console.log('removed class');
               // $A.get('e.force:refreshView').fire();
                //console.log('Force refresh');
                console.log('tableHolder::::'+tableHolder);
            }
        }
        else{
            helper.accountUpdateHelper(cmp,'true');
            if(cmp.get("v.Message") ==''){
                cmp.set("{!v.hierarchy}","true");
                console.log('setting true');
                //Hiding table without hierarchy data when toggle is activated
                var tableHolder = cmp.find('tableHolder');
            	$A.util.addClass(tableHolder, 'slds-hide');
                //Showing table with hierarchy data when toggle is activated
                var tableWithHierarchyHolder = cmp.find('tableWithHierarchyHolder');
            	$A.util.removeClass(tableWithHierarchyHolder, 'slds-hide');
                //$A.get('e.force:refreshView').fire();
                //console.log('Force refresh');
                
            }
        }
    },
    toggleTitleOfExportButton : function(component,event) {
        console.log('toggled.......');
        var toggleText = component.find("tooltip");
        $A.util.toggleClass(toggleText, "toggleExportDisplay");
   }
})