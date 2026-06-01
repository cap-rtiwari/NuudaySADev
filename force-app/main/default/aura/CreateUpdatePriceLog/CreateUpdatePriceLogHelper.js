({
    fetchListOfRecordTypes : function(component, param){
        //call aura method from LEXBase:
        component.find("lexbase").callServer(component, "c.fetchRecordTypeValues", param, this.fetchListOfRecordTypesSuccess);
    },
    getSessionHelper : function(component, returnValue){
        console.log('returnValue' + returnValue);
                var urlVal = ('xauthorforexcel:export '+ 'e8b626d2-e64c-471f-a9aa-76538d2882b8' + returnValue + ' ' + 'https://tdcerhverv--fillment.cs82.my.salesforce.com');
        window.open =urlVal;
    },
    
    fetchListOfRecordTypesSuccess : function(component, returnValue){
        var mapOfRecordTypes = returnValue;
        //alert(mapofRecordTypes);
        component.set("v.mapOfRecordType", returnValue);
        var recordTypeList = [];
        for(var key in mapOfRecordTypes){
            recordTypeList.push(mapOfRecordTypes[key]);
        }
        
        
        if(recordTypeList.length == 0){//Object does not have any record types
            helper.closeModal();
            helper.showCreateRecordModal(component, "", "Price_Log__c");
        } else{
            //to display only two record types, removed extra values
            const toRemove = ['Access Average Price Log','Mobile Average Price Log'];
		    const filteredArray = recordTypeList.filter(function(x) { 
  			return toRemove.indexOf(x) < 0;
			});

            component.set("v.lstOfRecordType", filteredArray);
        }
    },
    closeModal : function(component){
        var closeEvent = $A.get("e.force:closeQuickAction");
        if(closeEvent){
            closeEvent.fire();
        } else{
            component.find("lexbase").fireToast(component, "Error", 'force:closeQuickAction event is not supported in this Ligthning Context', "error", "sticky"); 
        }
    }
    
})