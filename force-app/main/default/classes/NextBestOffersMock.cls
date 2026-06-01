@isTest
global class NextBestOffersMock implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {
        
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        String response= '[ { "offerId": "43NYS_MV", "Kisnr": "0041-09-08-18.47.19.220406", "Budskab": "Nysalg mobil", "Fortaelkunden": "Kender du TDCs mobilpakker?", "Reference": "Virksomheden har mobilløsning ved konkurrent", "Obsinfo": null, "offertype": "Kampagne", "typeprio": "Kampagne1", "Last_Presented": "Overvejer (20MAY2017)" },{ "offerId": "44NYS_MBB", "Kisnr": "0041-09-08-18.47.19.220406", "Budskab": "Nysalg mobil bredbånd", "Fortaelkunden": "Kender du TDCs lynhurtige 4G netværk og mulighederne for mobil bredbånd?", "Reference": null, "Obsinfo": null, "offertype": "Mobil", "typeprio": "Mobil1", "Last_Presented": null } ] ';

        res.setBody(response);
        
        res.setStatusCode(200);
        return res;
    }
}