@isTest
private class NextBestOffersTest{  
    private static testmethod void getResponseTest()
    {
        Account myAccount1=new Account(Name='testAccount',Segment_Level2__c = 'KA');
        myAccount1.Svar__c='Accepteret';
        insert myAccount1;
        Test.startTest();
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('NBOgetResponseMock');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Associate the callout with a mock response
        Test.setMock(HttpCalloutMock.class, mock);
        
        PageReference pg = Page.NextBestOffers; 
        Test.setCurrentPage(pg);
        pg.getparameters().put('mypageparam','mypageparamVal');
        
        ApexPages.StandardController con1=new ApexPages.StandardController(myAccount1);
        ApexPages.currentPage().getParameters().put('Id',myAccount1.id);
        NextBestOffers getnbo =new NextBestOffers(con1);
        
        getnbo.Accepted();
        getnbo.getItems();
        getnbo.Overvejerprio1();
        getnbo.Acceptedprio1();
        getnbo.Overvejer();
        getnbo.Afslaetprio1();
        getnbo.Afslaet();
        getnbo.saveActionprio1();
        getnbo.saveAction();
        Test.stopTest();
        
    }  
    private static testmethod void sendResponsePrio1Test()
    {
        Account myAccount1=new Account(Name='testAccount1',Segment_Level2__c = 'KA');
        myAccount1.Svar__c='Accepteret';
        insert myAccount1;
        Opportunity opp1 = new Opportunity (Name='NBO:Test',StageName='Qualification',Description='Test',CloseDate=System.today() + 21,AccountId=myAccount1.Id);
        opp1.Duration__c = 36;
        upsert opp1;
        Test.startTest();
        NextBestOffersMock mock = new NextBestOffersMock ();
        Test.setMock(HttpCalloutMock.class, mock);
        
        PageReference pg = Page.NextBestOffers; 
        Test.setCurrentPage(pg);
                
        ApexPages.StandardController accntRect = new ApexPages.StandardController(myAccount1);
        ApexPages.currentPage().getParameters().put('Id',myAccount1.id);
        
        NextBestOffers sendnboprio1 =new NextBestOffers(accntRect);
        sendnboprio1.SentOfferId='43NYS_MV';
        sendnboprio1.SentBudskab='Nysalgmobilbredbånd';
        sendnboprio1.SentFortaelkunden='KenderduTDCslynhurtige4Gnetværkogmulighederneformobilbredbånd';
        sendnboprio1.SentReference='LID: EM478591; Jægersborg Alle 37, St, 2820 Gentofte';
        sendnboprio1.SentObsinfo='Ingen OBS-info';
        sendnboprio1.selValueprio1='Andet: Noter';
        sendnboprio1.rejReasonprio1 ='Test1';
        sendnboprio1.sendResponseprio1();
        sendnboprio1.priority1list = new List<NextBestOffers.innerWrapperprio1>();
        sendnboprio1.saveActionprio1();
        sendnboprio1.createnewOpportunity();
        NextBestOffers.innerWrapperprio1 nboi=new NextBestOffers.innerWrapperprio1(null,'abc','abc',true);
        Test.stopTest();
        
    }
    private static testmethod void sendResponseTest()
    {
        Account myAccount1=new Account(Name='testAccount1',Segment_Level2__c = 'KA');
        myAccount1.Svar__c='Accepteret';
        insert myAccount1;
        Opportunity opp2 = new Opportunity (Name='NBO:Test',StageName='Qualification',CloseDate=System.Today()+21,AccountId=myAccount1.Id);
        opp2.Duration__c = 36;
        upsert opp2;
        Test.startTest();
        NextBestOffersMock mock = new NextBestOffersMock ();
        Test.setMock(HttpCalloutMock.class, mock);  
        
        PageReference pg = Page.NextBestOffers; 
        Test.setCurrentPage(pg);
                
        ApexPages.StandardController accntRec = new ApexPages.StandardController(myAccount1);
        ApexPages.currentPage().getParameters().put('Id',myAccount1.id);
        
        NextBestOffers sendnbo = new NextBestOffers(accntRec);
        
        sendnbo.SentOfferId='43NYS_MS';
        sendnbo.SentBudskab='Nysalgmobilbredbånd';
        sendnbo.SentFortaelkunden='KenderduTDCslynhurtige4Gnetværkogmulighederneformobilbredbåndv';
        sendnbo.SentReference='LID: EM478591; Jægersborg Alle 37, St, 2820 Gentofte';
        sendnbo.SentObsinfo='Ingen OBS-info';     
        sendnbo.selValue='Andet: Noter';
        sendnbo.rejReason ='Test';    
        sendnbo.sendResponse();
        sendnbo.createnewOpportunity();
        sendnbo.mapTypOffer=new Map<String,List<NextBestOffers.innerWrapper>>();
        sendnbo.saveAction();
        Test.stopTest();        
    }   
}