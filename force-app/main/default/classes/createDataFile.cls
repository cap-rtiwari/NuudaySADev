public with sharing class createDataFile {
    public static void createCsvContact(){
        String csvColumnHeader;
        List<String> csvRowValues = new List<String>();
        List<String> csvRowValuesControl = new List<String>();
        // Get the Map of Schema of Contact SObject
        Map<String, Schema.SObjectField> fieldMap = Contact.sObjectType.getDescribe().fields.getMap();
        System.debug('fieldMap for Contact :'+fieldMap);
        // Get all of the fields on the object
        Set<String> setFieldNames = fieldMap.keySet();
        list<String> lstFieldNames = new List<String>(setFieldNames);
        System.debug('lstFieldNames '+lstFieldNames);
        List<Contact> lstContacts = Database.query('SELECT ' + String.join(lstFieldNames, ',') + ' FROM Contact  where LastName !=\'It- og teleansvarlig\' limit 10000  ');
        System.debug('lstContacts '+lstContacts);
        list<String> lstItem =new list<String>();
    
        
        Map<String, Object> mapObj= new Map<String, Object>();
		String qr='select DeveloperName,QualifiedApiName, DataType, Length  from FieldDefinition  where EntityDefinition.QualifiedApiName = \'Contact\'';
       
        List <FieldDefinition> ctrlStr=Database.query(qr);
         System.debug('ctrlStr :'+ctrlStr);
        Map<String ,String> fieldSet= new Map<String, String>();
        String item='';
        for(FieldDefinition fd :ctrlStr){
            mapObj = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(fd));
			removeAttributes(mapObj);
            mapObj.remove('DurableId');
            mapObj.remove('EntityDefinitionId');
            mapObj.remove('Id');
            item = ''; 
            String str2;
            String str3;
            if(String.valueof(mapObj.get('DataType')).Contains('Lookup') ){
                 str2='text'; 
                 str3=String.valueof(mapObj.get('Length'));
                }
            else if(String.valueof(mapObj.get('DataType')).Contains('Name')){
                str2='text';
                str3=String.valueof(mapObj.get('Length'));
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Record Type')){
                str2='text';
                str3=String.valueof(mapObj.get('Length'));
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Email')){
                str2='text';
                str3=String.valueof(mapObj.get('Length'));
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('URL(255)')){
                str2='text';
                str3=String.valueof(mapObj.get('Length'));
            }
             else if(String.valueof(mapObj.get('DataType')).Contains('Text')){
                str2='text';
                str3=String.valueof(mapObj.get('Length'));
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Address')){
                str2='text';
                str3=String.valueof('1000'); //Setting this type address doesnot have a length
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Picklist')){
                str2='text';
                str3=String.valueof(mapObj.get('Length'));
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Phone')){
                str2='number';
                 //str3=String.valueof(mapObj.get('Length'));
                str3=String.valueof('38');
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Number')){
                str2='number';
                str3=String.valueof(mapObj.get('Length'));
                if(str3=='0')
                {
                 str3=String.valueof('38');   
                }
                System.debug('Data Type ::'+mapObj.get('DataType')+'Length ::'+String.valueof(mapObj.get('Length')));
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Fax')){
                str2='number';
                //str3=String.valueof(mapObj.get('Length'));
                 str3=String.valueof(38);
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Checkbox')){
                str2='boolean';
                str3=String.valueof(0);
                
            }
            else if(String.valueof(mapObj.get('DataType')).equals('Date/Time')){
                str2='timestamp';
                str3=String.valueof(0);
            }
            else if(String.valueof(mapObj.get('DataType')).equals('Date')){
                str2='date';
                str3=String.valueof(0);
            }
          
            else{
                str2=String.valueof(mapObj.get('DataType'));
                str3=String.valueof(mapObj.get('Length'));
            }
            item += String.valueof(mapObj.get('DeveloperName')) +';'+str2 +';'+str3+';'+'00';
            fieldSet.put((String.valueof(mapObj.get('DeveloperName'))),String.valueof(mapObj.get('DataType')));
            csvRowValuesControl.add(String.valueOf(item));
        } 
       // csvRowValuesControl=convertTrappistControl(csvRowValuesControl);
        String controlFile =  String.join(csvRowValuesControl,'\n');
        


        
        
        String objStr = ''; 
        Map<String, Object> m=new Map<String, Object>();
        for(Contact con : lstContacts){	
            m = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(con));
			removeAttributes(m);
            objStr = ''; 
            
            List<Object> temp=m.values();
            temp.remove(0);
            for(String field: fieldSet.keySet()){
               //	System.debug('fieldSet.get(field). ::'+fieldSet.get(field));
               if(fieldSet.get(field)=='Date' &&m.get(field)!= null){
				objStr+=String.valueOf((m.get(field)))+' 00:00:00'+';';                 
                }
                else if(fieldSet.get(field)=='Date/Time'&&m.get(field)!= null){
				objStr+=String.valueOf(m.get(field)).replace('T',' ').replace('+','')+';';
                }
                
                else{
				objStr +=String.valueof(m.get(field))+';';
                }
               
               // System.debug('objStr ::'+objStr);   */ 
            }
            lstItem.add(objStr);  
        }
        System.debug('m ::'+m);
        String dataFile =  String.join(lstItem,'\n');
        
        


         //send email
            Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
            Messaging.EmailFileAttachment attach1 = new Messaging.EmailFileAttachment();
            Messaging.EmailFileAttachment attach2 = new Messaging.EmailFileAttachment();

            blob b;
            if(Test.isRunningTest()) { 
                b = blob.valueOf('Unit.Test');
            } else {
                
                b=Blob.valueOf(controlFile);
            }                        
         
          blob c;
            if(Test.isRunningTest()) { 
                c = blob.valueOf('Unit.Test');
            } else {
                c = Blob.valueOf(dataFile);
            } 
         attach2.setFileName('contact.ctl');
            attach2.setBody(b);
            attach1.setFileName('contact.dat');
            attach1.setBody(c);
            
            message.setFileAttachments(new Messaging.EmailFileAttachment[]{attach1,attach2});
            String[] toAddresses = new String[] {'manb@nuuday.dk'}; 
            message.setToAddresses(toAddresses); 
            message.setSubject('Sample Data for Contact '); 
            message.setHtmlBody('This email Contain sample file for Trappist Data ');
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { message }); 
	}
    
    private static void removeAttributes(Map<String,Object> jsonObj)  {
    for(String key : jsonObj.keySet()) {
        if(key == 'attributes') {
            jsonObj.remove(key);
        } else {
            if(jsonObj.get(key) instanceof Map<String,Object>) {
                removeAttributes((Map<String,Object>)jsonObj.get(key));
            }
            if(jsonObj.get(key) instanceof List<Object>) {
                for(Object listItem : (List<Object>)jsonObj.get(key)) {
                    if(listItem instanceof Map<String,Object>)  {
                        removeAttributes((Map<String,Object>)listItem);
                    }
                }
            }
        }
    }  
}
    
    public static void createCsvContract(){
        String csvColumnHeader;
        List<String> csvRowValues = new List<String>();
        List<String> csvRowValuesControl = new List<String>();
        // Get the Map of Schema of Contract SObject
        Map<String, Schema.SObjectField> fieldMap = Contract.sObjectType.getDescribe().fields.getMap();
        Map<String, Schema.SObjectField> fieldMapContracttermInfo = ContractTermInfo__c.sObjectType.getDescribe().fields.getMap();

        System.debug('fieldMap for Contract :'+fieldMap);
        // Get all of the fields on the object
        Set<String> setFieldNames = fieldMap.keySet();
        list<String> lstFieldNames = new List<String>(setFieldNames);
        System.debug('lstFieldNames '+lstFieldNames);
        List<Contract> lstContracts = Database.query('SELECT ' + String.join(lstFieldNames, ',') + ',Account.KIS_Number__c, Account.CVR__c,Account.UltimateMotherKIS__c, Account.Link_Customer_ID__c'+' FROM Contract   ');
        System.debug('lstContracts '+lstContracts);
        list<String> lstItem =new list<String>();

        
        Map<String, Object> mapObj= new Map<String, Object>();
		String qr='select DeveloperName,QualifiedApiName, DataType, Length  from FieldDefinition  where EntityDefinition.QualifiedApiName = \'Contract\' and  limit 10000 ';
       
        List <FieldDefinition> ctrlStr=Database.query(qr);

         System.debug('ctrlStr :'+ctrlStr);
        Map<String ,String> fieldSet= new Map<String, String>();
        
   
        String item='';
        for(FieldDefinition fd :ctrlStr){
            mapObj = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(fd));
			removeAttributes(mapObj);
            mapObj.remove('DurableId');
            mapObj.remove('EntityDefinitionId');
            mapObj.remove('Id');
            item = ''; 
            String str2;
            String str3;
            if(String.valueof(mapObj.get('DataType')).Contains('Lookup') ){
                 str2='text'; 
                 str3=String.valueof(mapObj.get('Length'));
                }
            else if(String.valueof(mapObj.get('DataType')).Contains('Name')){
                str2='text';
                str3=String.valueof(mapObj.get('Length'));
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Record Type')){
                str2='text';
                str3=String.valueof(mapObj.get('Length'));
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Email')){
                str2='text';
                str3=String.valueof(mapObj.get('Length'));
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('URL(255)')){
                str2='text';
                str3=String.valueof(mapObj.get('Length'));
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Text')){
                str2='text';
                str3=String.valueof(mapObj.get('Length'));
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Address')){
                str2='text';
                str3=String.valueof('1000'); //Setting this type address doesnot have a length
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Picklist')){
                str2='text';
                str3=String.valueof(mapObj.get('Length'));
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Phone')){
                str2='number';
                 //str3=String.valueof(mapObj.get('Length'));
                str3=String.valueof('38');
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Number')){
                str2='number';
                str3=String.valueof(mapObj.get('Length'));
                if(str3=='0')
                {
                 str3=String.valueof('38');   
                }
                System.debug('Data Type ::'+mapObj.get('DataType')+'Length ::'+String.valueof(mapObj.get('Length')));
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Fax')){
                str2='number';
                //str3=String.valueof(mapObj.get('Length'));
                 str3=String.valueof(38);
            }
            else if(String.valueof(mapObj.get('DataType')).Contains('Checkbox')){
                str2='boolean';
                str3=String.valueof(0);
                
            }
            else if(String.valueof(mapObj.get('DataType')).equals('Date/Time')){
                str2='timestamp';
                str3=String.valueof(0);
            }
            else if(String.valueof(mapObj.get('DataType')).equals('Date')){
                str2='date';
                str3=String.valueof(0);
            }
          
            else{
                str2=String.valueof(mapObj.get('DataType'));
                str3=String.valueof(mapObj.get('Length'));
            }
            item += String.valueof(mapObj.get('DeveloperName')) +';'+str2 +';'+str3+';'+'00';
            fieldSet.put((String.valueof(mapObj.get('DeveloperName'))),String.valueof(mapObj.get('DataType')));
            csvRowValuesControl.add(String.valueOf(item));
        } 
       // csvRowValuesControl=convertTrappistControl(csvRowValuesControl);
        System.debug('fieldSet :'+fieldSet);
       //here we are adding other fields such as fieldSet such as Account.KIS_Number__c, Account.CVR__c,Account.UltimateMotherKIS__c, account.Link_Customer_ID__c
        fieldSet.put('Account.KIS_Number__c','Text');
        fieldSet.put('Account.CVR__c','Number');
        fieldSet.put('Account.UltimateMotherKIS__c','Text');
        fieldSet.put('Account.Link_Customer_ID__c','Text');
        System.debug('After adding Custom fieldSet :'+fieldSet);
        //str2: datatype for trappist
        //str3: length of str2
        String csvRowValueAccKis='Account.KIS_Number__c'+';'+'Text' +';'+'50'+';'+'00';
        String csvRowValueAccultCvr='Account.CVR__c'+';'+'Number' +';'+'20'+';'+'00';
        String csvRowValueAccultiKis='Account.UltimateMotherKIS__c'+';'+'Text' +';'+'255'+';'+'00';
        String csvRowValueAccLinkCustId='Account.Link_Customer_ID__c'+';'+'Text' +';'+'50'+';'+'00';
        //Add value to the csvRowValuesControl for Control File 
        csvRowValuesControl.add(csvRowValueAccKis);
        csvRowValuesControl.add(csvRowValueAccultCvr);
        csvRowValuesControl.add(csvRowValueAccultiKis);
        csvRowValuesControl.add(csvRowValueAccLinkCustId);
        String controlFile =  String.join(csvRowValuesControl,'\n');



        
        
        String objStr = ''; 
        Map<String, Object> m=new Map<String, Object>();
        for(Contract con : lstContracts){	
            m = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(con));
			removeAttributes(m);
            objStr = ''; 
            
            List<Object> temp=m.values();
            temp.remove(0);
            for(String field: fieldSet.keySet()){
               //	System.debug('fieldSet.get(field). ::'+fieldSet.get(field));
               if(fieldSet.get(field)=='Date' &&m.get(field)!= null){
				objStr+=String.valueOf((m.get(field)))+' 00:00:00'+';';                 
                }
                else if(fieldSet.get(field)=='Date/Time'&&m.get(field)!= null){
				objStr+=String.valueOf(m.get(field)).replace('T',' ').replace('+','')+';';
                }
                
                else{
				objStr +=String.valueof(m.get(field))+';';
                }
               
               // System.debug('objStr ::'+objStr);   */ 
            }
            lstItem.add(objStr);  
        }
        System.debug('m ::'+m);
        String dataFile =  String.join(lstItem,'\n');
        
        


         //send email
            Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
            Messaging.EmailFileAttachment attach1 = new Messaging.EmailFileAttachment();
            Messaging.EmailFileAttachment attach2 = new Messaging.EmailFileAttachment();

            blob b;
            if(Test.isRunningTest()) { 
                b = blob.valueOf('Unit.Test');
            } else {
                
                b=Blob.valueOf(controlFile);
            }                        
         
          blob c;
            if(Test.isRunningTest()) { 
                c = blob.valueOf('Unit.Test');
            } else {
                c = Blob.valueOf(dataFile);
            } 
         attach2.setFileName('contract.ctl');
            attach2.setBody(b);
            attach1.setFileName('contract.dat');
            attach1.setBody(c);
            
            message.setFileAttachments(new Messaging.EmailFileAttachment[]{attach1,attach2});
            String[] toAddresses = new String[] {'manb@nuuday.dk'}; 
            message.setToAddresses(toAddresses); 
            message.setSubject('Sample Data for Contract '); 
            message.setHtmlBody('This email Contain sample file for Trappist Data ');
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { message }); 
    }
}