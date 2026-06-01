/*********************************************************************************************************************
 * Author	:Srinath Vallab
 * Date		:14 August, 2017
 * Purpose	:Apex controller for the lightning component named "FAS_TroubleTicketsDetailViewComp" and it fetches 
 * 			 data on clicking any FASO on the overview  
 ********************************************************************************************************************/
public with sharing class FAS_DetailViewCtrl {
    //Method fetches the individual ticket details using the fasoId provided
    @AuraEnabled
    public static FAS_DetailViewWrapper.FAS_TicketDetail fetchDetails(String fasoId){
        String endPoint=Label.FAS_Trouble_Tickets_List_API+'?requesttype=OPEN&daysback=0&queryby=FASO&queryvalue='+fasoId;
        system.debug('endPoint:::'+endPoint);
        String jsonResponse = FAS_Utility.makeAPICall(endPoint);
        /*String jsonResponse = '{'+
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
		'		\"noteHistory\": \"*** FSMNOTES 06-09-2017 10:23:46 FSM Action Type: FSM-bemærkning FSM Service Task id: 20170905-000173-1 *** FSMNOTES 06-09-2017 11:56:47 FSM Action Type: Slutafmelding [!< For Internal Use Only Årsag: Kortslutning Aktivitet: Omlagt/flyttet Afmeldekode: Kabel-kobber Gruppe: xDSL >!] *** FASO lukket af ODSKD *** 06-09-2017 11:59:29 ODSKD *** FSMNOTES 06-09-2017 10:23:46\",'+
		'		\"waitingPosition\": \"0\",'+
		'		\"AnlaegNote\": {'+
		'			\"anlaeg\": \"\",'+
		'			\"serviceOwner\": \"\",'+
		'			\"note\": \"<![CDATA[]]>\",'+
		'			\"ejer\": \"\",'+
		'			\"fasAnaegsText\": \"<![CDATA[]]>\",'+
		'			\"anaegspakke\": \"\"'+
		'		},'+
		'		\"RegisteredFor\": \"Niels\",'+
		'		\"RegisteredBy\": \"Rahul Mishra\",'+
		'		\"ProductGroup\": \"Delta Ra kOBBBER\"'+
		'	}],'+
		'	\"NoOfTT\": \"1\"'+
		'}';*/
		system.debug('-----------jsonResponse'+jsonResponse);
        //On return of null, Salesforce will show Server down message.
        if(jsonResponse.containsIgnoreCase(label.FAS_No_FASOs_Response)){
            system.debug('-----empty----');
            return null;//return new list<FAS_TroubleTicketWrapper>();
        }else if(jsonResponse == Label.FAS_error_in_Integration || jsonResponse.startsWithIgnoreCase('callback({\"error\":')){
            return null;
        }
		FAS_DetailViewWrapper.FAS_TicketDetail res = FAS_DetailViewWrapper.parse(jsonResponse);
        
        
        if(res.NoOfTT =='0'){
        	return null;//new FAS_DetailViewWrapper.FAS_TicketDetail();
        }
        
        //Populating BookingDateTime out of BookingDate and BookingTime
        String BookingDateTime = '';
        //system.debug('res.faso[0].BookingDate:::'+res.faso[0].BookingDate);
        //system.debug('res.faso[0].BookingTime::'+res.faso[0].BookingTime);
        if(res.faso[0].BookingDate!=null && res.faso[0].BookingDate !=''){
            String bookingDate = res.faso[0].BookingDate;
            BookingDateTime=bookingDate.subString(0,bookingDate.indexOf('T'));
            
            system.debug('BookingDateTime::'+BookingDateTime);
        }
        if(res.faso[0].BookingTime !=null && res.faso[0].BookingTime !=''){
            BookingDateTime+= ' - ';
            BookingDateTime += res.faso[0].bookingTime;
            system.debug('BookingDateTime::'+BookingDateTime);
        }
        res.faso[0].BookingDateTime=BookingDateTime;
        
        //Formating the dates:
        res.faso[0].OprettelsesTidpunkt = FAS_Utility.formatDateValue(res.faso[0].OprettelsesTidpunkt);
        res.faso[0].FaultCorrectionTime = FAS_Utility.formatDateValue(res.faso[0].FaultCorrectionTime);
        res.faso[0].RemoteTime = FAS_Utility.formatDateValue(res.faso[0].RemoteTime);
        res.faso[0].OnsiteTime = FAS_Utility.formatDateValue(res.faso[0].OnsiteTime);
        res.faso[0].X_Work_Complete = FAS_Utility.formatDateValue(res.faso[0].X_Work_Complete);
        //res.faso[0].BookingDateTime = FAS_Utility.formatDateValue(res.faso[0].BookingDateTime);
        
        String historyStr = res.faso[0].noteHistory; 
        historyStr=historyStr.trim();
        system.debug('------history'+historyStr);
        
        system.debug('-----------------res:::'+res);
        
        list<string> historylist = new list<string>();
        if(res.faso[0].historywrapperlist==null){
            res.faso[0].historywrapperlist= new list<FAS_DetailViewWrapper.NoteHistoryCustom>();
        }
        //Matching for CDATA 
        if(historystr.startsWith('<![CDATA[')){
            system.debug('has it........');
            historystr =historystr.subString(9,historystr.length()-3);
        }
        //Splitting the history items with 3 *s as delimeters
        if(historystr.contains('***')){
			system.debug('++++');
			historylist=historystr.split('\\*\\*\\*');
        	
            for(String history:historylist){
                history = history.trim();
                if(history!=null && history!=''){
                    
                    system.debug('='+history);
                    //history='B2BNOTES 2017-05-25 00.09.21.614  Action Type: B2B-Accepteret';
                    system.debug('---------'+history);
                    history=history.replace('\n','%_%_%_%');
                    //Pattern p1 = Pattern.compile('(^[a-z A-Z 0-9 ]*)([0-9]{2}-[0-9]{2}-[0-9]{4} [0-9]{2}:[0-9]{2}:[0-9]{2}){1}(.*)');
                    Pattern p1 = Pattern.compile('(^[a-z A-Z 0-9 &]*)([0-9]{2}-[0-9]{2}-[0-9]{4} [0-9]{2}:[0-9]{2}:[0-9]{2}){1}(.*)');
                    //Pattern p2 = Pattern.compile('(^[a-z A-Z 0-9 ]*)([0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}\\.[0-9]{2}\\.[0-9]{2}\\.[0-9]{3}){1}(.*)');
                    Pattern p2 = Pattern.compile('(^[a-z A-Z 0-9 &]*)([0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}[.][0-9]{2}[.][0-9]{2}[.][0-9]{3})(.*)');
                    Matcher pm1 = p1.matcher(history);
                    Matcher pm2 = p2.matcher(history);
                    system.debug('after matchers');
                    if(pm1.matches()){
                        p1 = Pattern.compile('(^[a-z A-Z 0-9 &]+)?([0-9]{2}-[0-9]{2}-[0-9]{4} [0-9]{2}:[0-9]{2}:[0-9]{2}){1}(.*)');
                        pm1 = p1.matcher(history);
                        if(pm1.matches()){ 
                            
                            String historycomments='';
                            system.debug('history:::'+history);
                            
                            res.faso[0].historywrapperlist.add(new FAS_DetailViewWrapper.NoteHistoryCustom(pm1.group(1)!=null ?pm1.group(1).replace('%_%_%_%','\n').trim():'',pm1.group(2)!=null ? pm1.group(2).replace('%_%_%_%','\n').trim():'',pm1.group(3)!=null?pm1.group(3).replace('%_%_%_%','\n').trim():''));
                            //system.debug('pm1.group(1):::'+pm1.group(1).replace('%_%_%_%','\n'));
                            //system.debug('pm1.group(2):::'+pm1.group(2).replace('%_%_%_%','\n'));
                            //system.debug('pm1.group(3):::'+pm1.group(3).replace('%_%_%_%','\n'));
                        }
                    }else if(pm2.matches()){
                        p2 = Pattern.compile('(^[a-z A-Z 0-9 &]*)?([0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}[.][0-9]{2}[.][0-9]{2}[.][0-9]{3}){1}(.*)');
                        pm2 = p2.matcher(history);
                        if(pm2.matches()){ 
                            
                            String historycomments='';
                            //system.debug('history:::'+history);
                            
                            res.faso[0].historywrapperlist.add(new FAS_DetailViewWrapper.NoteHistoryCustom(pm2.group(1)!=null ?pm2.group(1).replace('%_%_%_%','\n').trim():'',pm2.group(2)!=null ? pm2.group(2).replace('%_%_%_%','\n').trim():'',pm2.group(3)!=null?pm2.group(3).replace('%_%_%_%','\n').trim():''));
                            //system.debug('pm2.group(1):::'+pm2.group(1).replace('%_%_%_%','\n'));
                            //system.debug('pm2.group(2):::'+pm2.group(2).replace('%_%_%_%','\n'));
                            //system.debug('pm2.group(3):::'+pm2.group(3).replace('%_%_%_%','\n'));
                        }
                        
                    }else{
                        //system.debug('history:::'+history);
                        res.faso[0].historywrapperlist.add(new FAS_DetailViewWrapper.NoteHistoryCustom('','',history!=null?history.replace('%_%_%_%','\n').trim():''));
                    }
                }
            }
        }
        return res; 
    }
}