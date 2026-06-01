@isTest
global class MockHttpResponseGenerator implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {
        // Optionally, only send a mock response for a specific endpoint
        // and method.
        // Creating a fake response for fetching list of Open tickets
        String json = '{'+
		'	\"replyType\": \"FASO_FOUND\",'+
		'	\"DaysBack\": \"0\",'+
		'	\"RequestType\": \"Open\",'+
		'	\"QueryParameter\": {'+
		'		\"Name\": \"Account\",'+
		'		\"Value\": \"YC202360\",'+
		'		\"AccountName\": \"Danske Bank\"'+
		'	},'+
		'	\"FASO\": [{'+
		'		\"FASOID\": \"20170904-000118\",'+
		'		\"Type\": \"S\",'+
		'		\"Product\": \"MULTI-STIK(RJ11/MB)\",'+
		'		\"Address\": \"Fiveabcvej 15, 4-MF, 9000 Aalborg, Danmark\",'+
		'		\"FaultDescription\": \"Andre pÃ¥ linien\",'+
		'		\"FaultCorrectionTime\": \"1753-01-01T00:00:00\",'+
		'		\"SMSStatus\": \"Disabled\",'+
		'		\"FeedbackSMSContactNumber\": \"\",'+
		'		\"MSOSContactNumber\": \"3453\",'+
		'		\"Status\": \"Visitering - Registreret\",'+
		'		\"BookingCalendar\": \"\",'+
		'		\"BookingWeekday\": \"\",'+
		'		\"BookingTime\": \"\",'+
		'		\"DIFASOID\": \"\",'+
		'		\"DINextStatus\": \"\",'+
		'		\"Technology\": \"\",'+
		'		\"CustomerSegment\": \"ERHV\",'+
		'		\"FASOCondition\": \"Open\",'+
		'		\"OwnerId\": \"sa\",'+
		'		\"OwnerFirst\": \"sa\",'+
		'		\"OwnerLast\": \"sa\",'+
		'		\"OwnerPhone\": \"52120\",'+
		'		\"RemoteTime\": \"2017-09-06T12:17:17\",'+
		'		\"OnsiteTime\": \"2017-09-08T12:17:17\",'+
		'		\"CancelCode\": \"\",'+
		'		\"FejlStatus\": \"Fejlordre er oprettet\",'+
		'		\"KISID\":\"11234-123\",'+
		'		\"lid\":\"12-123\",'+            
		'		\"AfledtMark\": \"0\",'+
		'		\"FASOEjerArbjGrp\": \"N-ingen kÃ¸\",'+
		'		\"Modtagekode\": \"13 Andre pÃ¥ linien\",'+
		'		\"OprettelsesTidpunkt\": \"2017-09-04T12:17:17\",'+
		'		\"X-No-Close\": \"0\",'+
		'		\"X-Work-Complete\": \"1753-01-01T00:00:00\",'+
		'		\"X-Msg-Sms\": \"False\",'+
		'		\"SLA_name\": \"STANDARDSERVICE\",'+
		'		\"SLA_text\": \"Dt    ___-02D-04D-___ MF 08:00-16:00 __ K4 _ _\",'+
		'		\"ToBePossible\": \"5\",'+
		'		\"XPos\": 7,'+
		'		\"YPos\": 1,'+
		'		\"noteHistory\": \"\",'+
		'		\"waitingPosition\": \"0\",'+
		'		\"AnlaegNote\": {'+
		'			\"anlaeg\": \"\",'+
		'			\"serviceOwner\": \"\",'+
		'			\"note\": \"\",'+
		'			\"ejer\": \"\",'+
		'			\"fasAnaegsText\": \"\",'+
		'			\"anaegspakke\": \"\"'+
		'		},'+
		'		\"RegisteredFor\": \"Niels\",'+
		'		\"RegisteredBy\": \"Rahul Mishra\",'+
		'		\"ProductGroup\": \"Delta Ra kOBBBER\"'+
		'	}],'+
		'	\"NoOfTT\": \"1\"'+
		'}';

        String detailJson = '{'+
		'	\"replyType\": \"FASO_FOUND\",'+
		'	\"DaysBack\": \"0\",'+
		'	\"RequestType\": \"Open\",'+
		'	\"QueryParameter\": {'+
		'		\"Name\": \"FASO\",'+
		'		\"Value\": \"20171009-000031\"'+
		'	},'+
		'	\"FASO\": [{'+
		'		\"FASOID\": \"20171009-000031\",'+
		'		\"Type\": \"S\",'+
		'		\"Product\": \"MULTI-STIK(RJ11/MB)\",'+
		'		\"Address\": \"Fiveabcvej 15, 4-MF, 9000 Aalborg, Danmark\",'+
		'		\"FaultDescription\": \"Andre linien\",'+
		'		\"FaultCorrectionTime\": \"1753-01-01T00:00:00\",'+
		'		\"SMSStatus\": \"Disabled\",'+
		'		\"FeedbackSMSContactNumber\": \"\",'+
		'		\"MSOSContactNumber\": \"3453\",'+
		'		\"Status\": \"Visitering - Registreret\",'+
		'		\"BookingCalendar\": \"\",'+
		'		\"BookingWeekday\": \"\",'+
		'		\"BookingTime\": \"08:00\",'+
        '		\"BookingDate\": \"2/3/2017T\",'+
		'		\"DIFASOID\": \"\",'+
		'		\"DINextStatus\": \"\",'+
		'		\"Technology\": \"\",'+
		'		\"CustomerSegment\": \"ERHV\",'+
		'		\"FASOCondition\": \"Open\",'+
		'		\"OwnerId\": \"sa\",'+
		'		\"OwnerFirst\": \"sa\",'+
		'		\"OwnerLast\": \"sa\",'+
		'		\"OwnerPhone\": \"52120\",'+
		'		\"RemoteTime\": \"2017-09-06T12:17:17\",'+
		'		\"OnsiteTime\": \"2017-09-08T12:17:17\",'+
		'		\"CancelCode\": \"\",'+
		'		\"FejlStatus\": \"Fejlordre er oprettet\",'+
		'		\"KISID\":\"11234-123\",'+
		'		\"lid\":\"12-123\",'+            
		'		\"AfledtMark\": \"0\",'+
		'		\"FASOEjerArbjGrp\": \"N-ingen kÃ¸\",'+
		'		\"Modtagekode\": \"13 Andre linien\",'+
		'		\"OprettelsesTidpunkt\": \"2017-09-04T12:17:17\",'+
		'		\"X-No-Close\": \"0\",'+
		'		\"X-Work-Complete\": \"1753-01-01T00:00:00\",'+
		'		\"X-Msg-Sms\": \"False\",'+
		'		\"SLA_name\": \"STANDARDSERVICE\",'+
		'		\"SLA_text\": \"Dt    ___-02D-04D-___ MF 08:00-16:00 __ K4 _ _\",'+
		'		\"ToBePossible\": \"5\",'+
		'		\"XPos\": 7,'+
		'		\"YPos\": 1,'+
		'		\"noteHistory\": \"*** FSMNOTES 09-10-2017 12:40:28 FSM Action Type: FSM Service Task id: 20171009-000031-1*** FSMNOTES 2017-09-10 12.40.28.222 FSM Action Type: FSM Service Task id: 20171009-000031-1\",'+
		'		\"waitingPosition\": \"0\",'+
		'		\"AnlaegNote\": {'+
		'			\"anlaeg\": \"\",'+
		'			\"serviceOwner\": \"\",'+
		'			\"note\": \"\",'+
		'			\"ejer\": \"\",'+
		'			\"fasAnaegsText\": \"\",'+
		'			\"anaegspakke\": \"\"'+
		'		},'+
		'		\"RegisteredFor\": \"Niels\",'+
		'		\"RegisteredBy\": \"Rahul Mishra\",'+
		'		\"ProductGroup\": \"Delta Ra kOBBBER\"'+
		'	}],'+
		'	\"NoOfTT\": \"1\"'+
		'}';
        String zeroResultjson = '{'+
		'	\"replyType\": \"FASO_FOUND\",'+
		'	\"DaysBack\": \"0\",'+
		'	\"RequestType\": \"Open\",'+
		'	\"QueryParameter\": {'+
		'		\"Name\": \"Account\",'+
		'		\"Value\": \"YC202360\",'+
		'		\"AccountName\": \"Danske Bank\"'+
		'	},'+
		'	\"FASO\": [{'+
		
		'	}],'+
		'	\"NoOfTT\": \"0\"'+
		'}';
        HttpResponse res = new HttpResponse();
        if(req.getEndpoint().containsIgnoreCase(Label.FAS_Trouble_Tickets_List_API+'?requesttype=OPEN&daysback=180&queryby=KISID&queryvalue=abcd-123')){
            system.debug('sending response for exception');
            json='callback({"error": {"code":"4008", "message":"Error returned from FAS: 117 FM FASO not found for the request"}})';
            res.setBody(json);
            res.setHeader('Content-Type', 'application/json');
            res.setStatus('501');
        }else if(req.getEndpoint().containsIgnoreCase(Label.FAS_Trouble_Tickets_List_API+'?requesttype=OPEN&daysback=180&queryby=KISID&queryvalue=NoFASO')){
            system.debug('sending response for No FASO exception');
            json='callback({"error": {"code":"4008", "message":"Error returned from FAS: 117 FM FASO not found for the request"}})';
            res.setBody(json);
            res.setHeader('Content-Type', 'application/json');
            res.setStatus('200');
        }else if(req.getEndpoint().containsIgnoreCase(Label.FAS_Trouble_Tickets_List_API+'?requesttype=OPEN&daysback=180&queryby=KISID&queryvalue=ZeroFASO')){
            system.debug('sending response for 0 FASO');
            res.setBody(zeroResultjson);
            res.setHeader('Content-Type', 'application/json');
            res.setStatus('200');
        }else if(req.getEndpoint().containsIgnoreCase(Label.FAS_Trouble_Tickets_List_API+'?requesttype=OPEN&daysback=180&queryby=KISID&queryvalue=')){
            system.debug('sending response for Normal Open tickets list');
            res.setBody(json);
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setStatus('200');
        }else if(req.getEndpoint().containsIgnoreCase(Label.FAS_Trouble_Tickets_List_API+'?requesttype=CLOSED&daysback=30&queryby=KISID&queryvalue=')){
            system.debug('sending response for closed tickets list');
            res.setBody(json);
            res.setHeader('Content-Type', 'application/json');
            res.setStatus('200');
        }else if(req.getEndpoint().containsIgnoreCase(Label.FAS_Trouble_Tickets_List_API+'?requesttype=OPEN&daysback=0&queryby=FASO&queryvalue='+'20171009-000031')){
            system.debug('sending response for individual FASO details');
            res.setBody(detailJson);
            res.setHeader('Content-Type', 'application/json');
            res.setStatus('200');
        }
        
        
        
        
        
        
        return res;
    }
}