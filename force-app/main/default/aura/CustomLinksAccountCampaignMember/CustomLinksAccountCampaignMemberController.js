({
	openAccessoversigtBI002Window : function(component, event, helper) {
        
        var kisNR = component.get("v.simpleRecord.Account__r.KIS_Number__c");
		window.open("http://cubusrssrv21/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fKunderapportering%2fAccessoversigt_BI002&rs:Command=Render&Kis="+kisNR);
        
	},
    
    openLidoversigtBI005Window : function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.Account__r.KIS_Number__c");
		window.open("http://cubusrssrv21.tdk.dk/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fKunderapportering%2fLidoversigt_BI005&rs%3aCommand=Render&Moderkis=&Kisnr="+kisNR);
	},
    
    
    openTrafikspecifikationBI101 : function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.Account__r.KIS_Number__c");
		window.open("http://cubusrssrv21/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fRePortal%2fTrafikSpecifikation_BI_101&rs:Command=Render&Kisnr="+kisNR);
	},
    
    LIDProdukterRevenue_BI047Window : function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.Account__r.KIS_Number__c");
		window.open("http://cubusrssrv21.tdk.dk/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fKunderapportering%2fLid_Produkter_Revenue_BI047&rs:Command=Render"+kisNR);
	},
    
    LIDrapportlightWindow : function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.Account__r.KIS_Number__c");
        window.open("http://cubusrssrv21.tdk.dk/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fKunderapportering%2fLidoversigtPdf_BI005&rs:Command=Render&Moderkis=&Kisnr="+kisNR);    
	},
   
    Prodoktoversigt_BI006Window : function(component, event, helper) {
		var motherKisNR = component.get("v.simpleRecord.Account__r.UltimateMotherKIS__c");
        window.open("http://cubusrssrv21.tdk.dk/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fKunderapportering%2fScale+Produktoversigt_BI006&rs:Command=Render&ModerKis="+motherKisNR);    
	},
    
    KontraktlisteWindow : function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.Account__r.KIS_Number__c");
        window.open("http://cubusrssrv21.tdk.dk/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fCDMrapporter%2fKontraktrapportModerKis_BI042&rs:Command=Render&Kisnr="+kisNR);
	},
   
    Customer360viewWindow: function(component, event, helper) {
        var AccountId = component.get("v.simpleRecord.Account__c");
    	window.open("/apex/Customer360view?id="+AccountId);
    },
    
    KundeoverblikSamletTeletjekWindow : function(component, event, helper) {
		var kisNR = component.get("v.simpleRecord.Account__r.KIS_Number__c");
        window.open("http://cubusrssrv21.tdk.dk/ReportServer_CUBUSRSP21/Pages/ReportViewer.aspx?%2fKunderapportering%2fLid_Produkter_Revenue_BI047&rs:Command=Render&Kisnr="+kisNR);
    },
})