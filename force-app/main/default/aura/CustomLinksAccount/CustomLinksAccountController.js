({
    openAccessoversigtBI002Window : function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.KIS_Number__c");
		window.open("http://cubusrssrv21/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fKunderapportering%2fAccessoversigt_BI002&rs:Command=Render&Kis="+kisNR);    
	}, 
    
    openAktuellekampagnerWindow: function(component, event, helper) {
    	window.open("/sfc/#workspaceView?selectedWorkspaceId=05824000000ZfaN");
    	//window.open("/lightning/r/ContentWorkspace/05824000000ZfaNAAS/view"); //this doesn't work right, as it links to the folder record and not folder content
    },
    
    openCustomer360viewWindow: function(component, event, helper) {
        var AccountId = component.get("v.simpleRecord.Id");
    	window.open("/apex/Customer360view?id="+AccountId);
    },
    
    openDebitorLiveWindow : function(component, event, helper) {
		window.open("http://teamshare.tdk.dk/sites/rapporter/DebitorLive/Forms/AllItems.aspx");
	},
    
    openKontooversigtBI020Window : function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.KIS_Number__c");
        window.open("http://cubusrssrv21.tdk.dk/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fKunderapportering%2fKontooversigt_BI020&rs:Command=Render&Moderkis=&Kisnr="+kisNR);
	},
    
    openKundeoversigtprkisBI024Window : function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.KIS_Number__c");
        window.open("http://cubusrssrv21.tdk.dk/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fKunderapportering%2fKundeoversigt+pr+kis_BI024&rs:Command=Render&Kisnr="+kisNR);
	},
    
    openKundeoverblikSamletTeletjekWindow : function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.KIS_Number__c");
        window.open("http://cubusrssrv21.tdk.dk/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fKunderapportering%2fLid_Produkter_Revenue_BI047&rs:Command=Render&Moderkis=&Kisnr="+kisNR);
    },

     openKundeproduktoversigtinclnabsBI029Window : function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.KIS_Number__c");
        window.open("http://cubusrssrv21/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fRePortal%2fKundeproduktoversigt_BI_029&rs%3aCommand=Render&Moderkis=&Kisnr="+kisNR);    
	},
    
    openLIDrapportlightWindow : function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.KIS_Number__c");
        window.open("http://cubusrssrv21.tdk.dk/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fKunderapportering%2fLidoversigtPdf_BI005&rs:Command=Render&Moderkis=&Kisnr="+kisNR);    
	},
    
    openLidoversigtBI005Window : function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.KIS_Number__c");
        window.open("http://cubusrssrv21.tdk.dk/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fKunderapportering%2fLidoversigt_BI005&rs%3aCommand=Render&Moderkis=&Kisnr="+kisNR);    
	},
    
    openNABSRapporterWindow : function(component, event, helper) {
        window.open("http://adhocrapport.tdk.dk");  
	},
    
    openNetDesignDebitorer_BI038Window : function(component, event, helper) {
		 window.open("https://tdc.sharepoint.com/sites/fce5de409391451db3cc7975311f5e50-int/Report%20Portal/Lists/Rapport%20Portal/DispForm.aspx?ID=30&e=sDRfdM");    
	},
    
    openTrafikspecifikationBI101Window: function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.KIS_Number__c");
        window.open("http://cubusrssrv21/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fRePortal%2fTrafikSpecifikation_BI_101&rs:Command=Render&Kisnr="+kisNR);    
	},


    openRegningsspecifikationBI115Window: function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.KIS_Number__c");
        window.open("http://cubusrssrv21/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?/RePortal/RegningsSpecifikation_BI_115&rs:Command=Render");    
	},
    
    
    openRasSamtaleSpecifikationBI114Window: function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.KIS_Number__c");
        window.open("http://cubusrssrv21/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?/RePortal/RasSamtalesSpecifikation_BI_114&rs:Command=Render");    
	},
    
     openGPRSSpecifikationBI107Window: function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.KIS_Number__c");
        window.open("http://cubusrssrv21/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?/RePortal/GprsSpecifikation_BI_107&rs:Command=Render");    
	},
    
    openCustomerInvoicesWindow: function(component, event, helper) {
		var CVR = component.get("v.simpleRecord.CVR__c");
        window.open("http://strsdbt.tdk.dk/ArchiveSearch/produktion/Invoices/search/html?CVRNr="+CVR);    
	},
    
    openTrafikforbrugBI103Window: function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.KIS_Number__c");
        window.open("http://cubusrssrv21/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fRePortal%2fTrafikForbrug_BI_103&rs:Command=Render&Kisnr="+kisNR);    
	},    
})