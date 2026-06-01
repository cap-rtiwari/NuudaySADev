/************************************************************************************************************************************************************************************************************************************************
Name: CaseSpamStopController
Copyright © 2022 TE Connectivity | Salesforce Instance : C2S Org
=================================================================================================================================================================================================================================================
Purpose: This controller will restrict to create Email to cases which have SPAM conditions in subjects/description/supplied Emails.
=================================================================================================================================================================================================================================================
REQUIREMENT INFORMATION & DEVELOPMENT INFORMATION:                                                           
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
VERSION               AUTHOR                        DATE                  DETAIL                           
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
1.0               Madhuri Sirasani                09/06/2022            Controller      
2.0               Aniruddha C                     13/02/2024            Changes done to accomodate spam criteria check of two fields
**************************************************************************************************/
Public without sharing class CaseSpamStop
{
    /**
     * @param - List of Case records
     * @return - void
     * @description - Method used to validate whether incoming cases are spam or not
     */
    public static void spamEmails(list<case> lstCase)
    {
        Case_SPAM_Stop__mdt rule26 = Case_SPAM_Stop__mdt.getInstance('Rule26');
        Case_SPAM_Stop__mdt rule31 = Case_SPAM_Stop__mdt.getInstance('Rule31');
        Case_SPAM_Stop__mdt rule32 = Case_SPAM_Stop__mdt.getInstance('Rule32');
        Case_SPAM_Stop__mdt rule33 = Case_SPAM_Stop__mdt.getInstance('Rule33');
        Case_SPAM_Stop__mdt rule34 = Case_SPAM_Stop__mdt.getInstance('Rule34');
        Case_SPAM_Stop__mdt rule35 = Case_SPAM_Stop__mdt.getInstance('Rule35');
        Case_SPAM_Stop__mdt rule36 = Case_SPAM_Stop__mdt.getInstance('Rule36');
        Case_SPAM_Stop__mdt rule37 = Case_SPAM_Stop__mdt.getInstance('Rule37');
        Case_SPAM_Stop__mdt rule38 = Case_SPAM_Stop__mdt.getInstance('Rule38');
        Case_SPAM_Stop__mdt rule39 = Case_SPAM_Stop__mdt.getInstance('Rule39');
        Case_SPAM_Stop__mdt rule40 = Case_SPAM_Stop__mdt.getInstance('Rule40');
        Case_SPAM_Stop__mdt rule41 = Case_SPAM_Stop__mdt.getInstance('Rule41');
        Case_SPAM_Stop__mdt rule42 = Case_SPAM_Stop__mdt.getInstance('Rule42');
        Case_SPAM_Stop__mdt rule43 = Case_SPAM_Stop__mdt.getInstance('Rule43');
        List <Case_SPAM_Stop__mdt> lstCaseSpam = new List <Case_SPAM_Stop__mdt>([select id,
                                      developername,
                                      Case_Object_Field__c,
                                      SPAM_Rules__c 
                                      from Case_SPAM_Stop__mdt 
                                      order by developername]);
               
       for(case c:lstCase)           
        { 
            for(Case_SPAM_Stop__mdt css: lstCaseSpam)
            {   
                
                if(css.Case_Object_Field__c== 'Subject'  && (String.isNotBlank(c.subject) && c.subject.containsIgnoreCase(rule26.SPAM_Rules__c) && c.subject.containsIgnoreCase(rule43.SPAM_Rules__c))) {
                   
                    c.addError('SPAM Email condition on:' + '\n Case field : '+ ' ' + css.Case_Object_Field__c+' ' +' '+ '\n Values : '+' ' + rule26.SPAM_Rules__c +', '+ rule43.SPAM_Rules__c); 
                    break; 
                } else if(css.Case_Object_Field__c== 'SubjectStart'  && (String.isNotBlank(c.subject) && c.subject.startsWithIgnoreCase(css.SPAM_Rules__c))) {
                    
                    c.addError('SPAM Email condition on:' + '\n Case field : '+ ' ' + 'Subject'+' ' +' '+ '\n Value : '+' ' + css.SPAM_Rules__c); 
                    break;                   
                } else if(css.Case_Object_Field__c== 'Subject'  && (String.isNotBlank(c.subject) && c.subject.startsWithIgnoreCase(rule31.SPAM_Rules__c) && c.subject.containsIgnoreCase(rule32.SPAM_Rules__c))) {
                
                    c.addError('SPAM Email condition on:' + '\n Case field : '+ ' ' + css.Case_Object_Field__c+' ' +' '+ '\n Values : '+' ' + rule31.SPAM_Rules__c +', '+ rule32.SPAM_Rules__c); 
                    break;                
                } else if(css.Case_Object_Field__c== 'SuppliedEmail' && (String.isNotBlank(c.suppliedemail) && String.isNotBlank(c.subject) && c.suppliedemail.containsIgnoreCase(rule33.SPAM_Rules__c) && c.subject.startsWithIgnoreCase(rule34.SPAM_Rules__c))) {

                    c.addError('SPAM Email condition on:' + '\n Case fields : '+ ' ' + css.Case_Object_Field__c+' , Description'+' ' +' '+ '\n Values : '+' ' + rule33.SPAM_Rules__c +', '+ rule34.SPAM_Rules__c); 
                    break;
                } else if(css.Case_Object_Field__c== 'SuppliedEmail' && (String.isNotBlank(c.suppliedemail) && String.isNotBlank(c.description) && c.suppliedemail.containsIgnoreCase(rule35.SPAM_Rules__c) && c.description.containsIgnoreCase(rule36.SPAM_Rules__c))) {
                    
                    c.addError('SPAM Email condition on:' + '\n Case fields : '+ ' ' + css.Case_Object_Field__c+' , Description'+' ' +' '+ '\n Values : '+' ' + rule35.SPAM_Rules__c +', '+ rule36.SPAM_Rules__c); 
                    break;
                } else if(css.Case_Object_Field__c== 'SuppliedEmail' && (String.isNotBlank(c.suppliedemail) && String.isNotBlank(c.description) && c.suppliedemail.containsIgnoreCase(rule37.SPAM_Rules__c) && c.description.containsIgnoreCase(rule38.SPAM_Rules__c))) {
                    
                    c.addError('SPAM Email condition on:' + '\n Case fields : '+ ' ' + css.Case_Object_Field__c+' , Description'+' ' +' '+ '\n Values : '+' ' + rule37.SPAM_Rules__c +', '+ rule38.SPAM_Rules__c); 
                    break;
                } else if(css.Case_Object_Field__c== 'SuppliedEmail' && (String.isNotBlank(c.suppliedemail) && String.isNotBlank(c.description) && c.suppliedemail.containsIgnoreCase(rule39.SPAM_Rules__c) && c.description.containsIgnoreCase(rule40.SPAM_Rules__c))) {
                    
                    c.addError('SPAM Email condition on:' + '\n Case fields : '+ ' ' + css.Case_Object_Field__c+' , Description'+' ' +' '+ '\n Values : '+' ' + rule39.SPAM_Rules__c +', '+ rule40.SPAM_Rules__c); 
                    break;
                } else if(css.Case_Object_Field__c== 'SuppliedEmail' && (String.isNotBlank(c.suppliedemail) && String.isNotBlank(c.description) && c.suppliedemail.containsIgnoreCase(rule41.SPAM_Rules__c) && c.description.containsIgnoreCase(rule42.SPAM_Rules__c))) {
                    
                    c.addError('SPAM Email condition on:' + '\n Case fields : '+ ' ' + css.Case_Object_Field__c+' , Description'+' ' +' '+ '\n Values : '+' ' + rule41.SPAM_Rules__c +', '+ rule42.SPAM_Rules__c); 
                    break;
                } else if(((css.Case_Object_Field__c== 'Subject')  && (String.isNotBlank(c.subject) && (c.subject.containsIgnoreCase(css.SPAM_Rules__c)) && !c.subject.containsIgnoreCase(rule26.SPAM_Rules__c) && !c.subject.containsIgnoreCase(rule43.SPAM_Rules__c)) ||
                (css.Case_Object_Field__c== 'Description') && (String.isNotBlank(c.description) && (c.description.containsIgnoreCase(css.SPAM_Rules__c)) && !c.description.containsIgnoreCase(rule34.SPAM_Rules__c) && !c.description.containsIgnoreCase(rule36.SPAM_Rules__c) && !c.description.containsIgnoreCase(rule38.SPAM_Rules__c) && !c.description.containsIgnoreCase(rule40.SPAM_Rules__c) && !c.description.containsIgnoreCase(rule42.SPAM_Rules__c)) ||
                (css.Case_Object_Field__c== 'SuppliedEmail') && (String.isNotBlank(c.suppliedemail) && (c.suppliedemail.containsIgnoreCase(css.SPAM_Rules__c)) && !c.suppliedemail.containsIgnoreCase(rule33.SPAM_Rules__c) && !c.suppliedemail.containsIgnoreCase(rule35.SPAM_Rules__c) && !c.suppliedemail.containsIgnoreCase(rule37.SPAM_Rules__c) && !c.suppliedemail.containsIgnoreCase(rule39.SPAM_Rules__c) && !c.suppliedemail.containsIgnoreCase(rule41.SPAM_Rules__c)))) {
                   
                    c.addError('SPAM Email condition on:' + '\n Case field : '+ ' ' + css.Case_Object_Field__c+' ' +' '+ '\n Value : '+' ' + css.SPAM_Rules__c ); 
                    break; 
                }
            }  
        } 
    }  
}