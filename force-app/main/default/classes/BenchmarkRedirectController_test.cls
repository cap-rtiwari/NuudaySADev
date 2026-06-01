@istest
public class BenchmarkRedirectController_test {
    
    static testmethod void testRedirectflow(){
       
        Test.startTest();
     
        Account acc = new Account(Name = 'Account Test123',KIS_Number__c = '123',Segment_Level2__c = 'KA');
        Insert acc;
        
        PageReference pageRef = Page.BenchmarkRedirectionPage; // Add your VF page Name here
        pageRef.getParameters().put('id', acc.id);
        Test.setCurrentPage(pageRef);
        
        Benchmark_Data__c BenchMarkobj = new Benchmark_Data__c();
        BenchMarkobj.Benchmark__c= 'One-1000';
        BenchMarkobj.Parent_Account__c = acc.Id;
        insert BenchMarkobj;
        
        Benchmark_Data__c BenchMarkobj2= new Benchmark_Data__c();
        BenchMarkobj2.Benchmark__c= 'One-100';
        BenchMarkobj2.Default__c = true;
        BenchMarkobj2.Parent_Account__c = acc.Id;
        
        insert BenchMarkobj2;
        
        Contact con = new Contact();
        con.FirstName = 'FirstName';
        con.LastName = 'LastName';
        con.Email = 'LastName@test.com';
        con.AccountId = acc.Id;
        con.Phone = '1234566788';
        insert con;
        
        //User atmuser = [Select id from User where IsActive = true and Profile.Name = 'System Administrator' limit 1];
        Profile profile = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR LIMIT 1];
        User atmuser = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profile.Id, null)[0];
        AccountteamMember atm = new AccountteamMember();
        atm.UserId = atmuser.id;
        atm.AccountId = acc.id;
        atm.TeamMemberRole = System.Label.Default_member_role;//'Account manager TDC';
        insert atm;
        
        
        ApexPages.StandardController ctrl = new ApexPages.StandardController(acc);
        BenchmarkRedirectController obj = new BenchmarkRedirectController(ctrl);
        PageReference p = new PageReference('home/home.jsp');
        obj.SelectedBenchmark = 'One-100';
        BenchmarkRedirectController.accountTeamWrapper b= new BenchmarkRedirectController.accountTeamWrapper();
        
        obj.Preview();
        obj.EditSelection();
        obj.Report();
        
        Test.stopTest();  
        
    }    
    
}