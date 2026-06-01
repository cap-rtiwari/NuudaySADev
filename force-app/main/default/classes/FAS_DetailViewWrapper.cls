/*This wrapper class is used in parsing the response for details of individual trouble ticket.
 */
public class FAS_DetailViewWrapper {
    @AuraEnabled
	public static void consumeObject(System.JSONParser parser) {
		Integer depth = 0;
		do {
			JSONToken curr = parser.getCurrentToken();
			if (curr == JSONToken.START_OBJECT || 
				curr == JSONToken.START_ARRAY) {
				depth++;
			} else if (curr == JSONToken.END_OBJECT ||
				curr == JSONToken.END_ARRAY) {
				depth--;
			}
		} while (depth > 0 && parser.nextToken() != null);
	}
	
	public class QueryParameter {
        @AuraEnabled
		public String Name {get;set;} 
        @AuraEnabled
		public String Value {get;set;} 
        @AuraEnabled
		public String AccountName {get;set;} 
		
		public QueryParameter(System.JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'Name') {
							Name = parser.getText();
						} else if (text == 'Value') {
							Value = parser.getText();
						} else if (text == 'AccountName') {
							AccountName = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'QueryParameter consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}

	public class AnlaegNote {
        @AuraEnabled
		public String anlaeg {get;set;} 
        @AuraEnabled
		public String serviceOwner {get;set;} 
        @AuraEnabled
		public String note {get;set;} 
        @AuraEnabled
		public String ejer {get;set;} 
        @AuraEnabled
		public String fasAnaegsText {get;set;} 
        @AuraEnabled
		public String anaegspakke {get;set;} 
		
		public AnlaegNote(System.JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'anlaeg') {
							anlaeg = parser.getText();
						} else if (text == 'serviceOwner') {
							serviceOwner = parser.getText();
						} else if (text == 'note') {
							note = parser.getText();
						} else if (text == 'ejer') {
							ejer = parser.getText();
						} else if (text == 'fasAnaegsText') {
							fasAnaegsText = parser.getText();
						} else if (text == 'anaegspakke') {
							anaegspakke = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'AnlaegNote consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class FASO {
        @AuraEnabled
		public String FASOID {get;set;} 
        @AuraEnabled
		public String Type_Z {get;set;} // in json: Type
        @AuraEnabled
		public String Product {get;set;} 
        @AuraEnabled
		public String Address {get;set;} 
        @AuraEnabled
		public String FaultDescription {get;set;} 
        @AuraEnabled
		public String FaultCorrectionTime {get;set;} 
        @AuraEnabled
		public String SMSStatus {get;set;} 
        @AuraEnabled
		public String FeedbackSMSContactNumber {get;set;} 
        @AuraEnabled
        public String KISID;
        @AuraEnabled
        public String lid;
        @AuraEnabled
		public String MSOSContactNumber {get;set;} 
        @AuraEnabled
		public String Status {get;set;}
        @AuraEnabled
		public String BookingCalendar {get;set;} 
        @AuraEnabled
		public String BookingWeekday {get;set;} 
        @AuraEnabled
        public String BookingDate{get;set;}
        @AuraEnabled
		public String BookingTime {get;set;} 
        @AuraEnabled
		public String DIFASOID {get;set;} 
        @AuraEnabled
		public String DINextStatus {get;set;} 
        @AuraEnabled
		public String Technology {get;set;} 
        @AuraEnabled
		public String CustomerSegment {get;set;} 
        @AuraEnabled
		public String FASOCondition {get;set;} 
        @AuraEnabled
		public String OwnerId {get;set;} 
        @AuraEnabled
		public String OwnerFirst {get;set;} 
        @AuraEnabled
		public String OwnerLast {get;set;} 
        @AuraEnabled
		public String OwnerPhone {get;set;} 
        @AuraEnabled
		public String RemoteTime {get;set;} 
        @AuraEnabled
		public String OnsiteTime {get;set;} 
        @AuraEnabled
		public String CancelCode {get;set;}
        @AuraEnabled
		public String FejlStatus {get;set;}
        @AuraEnabled
		public String AfledtMark {get;set;} 
        @AuraEnabled
		public String FASOEjerArbjGrp {get;set;} 
        @AuraEnabled
		public String Modtagekode {get;set;} 
        @AuraEnabled
		public String OprettelsesTidpunkt {get;set;} 
        @AuraEnabled
		public String X_No_Close {get;set;} 
        @AuraEnabled
		public String X_Work_Complete {get;set;} 
        @AuraEnabled
		public String X_Msg_Sms {get;set;} 
        @AuraEnabled
		public String SLA_name {get;set;} 
        @AuraEnabled
		public String SLA_text {get;set;} 
        @AuraEnabled
		public String ToBePossible {get;set;} 
        @AuraEnabled
		public Integer XPos {get;set;} 
        @AuraEnabled
		public Integer YPos {get;set;} 
        @AuraEnabled
		public String noteHistory {get;set;} 
        @AuraEnabled
		public String waitingPosition {get;set;} 
        @AuraEnabled
		public AnlaegNote AnlaegNote {get;set;}
        @AuraEnabled
		public String RegisteredFor {get;set;} 
        @AuraEnabled
		public String RegisteredBy {get;set;} 
        @AuraEnabled
		public String ProductGroup {get;set;} 
		@AuraEnabled
        public list<NoteHistoryCustom> historywrapperlist{get;set;}
        @AuraEnabled
        public String BookingDateTime{get;set;}
        
        
		public FASO(System.JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'FASOID') {
							FASOID = parser.getText();
						} else if (text == 'Type') {
							Type_Z = parser.getText();
						} else if (text == 'Product') {
							Product = parser.getText();
						} else if (text == 'Address') {
							Address = parser.getText();
						} else if (text == 'FaultDescription') {
							FaultDescription = parser.getText();
						} else if (text == 'FaultCorrectionTime') {
							FaultCorrectionTime = parser.getText();
						} else if (text == 'SMSStatus') {
							SMSStatus = parser.getText();
						} else if (text == 'FeedbackSMSContactNumber') {
							FeedbackSMSContactNumber = parser.getText();
						} else if (text == 'KISID') {
							KISID = parser.getText();
						}else if (text == 'lid') {
							lid = parser.getText();
						} else if (text == 'MSOSContactNumber') {
							MSOSContactNumber = parser.getText();
						} else if (text == 'Status') {
							Status = parser.getText();
						} else if (text == 'BookingCalendar') {
							BookingCalendar = parser.getText();
						} else if (text == 'BookingWeekday') {
							BookingWeekday = parser.getText();
						} else if (text == 'BookingTime') {
							BookingTime = parser.getText();
						} else if (text == 'BookingDate') {
							BookingDate = parser.getText();
						}else if (text == 'DIFASOID') {
							DIFASOID = parser.getText();
						} else if (text == 'DINextStatus') {
							DINextStatus = parser.getText();
						} else if (text == 'Technology') {
							Technology = parser.getText();
						} else if (text == 'CustomerSegment') {
							CustomerSegment = parser.getText();
						} else if (text == 'FASOCondition') {
							FASOCondition = parser.getText();
						} else if (text == 'OwnerId') {
							OwnerId = parser.getText();
						} else if (text == 'OwnerFirst') {
							OwnerFirst = parser.getText();
						} else if (text == 'OwnerLast') {
							OwnerLast = parser.getText();
						} else if (text == 'OwnerPhone') {
							OwnerPhone = parser.getText();
						} else if (text == 'RemoteTime') {
							RemoteTime = parser.getText();
						} else if (text == 'OnsiteTime') {
							OnsiteTime = parser.getText();
						} else if (text == 'CancelCode') {
							CancelCode = parser.getText();
						} else if (text == 'FejlStatus') {
							FejlStatus = parser.getText();
						} else if (text == 'AfledtMark') {
							AfledtMark = parser.getText();
						} else if (text == 'FASOEjerArbjGrp') {
							FASOEjerArbjGrp = parser.getText();
						} else if (text == 'Modtagekode') {
							Modtagekode = parser.getText();
						} else if (text == 'OprettelsesTidpunkt') {
							OprettelsesTidpunkt = parser.getText();
						} else if (text == 'X-No-Close') {
							X_No_Close = parser.getText();
						} else if (text == 'X-Work-Complete') {
							X_Work_Complete = parser.getText();
						} else if (text == 'X-Msg-Sms') {
							X_Msg_Sms = parser.getText();
						} else if (text == 'SLA_name') {
							SLA_name = parser.getText();
						} else if (text == 'SLA_text') {
							SLA_text = parser.getText();
						} else if (text == 'ToBePossible') {
							ToBePossible = parser.getText();
						} else if (text == 'XPos') {
							XPos = parser.getIntegerValue();
						} else if (text == 'YPos') {
							YPos = parser.getIntegerValue();
						} else if (text == 'noteHistory') {
							noteHistory = parser.getText();
						} else if (text == 'waitingPosition') {
							waitingPosition = parser.getText();
						} else if (text == 'AnlaegNote') {
							AnlaegNote = new AnlaegNote(parser);
						} else if (text == 'RegisteredFor') {
							RegisteredFor = parser.getText();
						} else if (text == 'RegisteredBy') {
							RegisteredBy = parser.getText();
						} else if (text == 'ProductGroup') {
							ProductGroup = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'FASO consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
        }
	}
	
	public class FAS_TicketDetail {
        @AuraEnabled
		public String replyType {get;set;} 
        @AuraEnabled
		public String DaysBack {get;set;} 
        @AuraEnabled
		public String RequestType {get;set;}
        @AuraEnabled
		public QueryParameter QueryParameter {get;set;} 
        @AuraEnabled
		public List<FASO> FASO {get;set;} 
        @AuraEnabled
		public String NoOfTT {get;set;} 

		public FAS_TicketDetail(System.JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'replyType') {
							replyType = parser.getText();
						} else if (text == 'DaysBack') {
							DaysBack = parser.getText();
						} else if (text == 'RequestType') {
							RequestType = parser.getText();
						} else if (text == 'QueryParameter') {
							QueryParameter = new QueryParameter(parser);
						} else if (text == 'FASO') {
							FASO = new List<FASO>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								FASO.add(new FASO(parser));
							}
						} else if (text == 'NoOfTT') {
							NoOfTT = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'FAS_DetailViewWrapper consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
    public class NoteHistoryCustom{
        @AuraEnabled
        public String changeType{get;set;}
        @AuraEnabled
        public String timestamp{get;set;}
        /*@AuraEnabled
        public String user{get;set;}*/
        @AuraEnabled
        public String comments{get;set;}
        
        public NoteHistoryCustom(String changeType,String timestamp,String comments){
            this.changeType = changeType;
            this.timestamp = timestamp;
            //this.user = user;
            this.comments = comments;
        }
    }
	@AuraEnabled
	public static FAS_TicketDetail parse(String json) {
		return new FAS_TicketDetail(System.JSON.createParser(json));
	}
}