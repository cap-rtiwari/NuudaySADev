/******************MSProductsCsvProcessorTest******************/

@isTest
private class MSProductsCsvProcessorTest {

    private static Id createMockCsvContent(String csvData) {
        ContentVersion cv = new ContentVersion(
            Title = 'TestCSV',
            PathOnClient = 'TestCSV.csv',
            VersionData = Blob.valueOf(csvData)
        );
        insert cv;

        ContentDocument cd = [SELECT Id FROM ContentDocument WHERE LatestPublishedVersionId = :cv.Id LIMIT 1];
        return cd.Id;
    }

    private static Id createPricebook(String name) {
        Pricebook2 pb = new Pricebook2(Name = name, IsActive = true);
        insert pb;
        return pb.Id;
    }

    private static Id createQuote() {
        Account acc = new Account(Name = 'Test Account');
        acc.Segment_Level2__c='KA';
        insert acc;
        Id tdcPricebookId = createPricebook('TDC Manuel Prisliste');
        
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospecting',
            Duration__c = 12,
            CloseDate = Date.today().addDays(30),
            Pricebook2Id = tdcPricebookId,
            AccountId = acc.Id
        );
        insert opp;

        SBQQ__Quote__c quote = new SBQQ__Quote__c(
            SBQQ__Opportunity2__c = opp.Id,            
            SBQQ__Pricebook__c = tdcPricebookId
        );
        insert quote;
        
        

        return quote.Id;
    }

    @isTest
    static void testCreateQuoteLineItemsFromCsv() {
        // Setup
        Id quoteId = createQuote();
        
        List<SBQQ__Quote__c> quoteOpp = new List<SBQQ__Quote__c>([SELECT SBQQ__Opportunity2__c, SBQQ__Pricebook__c FROM SBQQ__Quote__c WHERE Id = : quoteId limit 1]);
        Id oppId = quoteOpp[0].SBQQ__Opportunity2__c;
        
        // Inject mock static PDF
        ContentVersion staticPdf = new ContentVersion(
            Title = 'StaticPDF',
            PathOnClient = 'StaticPDF.pdf',
            VersionData = Blob.valueOf('Dummy PDF content')
        );
        insert staticPdf;
        ContentDocument staticDoc = [SELECT Id FROM ContentDocument WHERE LatestPublishedVersionId = :staticPdf.Id LIMIT 1];
        MSProductsCsvProcessor.injectedStaticPdfContentDocId = staticDoc.Id;


        // Mock CSV content
        String csvData = 'Product;SKU;BillingCycle;Term;UnitBuyPrice;Quantity;TotalBuyPrice\n' +
                         'Test Product;TP001;Monthly;12;100;2;200';
        Id contentDocId = createMockCsvContent(csvData);

        // Prepare request
        MSProductsCsvProcessor.Request req = new MSProductsCsvProcessor.Request();
        req.quoteId = quoteId;
        req.contentDocumentIds = new List<String>{contentDocId};
        req.opportunityId  = oppId;

        // Execute
        Test.startTest();
        MSProductsCsvProcessor.createQuoteLineItems(new List<MSProductsCsvProcessor.Request>{req});
        Test.stopTest();

        // Assert
        List<SBQQ__QuoteLine__c> quoteLines = [SELECT Id FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c = :quoteId];
        System.assertEquals(1, quoteLines.size(), 'Quote Line Item should be created');

        List<ContentDocumentLink> links = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :quoteId];
        System.assert(links.size() > 0, 'ContentDocumentLinks should be created');
    }
}