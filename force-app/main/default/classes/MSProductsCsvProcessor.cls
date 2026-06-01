/*MSProductsCsvProcessor*/

public with sharing class MSProductsCsvProcessor {
    public static Id injectedStaticPdfContentDocId;
    public class Request {
        @InvocableVariable(required=true)
        public List<String> contentDocumentIds;

        @InvocableVariable(required=true)
        public String quoteId;
        
        @InvocableVariable
        public String opportunityId; // Optional
    }

    @InvocableMethod(label='Create Quote Line Items from CSV')
    public static void createQuoteLineItems(List<Request> requests) {
        Request req = requests[0];
        Id quoteRecordId = (Id) req.quoteId;
        Id contentDocRecordId = (Id) req.contentDocumentIds[0];
        Id opportunityId = (Id) req.opportunityId;

        // 1. Read CSV
        String csvContent = getCsvContent(contentDocRecordId);
        System.debug('csvContent'+csvContent);
        List<ProductWrapper> products = parseCsv(csvContent);

        System.debug('products'+products);
        Id staticPdfContentDocId = injectedStaticPdfContentDocId != null
    ? injectedStaticPdfContentDocId
    : Label.CloudShopStaticPDFId;

            // Check if the document is already linked to the entity
            List<ContentDocumentLink> existingLinks = [
                SELECT Id 
                FROM ContentDocumentLink 
                WHERE ContentDocumentId = :staticPdfContentDocId 
                AND LinkedEntityId = :quoteRecordId
            ];

            if (existingLinks.isEmpty()) {
                ContentDocumentLink pdfLink = new ContentDocumentLink(
                    ContentDocumentId = staticPdfContentDocId,
                    LinkedEntityId = quoteRecordId,
                    ShareType = 'V',
                    Visibility = 'AllUsers'
                );
                insert pdfLink;
}
                ContentDocumentLink csvLink = new ContentDocumentLink(
                    ContentDocumentId = contentDocRecordId,
                    LinkedEntityId = quoteRecordId,
                    ShareType = 'V',
                    Visibility = 'AllUsers'
                );
        insert csvLink;

        // 2. Get Pricebook Ids
        Id tdcPricebookId = [SELECT Id FROM Pricebook2 WHERE Name = 'TDC Manuel Prisliste' AND IsActive = TRUE LIMIT 1].Id;


        // 3. Collect product numbers
        Set<String> productNumbers = new Set<String>();
        for (ProductWrapper pw : products) {
            productNumbers.add(pw.SKU);
        }

        // 4. Query existing products
        Map<String, Product2> existingProducts = new Map<String, Product2>();
        for (Product2 p : [SELECT Id,Name, Product_Number__c FROM Product2 WHERE Product_Number__c IN :productNumbers]) {
            existingProducts.put(p.Product_Number__c, p);
        }

        // Prepare lists for new products and pricebook entries
        List<Product2> newProducts = new List<Product2>();
        List<PricebookEntry> manualPricebookEntries = new List<PricebookEntry>();
        List<SBQQ__QuoteLine__c> quoteLineItems = new List<SBQQ__QuoteLine__c>();


        // 5. Process each product
        system.debug('products'+products);
        for (ProductWrapper pw : products) {
            Id productId;

            if (existingProducts.containsKey(pw.SKU)) {
                // Product exists
                productId = existingProducts.get(pw.SKU).Id;
            } else {
                Product2 newProd = new Product2(
                    Name = pw.Product,
                    Product_Number__c = pw.SKU,
                    IsActive = true
                );
                newProducts.add(newProd);
            }
        }

        // Insert new products
        if (!newProducts.isEmpty()) {
            insert newProducts;
            for (Product2 np : newProducts) {
                existingProducts.put(np.Product_Number__c, np);
            }

            // Create pricebook entries for new products
            for (Product2 np : newProducts) {
                manualPricebookEntries.add(new PricebookEntry(
                    Pricebook2Id = tdcPricebookId,
                    Product2Id = np.Id,
                    UnitPrice = 0,
                    IsActive = true
                ));
            }
            //insert stdPricebookEntries;
            insert manualPricebookEntries;
        }

        // 6. Map TDC PricebookEntries for all products (existing + new)
        Map<String, Id> tdcPbeMap = new Map<String, Id>();
        for (PricebookEntry pbe : [
            SELECT Id, Product2.Product_Number__c 
            FROM PricebookEntry 
            WHERE Pricebook2Id = :tdcPricebookId 
            AND Product2.Product_Number__c IN :productNumbers
        ]) {
            tdcPbeMap.put(pbe.Product2.Product_Number__c, pbe.Id);
        }
         // 7. Update Quote to set checkbox (replace 'Processed__c' with actual field name)
        update new SBQQ__Quote__c(Id = quoteRecordId, MSProductQuote__c = true);

        // 7. Create Quote Line Items
        for (ProductWrapper pw : products) {
            if (tdcPbeMap.containsKey(pw.SKU)) {
                system.debug('inside required');
                
                Decimal UnitPrice= null;
                if(pw.BillingCycle == 'Annual'){
                    UnitPrice =pw.UnitBuyPrice/12;          
                }
                else
                {
                UnitPrice=pw.UnitBuyPrice;
                }
                
                quoteLineItems.add(new SBQQ__QuoteLine__c(
                    SBQQ__Quote__c = quoteRecordId,
                    SBQQ__PricebookEntryId__c = tdcPbeMap.get(pw.SKU),
                    SBQQ__Quantity__c = pw.Quantity,
                    //SBQQ__OriginalPrice__c = pw.unitBuyPrice,
                    List_unit_price__c = pw.UnitBuyPrice,
                    TotalOriginalPrice__c = pw.Quantity*pw.unitBuyPrice, 
                    SBQQ__CustomerPrice__c = pw.Term*UnitPrice,
                    SBQQ__NetPrice__c = pw.Term*UnitPrice,
                    SBQQ__ProratedListPrice__c = pw.Term*UnitPrice,
                    SBQQ__RegularPrice__c = pw.Term*UnitPrice,
                    SBQQ__SubscriptionPricing__c = 'Fixed Price',
                    SBQQ__SubscriptionTerm__c = pw.Term,
                    SBQQ__BillingFrequency__c = pw.BillingCycle,
                    SBQQ__Product__c = existingProducts.get(pw.SKU).Id,
                    Product_Number__c = pw.SKU,
                    External_Product_Name__c = existingProducts.get(pw.SKU).Name
                ));
            }
        }

        if (!quoteLineItems.isEmpty()) {   
            System.debug('quoteLineItems'+quoteLineItems);         
            insert quoteLineItems;
      
        }
        // 7. Create Opportunity Line Items only if Quote Line Items were inserted
        if (req.opportunityId != null) {
            Opportunity opp = [SELECT Id,MSProductOpp__c, Pricebook2Id FROM Opportunity WHERE Id = :opportunityId LIMIT 1];

            // Assign pricebook if not set
            if (opp.Pricebook2Id!=tdcPricebookId || opp.Pricebook2Id == null) {
                opp.Pricebook2Id = tdcPricebookId;                
            }
            opp.MSProductOpp__c= true;
            opp.Pricebook2Id = tdcPricebookId;   
            update opp;
            // Map PricebookEntries for Opportunity's Pricebook
            Map<String, Id> oppPbeMap = new Map<String, Id>();
            for (PricebookEntry pbe : [
                SELECT Id, Product2.Product_Number__c
                FROM PricebookEntry
                WHERE Pricebook2Id = :opp.Pricebook2Id
                AND Product2.Product_Number__c IN :productNumbers
            ]) {
                oppPbeMap.put(pbe.Product2.Product_Number__c, pbe.Id);
            }

            List<OpportunityLineItem> oppLineItems = new List<OpportunityLineItem>();
            for (ProductWrapper pw : products) {
                if (oppPbeMap.containsKey(pw.SKU)) {
                Decimal UnitPriceOpp= null;
                if(pw.BillingCycle == 'Annual'){
                    if(pw.Term== 12){
                    UnitPriceOpp=pw.UnitBuyPrice;
                    }
                    else if(pw.Term== 24){
                    UnitPriceOpp=pw.UnitBuyPrice*2;
                    }
                    else if(pw.Term== 36){
                    UnitPriceOpp=pw.UnitBuyPrice*3;
                    }               
                }
                else if(pw.BillingCycle == 'Monthly'){
                if(pw.Term== 12){
                    UnitPriceOpp=pw.UnitBuyPrice*12;
                    }
                    else if(pw.Term== 24){
                    UnitPriceOpp=pw.UnitBuyPrice*24;
                    }
                    else if(pw.Term== 36){
                    UnitPriceOpp=pw.UnitBuyPrice*36;
                    }      
                }
                
                    oppLineItems.add(new OpportunityLineItem(
                        OpportunityId = opportunityId,
                        PricebookEntryId = oppPbeMap.get(pw.SKU),
                        Quantity = pw.Quantity,
                        UnitPrice__c = UnitPriceOpp,
                        TM_Forecast_Type__c = 'N'
                    ));
                }
            }
            System.debug('oppLineItems'+oppLineItems);
            if (!oppLineItems.isEmpty()) {
                insert oppLineItems;
            }
        }
    }

    private static String getCsvContent(Id contentDocumentId) {
    
        ContentVersion cv = [
                    SELECT VersionData 
                    FROM ContentVersion 
                    WHERE ContentDocumentId = :contentDocumentId 
                    LIMIT 1
                ];
                // Just convert Blob to String (assumes file is text-based)
                String csvContent = cv.VersionData.toString();
                if (csvContent.startsWith('\uFEFF')) {
                    csvContent = csvContent.substring(1); // Remove BOM if present
                }
                return csvContent;

    }

    // Parse CSV dynamically
    private static List<ProductWrapper> parseCsv(String csvContent) {
        List<ProductWrapper> result = new List<ProductWrapper>();
        List<String> lines = csvContent.split('\r\n|\n|\r'); // Handles all line breaks

        if (lines.size() > 1) {
            String delimiter = lines[0].contains(';') ? ';' : ','; // Detect delimiter
            for (Integer i = 1; i < lines.size(); i++) {
                String line = lines[i].trim();
                if (String.isNotBlank(line)) {
                    List<String> cols = line.split(delimiter);
                    if (cols.size() >= 6) {
                        try {
                            String unitBuyPriceStr = normalizePrice(cols[4]);

                            String billingCycle = cols[2].trim().toLowerCase();
                            if (billingCycle == 'per month') billingCycle = 'Monthly';
                            else if (billingCycle == 'per year') billingCycle = 'Annual';

                            String termStr = cols[3].trim().toLowerCase();
                            if (termStr == 'monthly') {
                                termStr = '1';
                            }
                            else if (termStr == '1 year') {
                                termStr = '12';
                            }
                            else if (termStr == '2 year') {
                                termStr = '24';
                            }
                            else if (termStr == '3 year') {
                                termStr = '36';
                            }
                            result.add(new ProductWrapper(
                                cols[0].trim(), // Product Name
                                cols[1].trim(), // SKU
                                billingCycle, // BillingCycle
                                Integer.valueOf(termStr), // Term
                                Decimal.valueOf(unitBuyPriceStr), // Unit Buy Price
                                Integer.valueOf(cols[5].trim()) // Quantity
                                //Decimal.valueOf(cols[6].trim().replace(' ', ''))  // Total Buy Price
                            ));
                        } catch (Exception e) {
                            System.debug('Skipping line ' + i + ' due to parse error: ' + e.getMessage());
                        }
                    }
                }
            }
        }
        System.debug('csv result'+result);
        return result;
    }
    
    private static String normalizePrice(String value) {
        String cleaned = value.trim()
            .replace('kr.', '')
            .replace('kr', '')
            .replace(' ', '')
            .replace('.', '') // Remove thousands separator
            .replace(',', '.'); // Convert decimal comma to dot
        return cleaned;
    }

    public class ProductWrapper {
        public String product;
        public String sku;
        public String billingCycle;
        public Integer term;
        public Decimal unitBuyPrice;
        public Integer quantity;
        //public Decimal totalBuyPrice;

        public ProductWrapper(String name, String code, String cycle, Integer subscriptionTerm, Decimal unitPrice, Integer qty) {
            product = name;
            sku = code;
            billingCycle = cycle;
            term = subscriptionTerm;
            unitBuyPrice = unitPrice;
            quantity = qty;
            //totalBuyPrice = totalPrice;
        }
    }
}