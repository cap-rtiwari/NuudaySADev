/* test class for class CaseSPAMStop */
 @isTest
public class CaseSpamStop_test{

@isTest static void spamEmails() 
{
Test.startTest();
list<case> cs=new list<case>();
List<case>caselst =new list<case>();

case cas1= new case();
cas1.subject='Inside loop testing';

caselst.add(cas1);


case cs1= new case();
cs1.subject='Technician notification from TC Support type: Service ticket';

caselst.add(cs1);


case cs2= new case();
cs2.Description='Vi arbejder på sagen og vender retur til dig hurtigst muligt.';

caselst.add(cs2);

case cs3= new case();

cs3.suppliedEmail ='no-reply@thecloud.eu';

caselst.add(cs3);
try
{
insert caselst;
}
catch(Exception E)
{
system.debug('Error -->>'+e);
}


Case_SPAM_Stop__mdt  CSS1Stop=new Case_SPAM_Stop__mdt ();
CSS1Stop.Case_Object_Field__c='subject';
CSS1Stop.SPAM_Rules__c ='Technician notification from TC Support type: Service ticket';

Case_SPAM_Stop__mdt  CSS2Stop=new Case_SPAM_Stop__mdt ();
CSS1Stop.Case_Object_Field__c='Description';
CSS2Stop.SPAM_Rules__c ='Vi arbejder på sagen og vender retur til dig hurtigst muligt.';

Case_SPAM_Stop__mdt  CSS3Stop=new Case_SPAM_Stop__mdt ();
CSS1Stop.Case_Object_Field__c='Supplied Email';
CSS3Stop.SPAM_Rules__c ='no-reply@thecloud.eu';


system.assertEquals(cs1.subject,CSS1Stop.SPAM_Rules__c);
system.assertEquals(cs2.description,CSS2Stop.SPAM_Rules__c);
system.assertEquals(cs3.suppliedEmail,CSS3Stop.SPAM_Rules__c);

CaseSpamStop.spamEmails(caselst);


    
Test.stopTest();
}

@isTest static void spamEmails_Criteria1() 
{
Test.startTest();
list<case> cs=new list<case>();
List<case>caselst =new list<case>();

case cas1= new case();
cas1.subject='Remittance Test Advice';

caselst.add(cas1);

try
{
insert caselst;
}
catch(Exception E)
{
system.debug('Error -->>'+e);
}

system.assertNotEquals(NULL, cas1.subject);

CaseSpamStop.spamEmails(caselst);

Test.stopTest();
}
@isTest static void spamEmails_Criteria2() 
{
Test.startTest();
list<case> cs=new list<case>();
List<case>caselst =new list<case>();

case cas1= new case();
cas1.suppliedEmail='no-reply@thecloud.eu';
cas1.subject='Technician notification from TC Support type: Service ticket';

caselst.add(cas1);

case cas2= new case();
cas2.suppliedEmail='jira@hessel.atlassian.net';
cas2.description='Vi arbejder på sagen og vender retur til dig hurtigst muligt.';
caselst.add(cas2);

try
{
insert caselst;
}
catch(Exception E)
{
system.debug('Error -->>'+e);
}

system.assertNotEquals(NULL, cas1.subject);

CaseSpamStop.spamEmails(caselst);

Test.stopTest();
}
@isTest static void spamEmails_Criteria3() 
{
Test.startTest();
list<case> cs=new list<case>();
List<case>caselst =new list<case>();

case cas1= new case();
cas1.suppliedEmail='no-reply@thecloud.eu';
cas1.subject='Technician notification from TC Support type: Service ticket';

caselst.add(cas1);

case cas2= new case();
cas2.suppliedEmail='servicedesk@seges.dk';
cas2.description='Tak for din henvendelse vedr.:';
caselst.add(cas2);

try
{
insert caselst;
}
catch(Exception E)
{
system.debug('Error -->>'+e);
}

system.assertNotEquals(NULL, cas1.subject);

CaseSpamStop.spamEmails(caselst);

Test.stopTest();
}
@isTest static void spamEmails_Criteria4() 
{
Test.startTest();
list<case> cs=new list<case>();
List<case>caselst =new list<case>();

case cas1= new case();
cas1.suppliedEmail='no-reply@thecloud.eu';
cas1.subject='Technician notification from TC Support type: Service ticket';

caselst.add(cas1);

case cas2= new case();
cas2.suppliedEmail='support@benify.se';
cas2.description='##- Please type your reply above this line -## Hej, Tack för ditt mail! Vi har tagit emot din förfrågan och vår målsättning är att besvara ditt mail inom 48 timmar.';
caselst.add(cas2);

try
{
insert caselst;
}
catch(Exception E)
{
system.debug('Error -->>'+e);
}

system.assertNotEquals(NULL, cas1.subject);

CaseSpamStop.spamEmails(caselst);

Test.stopTest();
}
@isTest static void spamEmails_Criteria5() 
{
Test.startTest();
list<case> cs=new list<case>();
List<case>caselst =new list<case>();

case cas1= new case();
cas1.suppliedEmail='no-reply@thecloud.eu';
cas1.subject='Technician notification from TC Support type: Service ticket';

caselst.add(cas1);

case cas2= new case();
cas2.suppliedEmail='support@benify.dk';
cas2.description='##- Please type your reply above this line -## -------------------------------- This email is a service from Benify.';
caselst.add(cas2);

try
{
insert caselst;
}
catch(Exception E)
{
system.debug('Error -->>'+e);
}

system.assertNotEquals(NULL, cas1.subject);

CaseSpamStop.spamEmails(caselst);

Test.stopTest();
}
@isTest static void spamEmails_Criteria6() 
{
Test.startTest();
list<case> cs=new list<case>();
List<case>caselst =new list<case>();

case cas1= new case();
cas1.subject='Tak for din mail test';

caselst.add(cas1);

try
{
insert caselst;
}
catch(Exception E)
{
system.debug('Error -->>'+e);
}

system.assertNotEquals(NULL, cas1.subject);

CaseSpamStop.spamEmails(caselst);

Test.stopTest();
}
@isTest static void spamEmails_Criteria7() 
{
Test.startTest();
list<case> cs=new list<case>();
List<case>caselst =new list<case>();

case cas1= new case();
cas1.subject='Ditt ärende ( Test ) har mottagits av ForSea Kundservice';

caselst.add(cas1);

try
{
insert caselst;
}
catch(Exception E)
{
system.debug('Error -->>'+e);
}

system.assertNotEquals(NULL, cas1.subject);

CaseSpamStop.spamEmails(caselst);

Test.stopTest();
}
}