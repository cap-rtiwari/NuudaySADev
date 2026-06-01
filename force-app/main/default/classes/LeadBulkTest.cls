@IsTest
public class LeadBulkTest {
    
    @IsTest
    static void BulktestLead(){
        
        //Test Account Data Creation
        Account acc = TestDataUtil.createAccount(false);
        acc.CVR__c='24978176';
        Insert acc;
        
        //Test Contact Data Creation
        Contact con = TestDataUtil.createContact(true,acc.Id);
        list<Lead> ldList= new list<Lead>();
        
        //Test Lead Data Creation
        for(Integer i=0;i<20;i++)
        {
            Lead ld=TestDataUtil.createLead(false);
            ld.LeadSource = 'Web';
            ld.Lead_Type__c= 'Sales Qualified Lead (SQL)';
            ld.Product_of_Interest__c='Access generelt';
            ld.IoT_Trial_Kit_Required__c=true;
            ld.Assign_using_active_assignment_rule__c=true;
            system.debug('acc.CVR__c :::'+acc.CVR__c);
            ld.Web_CVR__c=acc.CVR__c;
            ld.Web_Email__c=con.Email;
            
            ldList.add(ld);
            
        } //Execute
        
        Test.startTest();
        Insert ldList;
        Test.stopTest();
        
    }
    
}