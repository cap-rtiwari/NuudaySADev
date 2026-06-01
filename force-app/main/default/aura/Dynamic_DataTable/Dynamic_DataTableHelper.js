({
    //Method to fetch table data by calling the apex method and setting the result in component variables
    loadSobjects : function(component) {
        console.log('component.get("v.motherKisNumber"):::'+component.get("v.motherKisNumber"));
        if(component.get("v.motherKisNumber")==''){
            component.set("v.Message", $A.get("$Label.c.FAS_kisnumber_not_populated"));
            this.hideSpinner(component);
            return;
        }
        //Calling the apex method which fetches the table data using the API call
        var action = component.get("c.fetchRecords");
        action.setParams({ tabType : component.get("v.tabType"),
                          hierarchy : component.get("v.hierarchy"),
                          kisNumber : component.get("v.kisNumber"),
                          motherKisNumber :component.get("v.motherKisNumber"),
                          recordId:component.get("v.recordId")});
        action.setCallback(this, function(response) {
            var state = response.getState();
            
            if (state === "SUCCESS") {
                
                var result = response.getReturnValue();
                component.set("v.lstFieldApi", result.lstFieldApi);
                component.set("v.lstFieldLabel", result.lstFieldLabel);
                component.set("v.redirectURL", result.redirectURL);
                component.set("v.ttWrapperList", result.ttWrapperList);
                component.set("v.ttWrapperListWithHierarchy", result.ttWrapperListWithHierarchy);
                component.set("v.Message", result.ErrorMessage);
                
                component.set("v.hierarchy", result.hierarchy);
                component.set("v.kisNumber", result.kisNumber);
                component.set("v.motherKisNumber", result.motherKisNumber);
                console.log('---------component.get("v.hierarchy")33::::'+component.get("v.hierarchy"));
                if(result.ErrorMessage!=''){
                    this.hideSpinner(component);
                    return;
                }
                if(component.get("{!v.hierarchy}")=='true'){
                    var tableHolder = component.find('tableHolder');
                    $A.util.addClass(tableHolder, 'slds-hide');
                }
                else{
                    var tableWithHierarchyHolder = component.find('tableWithHierarchyHolder');
                    $A.util.addClass(tableWithHierarchyHolder, 'slds-hide');
                }
                //Populating the data of tables
                this.refreshDatatable(component,'');
                this.refreshDatatable(component,'WithHierarchy');
            }
            else if (state === "ERROR") {
                $A.log("Errors", response.getError());
            }
            //Hiding the spinner
            this.hideSpinner(component);
        });
        $A.enqueueAction(action);
        
    },
    //Method to refresh the datatables according to user locale
    refreshDatatable : function(component,idValue){
        console.log(';;;;;;;'+component.get("v.tabType")+'tableId'+idValue);
        var localestr = $A.get("$Locale.language");
        
        //Based on locale of the user, datatable labels will be shown in Danish or English accordingly
        var danishlocale = "da";
        //As we can't reinitialise the data table, we are destroying the existing data table 
        //and initialising it
        if($('#'+component.get("v.tabType")+'tableId'+idValue).hasClass('dataTable')){
            console.log('has dataTable class');
            $('#'+component.get("v.tabType")+'tableId'+idValue).DataTable().destroy()
        }
        //Initialising the data table with Danish labels
        setTimeout(function(){ $('#'+component.get("v.tabType")+'tableId'+idValue).DataTable({
            language: {
                "lengthMenu":     $A.get("$Label.c.FAS_Datatable_lengthMenu"),
                "info":           $A.get("$Label.c.FAS_Datatable_info"),
                "paginate": {
                    "next":       $A.get("$Label.c.FAS_Datatable_next"),
                    "previous":   $A.get("$Label.c.FAS_Datatable_Previous"),
                },
                "search":         $A.get("$Label.c.FAS_Datatable_Search"),
                "infoEmpty":      $A.get("$Label.c.FAS_Datatable_infoEmpty"),
                "emptyTable":     $A.get("$Label.c.FAS_Datatable_emptyTable"),
                "zeroRecords":    $A.get("$Label.c.FAS_Datatable_zeroRecords"),
                "infoFiltered":   $A.get("$Label.c.FAS_Datatable_infoFiltered"),
            },
            "aLengthMenu": [[5, 10, 20, -1], [5, 10, 20, $A.get("$Label.c.FAS_All")]],
            "pageLength": 5,
            "order": [[ 2, "desc" ]]                        
        }); }, 500);
    },
    //Method helps in visibility of both tables (one with hierarchy and one without hierarchy)
    visibilityHelper : function(cmp){
        if(cmp.get("{!v.hierarchy}")=='true'){
            var ttTableId = cmp.get("v.tabType")+'tableId'+'_wrapper';
            console.log('ttTableId:::'+ttTableId);
            $('#'+ttTableId).hide();
        }else{
            var ttTableWithHierarchyId = cmp.get("v.tabType")+'tableId'+'WithHierarchy'+'_wrapper';
            console.log('ttTableWithHierarchyId:::'+ttTableWithHierarchyId);
            $('#'+ttTableWithHierarchyId).hide();
        }
    },
    //Method to create a csv string out of all id fields of fasoid column
    convertArrayOfObjectsToCSV : function(component,objectRecords,labels,apiNames){
        var csvStringResult='';
        var columnDivider = ';';
        var danishlocale = "da";
        var localestr = $A.get("$Locale.language");
        if(localestr.localeCompare(danishlocale) == 0){
        	columnDivider = ';';
        }else{
            columnDivider = ',';
        }
        csvStringResult += labels.join(columnDivider);
        csvStringResult += '\n';
        var partialTableID;
        if(component.get("{!v.hierarchy}")=='true'){
            partialTableID = 'tableIdWithHierarchy';
        }else{
            partialTableID = 'tableId';
        }
        //looping over all fASOID columns
        $('#'+component.get("v.tabType")+partialTableID).dataTable().$('tr', { "filter": "applied" }).find('a').each(function(){
            csvStringResult = csvStringResult + $(this).attr('id') + '\n';
        });
        csvStringResult=csvStringResult.replace(/undefined/g,'');
        return csvStringResult;
        //alert(';;;;recordIdsStr:::'+recordIdsStr);
        
    },
    //Method to call apex method named updateAccount and show errors if any
    accountUpdateHelper :function(component,newHierarchy){
        var action = component.get("c.updateAccount");
        console.log('component.recordId::'+component.get("v.recordId") +'\nnewHierarchy::'+newHierarchy);
        action.setParams({ accountId : component.get("v.recordId"),newHierarchy : newHierarchy});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                if(result != $A.get("$Label.c.FAS_Account_update_success")){
                    component.set("v.Message", result);
                }
            }
            else if (state === "ERROR") {
                $A.log("Errors", response.getError());
                component.set("v.Message", response.getError());
            }
        });
        $A.enqueueAction(action);
    },
    //Method to show spinner on loading 
     showSpinner : function (component) {
         console.log('showing....');
        component.set("v.IsSpinner",true);
    },
    //Method to hide the spinner and showing the buttons, toggler and messages on completion of loading
    hideSpinner : function (component) {
        console.log('hiding....');
		component.set("v.IsSpinner",false);
        
        var exportButton = component.find('exportButton');
        $A.util.removeClass(exportButton, 'slds-hide');
        $A.util.addClass(exportButton, 'slds-show');
        
        var checkboxToggle = component.find('checkboxToggle');
        $A.util.removeClass(checkboxToggle, 'slds-hide');
        $A.util.addClass(checkboxToggle, 'slds-show');
        
        var closedTabMessage = component.find('closedTabMessage');
        $A.util.removeClass(closedTabMessage, 'slds-hide');
        $A.util.addClass(closedTabMessage, 'slds-show');
        
        var openTabMessage = component.find('openTabMessage');
        $A.util.removeClass(openTabMessage, 'slds-hide');
        $A.util.addClass(openTabMessage, 'slds-show');
    }
})