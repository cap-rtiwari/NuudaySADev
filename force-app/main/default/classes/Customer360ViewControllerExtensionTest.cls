/**
 * Test class for Customer360ViewControllerExtension
 * Last Modified by : Uday Kumar - Changed the User creation from getting user from database
 * Last Modified Date: 29thOct 2020 by : Manas Berhera - Changed the Head_segment__c Value with the Segment_level2__c
 */
@isTest
private class Customer360ViewControllerExtensionTest
{

    static testMethod void queryRevenueTopLevel()
        {
            // Create test data
      Account_Team_Permissions__c accountTeamPermission = new Account_Team_Permissions__c();
      accountTeamPermission.Opportunity_Permission__c = 'Edit';
      accountTeamPermission.Name = 'Test Manager';
      insert accountTeamPermission;
           
      revenue_top_level_copy__x revenueTopLevel = new revenue_top_level_copy__x();
      revenueTopLevel.AktuelModerKISNummer__c = '12';
            revenueTopLevel.Kisnavn__c = 'Test name';
            revenueTopLevel.KISNummer__c = '0988977';
            revenueTopLevel.ModerKisNavn__c = '0988978';
            revenueTopLevel.Periode__c = 20160201;
            revenueTopLevel.Roaming__c = 'Roaming';
            revenueTopLevel.SalesforceForline__c = 'Mobil';
            revenueTopLevel.Segment__c = 'KISS';
            revenueTopLevel.SegmentNiveau5__c = 'Erhverv';
            revenueTopLevel.Taeller__c = 1;
            revenueTopLevel.ValueLocal__c = 33;
      
      // Erhverv row
      Customer360ViewControllerExtension.Row internetRow = new Customer360ViewControllerExtension.Row('Internet');
      internetRow.columnValueMap = new Map<String, Double>{
        '1' => 2,
        '2' => 3,
        'Q1 - 2016' => 9
      };
      
      // NetDesign row
      Customer360ViewControllerExtension.Row kompetenceRow = new Customer360ViewControllerExtension.Row('Kompetence');
      kompetenceRow.columnValueMap = new Map<String, Double>{
        '1' => 2,
        '2' => 3
      };
      
      // Roaming row
      Customer360ViewControllerExtension.Row roamingRow = new Customer360ViewControllerExtension.Row('Roaming');
      roamingRow.columnValueMap = new Map<String, Double>{
        '1' => 4,
        '2' => 5
      };
      
      List<String> periodList = new List<String>{'1', '2', 'Q1 - 2016'}; // TODO THIS SHOULD BE POPULATED BY CONTROLLERS MEtHOD
      Map<String, List<String>> periodMap = new Map<String, List<String>> {
        '1' => new List<String>{'ValueLocal__c'},
        '2' => new List<String>{'ValueLocal__c'},
        'Q1 - 2016' => new List<String>{'ValueLocal__c'}
      };
      
      Customer360ViewControllerExtension.aggregatedSobjectMap.put('Internet', internetRow);
      Customer360ViewControllerExtension.aggregatedSobjectMap.put('Kompetence', kompetenceRow);
       
       
      Account testAccount = new Account();
      testAccount.Name = 'Test Account 01';
      testAccount.KIS_Number__c = '333';
      testAccount.Segment_Level2__c = 'B';
      testAccount.Segment_Type__c = 'AAAA';
      insert testAccount;
       
      // Call remoting method
      Customer360ViewControllerExtension.getRevenueTopLevel(testAccount.id,
        'revenue_top_level_copy__x',
        new Map<String, List<String>>{
            'KISNummer__c' => new List<String>{'0988977'}
        }, // Map<String, List<String>> queryCriteriaMap
                'revenueTable' // String targetId
      );
      
      // Call revenue top level aggregation
      Customer360ViewControllerExtension.aggregateSobject(
        Customer360ViewControllerExtension.aggregatedSobjectMap,
        revenueTopLevel,
        new List<String>{'SegmentNiveau5__c',   'SalesforceForLine__c'},
        periodList,
        periodMap,
        -1
      );
      
      // Call aggregateTopLevelRoaming
      Customer360ViewControllerExtension.aggregateTopLevelRoaming(
        roamingRow,
        revenueTopLevel,
        'Q1 - 2016'
      );
    }


    static testMethod void queryRevenueSecondLevelByRevenue()
    {
        // Create test data
      Art_JOIN__x artJoin = new Art_JOIN__x();
      artJoin.Taeller__c = 1;
      artJoin.ArtKey__c = 1;
      artJoin.artNiveauNavn11Niv__c = 'A';
      artJoin.artNiveauNavn12Niv__c = 'AB';
      artJoin.artNiveauNavn13Niv__c = 'ABC';
      artJoin.artNiveauNavn14Niv__c = 'ABCD';
          
      Prodtje_JOIN__x productJoin = new Prodtje_JOIN__x();
      productJoin.Taeller__c = 2;
      productJoin.ProdTjenKey__c = 2;
      productJoin.prodtjeNiveauNavn1Niv__c = 'E';
      productJoin.prodtjeNiveauNavn2Niv__c = 'EF';
      productJoin.prodtjeNiveauNavn3Niv__c = 'EFG';
      productJoin.prodtjeNiveauNavn4Niv__c = 'EFGH';
      
      revenue_2_level_copy__x revenue2Level = new revenue_2_level_copy__x();
      revenue2Level.AktuelModerKisNummer__c = '324234';
        revenue2Level.Segment__c = 'KISS';
        revenue2Level.SegmentNiveau5__c = 'Erhverv';
        revenue2Level.ValueLocal__c = 34;
        revenue2Level.KisNavn__c = 'Test name';
        revenue2Level.Kisnummer__c = '0988977';
        revenue2Level.ModerKisNavn__c = 'Test mother name';
        revenue2Level.Periode__c = 20160201; // TODO THIS SHOULD BE DYNAMIC, OTHERWISE IT'LL STOP WORKING IN FUTURE
        revenue2Level.ArtKey__r = artJoin;
        revenue2Level.ProdTjeKey__r = productJoin;
      
      // Erhverv row
      Customer360ViewControllerExtension.Row internetRow = new Customer360ViewControllerExtension.Row('Internet');
      internetRow.columnValueMap = new Map<String, Double>{
        '1' => 2,
        '2' => 3,
        'Q1 - 2016' => 9
      };
      
      // NetDesign row
      Customer360ViewControllerExtension.Row kompetenceRow = new Customer360ViewControllerExtension.Row('Kompetence');
      kompetenceRow.columnValueMap = new Map<String, Double>{
        '1' => 2,
        '2' => 3
      };
      
      // Roaming row
      Customer360ViewControllerExtension.Row roamingRow = new Customer360ViewControllerExtension.Row('Roaming');
      roamingRow.columnValueMap = new Map<String, Double>{
        '1' => 4,
        '2' => 5
      };
      
      List<String> periodList = new List<String>{'1', '2', 'Q1 - 2016'};

      Map<String, List<String>> revenue2ColumnMap = new Map<String, List<String>>();
        for(String periodLabel : periodList) {
            revenue2ColumnMap.put(periodLabel, new List<String>{'ValueLocal__c'});
        }
      
      Customer360ViewControllerExtension.aggregatedSobjectMap.put('Internet', internetRow);
      Customer360ViewControllerExtension.aggregatedSobjectMap.put('Kompetence', kompetenceRow);
        
      // Call remoting method
      Customer360ViewControllerExtension.getRevenueSecondLevel(
        'revenue_2_level_copy__x',
        new Map<String, List<String>>{
                'KISNummer__c' => new List<String>{'0988977'},
                'ArtNiveau14__c' => new List<String>{'Internet'}
            }, // Map<String, List<String>> queryCriteriaMap
            'ArtNiveau14__c', // String aggregateBy
                'revenueTableInternet' // String targetId
      );
      
      // Call aggregateTopLevel
      Customer360ViewControllerExtension.aggregateSobject(
        Customer360ViewControllerExtension.aggregatedSobjectMap,
        revenue2Level,
        new List<String>{
                'ArtKey__r.artNiveauNavn11Niv__c',
                'ArtKey__r.artNiveauNavn12Niv__c',
                'ArtKey__r.artNiveauNavn13Niv__c',
                'ArtKey__r.artNiveauNavn14Niv__c'
            },
        periodList,
        revenue2ColumnMap,
        -1
      );
  }
  
  
  static testMethod void queryRevenueSecondLevelByProduct()
    {
        // Create test data
      Art_JOIN__x artJoin = new Art_JOIN__x();
      artJoin.Taeller__c = 1;
      artJoin.ArtKey__c = 1;
      artJoin.artNiveauNavn11Niv__c = 'A';
      artJoin.artNiveauNavn12Niv__c = 'AB';
      artJoin.artNiveauNavn13Niv__c = 'ABC';
      artJoin.artNiveauNavn14Niv__c = 'ABCD';
          
      Prodtje_JOIN__x productJoin = new Prodtje_JOIN__x();
      productJoin.Taeller__c = 2;
      productJoin.ProdTjenKey__c = 2;
      productJoin.prodtjeNiveauNavn1Niv__c = 'E';
      productJoin.prodtjeNiveauNavn2Niv__c = 'EF';
      productJoin.prodtjeNiveauNavn3Niv__c = 'EFG';
      productJoin.prodtjeNiveauNavn4Niv__c = 'EFGH';
      
      revenue_2_level_copy__x revenue2Level = new revenue_2_level_copy__x();
      revenue2Level.AktuelModerKisNummer__c = '324234';
        revenue2Level.Segment__c = 'KISS';
        revenue2Level.SegmentNiveau5__c = 'Erhverv';
        revenue2Level.ValueLocal__c = 34;
        revenue2Level.KisNavn__c = 'Test name';
        revenue2Level.Kisnummer__c = '0988977';
        revenue2Level.ModerKisNavn__c = 'Test mother name';
        revenue2Level.Periode__c = 20160201;
        revenue2Level.ArtKey__r = artJoin;
        revenue2Level.ProdTjeKey__r = productJoin;
      
      // Erhverv row
      Customer360ViewControllerExtension.Row internetRow = new Customer360ViewControllerExtension.Row('Internet');
      internetRow.columnValueMap = new Map<String, Double>{
        '1' => 2,
        '2' => 3,
        'Q1 - 2016' => 9
      };
      
      List<String> periodList = new List<String>{'1', '2', 'Q1 - 2016'};
      
      Map<String, List<String>> revenue2ColumnMap = new Map<String, List<String>>();
        for(String periodLabel : periodList) {
            revenue2ColumnMap.put(periodLabel, new List<String>{'ValueLocal__c'});
        }
      
      Customer360ViewControllerExtension.aggregatedSobjectMap.put('Internet', internetRow);
        
      // Call remoting method
      Customer360ViewControllerExtension.getRevenueSecondLevel(
        'revenue_2_level_copy__x',
        new Map<String, List<String>>{
                'KISNummer__c' => new List<String>{'0988977'},
                'ProduktTjenesteNiveau2__c' => new List<String>{'Internet'}
            }, // Map<String, List<String>> queryCriteriaMap
            'ProduktTjenesteNiveau2__c', // String aggregateBy
                'revenueTableInternet' // String targetId
      );
      
      // Call aggregateTopLevel
      Customer360ViewControllerExtension.aggregateSobject(
        Customer360ViewControllerExtension.aggregatedSobjectMap,
        revenue2Level,
        new List<String>{
                'ProdTjeKey__r.prodtjeNiveauNavn2Niv__c',
                'ProdTjeKey__r.prodtjeNiveauNavn3Niv__c',
                'ProdTjeKey__r.prodtjeNiveauNavn4Niv__c'
            },
        periodList,
        revenue2ColumnMap,
        -1
      );
  }


  static testMethod void checkAccessRightsForAdmin()
    {
        Account testAccount = new Account();
      testAccount.Name = 'Test Account 01';
      testAccount.KIS_Number__c = '333';
      testAccount.Segment_Level2__c = 'B';
      testAccount.Segment_Type__c = 'AAAA';
      insert testAccount;
      
      PageReference pageRef = Page.Customer360View;
      Test.setCurrentPage(pageRef);
      Customer360ViewControllerExtension extension = new Customer360ViewControllerExtension(
        new ApexPages.StandardController(testAccount)
      );
                    
  }

    
    static testMethod void checkAccessRightsForBusinessSolutions()
    {
      
    Account testAccount = new Account();
    testAccount.Name = 'Test Account 01';
    testAccount.KIS_Number__c = '333';
    testAccount.Segment_Level2__c = 'B';
    testAccount.Segment_Type__c = 'AAAA';
    insert testAccount;
     
 	 List<User> testUsersList= TestDataUtil.getUsers(1,null,Dictionary.PROFILE_NAME_TDC_STANDARD_USER, null);   
      
        try{
      System.runAs(testUsersList[0]) {
            PageReference pageRef = Page.Customer360View;
        Test.setCurrentPage(pageRef);
        Customer360ViewControllerExtension extension = new Customer360ViewControllerExtension(
            new ApexPages.StandardController(testAccount)
        );
        }
           }catch(Exception e){
            system.debug('There is an Error' + e.getMessage());
        }
    }

    static testMethod void checkAccessRightsForTeamMember()
    {
       
        // Create test data
        Account testAccount = new Account();
    testAccount.Name = 'Test Account 01';
    testAccount.KIS_Number__c = '333';
    testAccount.Segment_Level2__c = 'SEL';
    testAccount.Segment_Type__c = 'AAAA';
    insert testAccount;
    
        //getting the user from data base
    List<User> testUsersList= TestDataUtil.getUsers(1,'BS_Sales_Rep_TAM',Dictionary.PROFILE_NAME_TDC_STANDARD_USER, null);   
    
    Account_Team_Permissions__c accountTeamPermission = new Account_Team_Permissions__c();
    accountTeamPermission.Opportunity_Permission__c = 'Edit';
    accountTeamPermission.Name = 'Test Manager';
    insert accountTeamPermission;
    
    List<AccountTeamMember> accountTeamMemberList = new List<AccountTeamMember>();
    
    AccountTeamMember accountTeamMember1 = new AccountTeamMember();
    accountTeamMember1.AccountId = testAccount.Id;
    accountTeamMember1.UserId = UserInfo.getUserId();
    accountTeamMember1.TeamMemberRole = 'Test Role';
    accountTeamMemberList.add(accountTeamMember1);
    
        try{
    AccountTeamMember accountTeamMember2 = new AccountTeamMember();
    accountTeamMember2.AccountId = testAccount.Id;
    accountTeamMember2.UserId = testUsersList[0].Id;
    accountTeamMember2.TeamMemberRole = 'Test Manager';
    accountTeamMemberList.add(accountTeamMember2);
    
    insert accountTeamMemberList;    
    
        System.runAs(testUsersList[0]) {
            PageReference pageRef = Page.Customer360View;
        Test.setCurrentPage(pageRef);
        Customer360ViewControllerExtension extension = new Customer360ViewControllerExtension(
            new ApexPages.StandardController(testAccount)
        );
        }
        }catch(Exception e){
            system.debug('There is an Error' + e.getMessage());
        }
    }
   
    static testMethod void checkAccessRightsForRoleAbove()
    {
        // Create test data
        UserRole parentRole = new UserRole();
    parentRole.Name = 'ParentRole01';
    parentRole.DeveloperName = 'ParentRole01';
    insert parentRole;
    
    UserRole childRole = new UserRole();
    childRole.Name = 'ChildRole01';
    childRole.DeveloperName = 'ChildRole01';
    childRole.ParentRoleId = parentRole.Id;
    insert childRole;
  
   List<User> testUsersList1= TestDataUtil.getUsers(1, childRole.Name,Dictionary.PROFILE_NAME_TDC_STANDARD_USER, null);   
   List<User> testUsersList2= TestDataUtil.getUsers(1, parentRole.Name,Dictionary.PROFILE_NAME_TDC_STANDARD_USER, null);   
   
        try{
        System.runAs(testUsersList2[0]) {
            
            Account testAccount = new Account();
        testAccount.Name = 'Test Account 01';
        testAccount.KIS_Number__c = '333';
        testAccount.Segment_Level2__c = 'SEL';
        testAccount.Segment_Type__c = 'AAAA';
        testAccount.ownerid=testUsersList2[0].id;
        insert testAccount;
            
            Account_Team_Permissions__c accountTeamPermission = new Account_Team_Permissions__c();
        accountTeamPermission.Opportunity_Permission__c = 'Edit';
        accountTeamPermission.Name = 'Test Manager';
        insert accountTeamPermission;
        
        AccountTeamMember accountTeamMember = new AccountTeamMember();
        accountTeamMember.AccountId = testAccount.Id;
        accountTeamMember.UserId = testUsersList1[0].Id;
        accountTeamMember.TeamMemberRole = 'Test Manager';
        insert accountTeamMember;
            
            PageReference pageRef = Page.Customer360View;
        Test.setCurrentPage(pageRef);
        Customer360ViewControllerExtension extension = new Customer360ViewControllerExtension(
            new ApexPages.StandardController(testAccount)
        );
        
            System.assertEquals(Customer360ViewControllerExtension.translateMonthToDanish('01'),Label.Month_January);
            System.assertEquals(Customer360ViewControllerExtension.translateMonthToDanish('02'),Label.Month_February);
            System.assertEquals(Customer360ViewControllerExtension.translateMonthToDanish('03'),Label.Month_March);
            System.assertEquals(Customer360ViewControllerExtension.translateMonthToDanish('04'),Label.Month_April);
            System.assertEquals(Customer360ViewControllerExtension.translateMonthToDanish('05'),Label.Month_May);
            System.assertEquals(Customer360ViewControllerExtension.translateMonthToDanish('06'),Label.Month_June);
            System.assertEquals(Customer360ViewControllerExtension.translateMonthToDanish('07'),Label.Month_July);
            System.assertEquals(Customer360ViewControllerExtension.translateMonthToDanish('08'),Label.Month_August);
			      System.assertEquals(Customer360ViewControllerExtension.translateMonthToDanish('09'),Label.Month_September);
			      System.assertEquals(Customer360ViewControllerExtension.translateMonthToDanish('10'),Label.Month_October);
            System.assertEquals(Customer360ViewControllerExtension.translateMonthToDanish('11'),Label.Month_November);
            System.assertEquals(Customer360ViewControllerExtension.translateMonthToDanish('12'),Label.Month_December);
        }
          }catch(Exception e){
            system.debug('There is an Error' + e.getMessage());
        }
    }
    
    
    static testMethod void testCalculatingPeriod()
    {
        Customer360ViewControllerExtension.calculatePeriodLabel(20160201);
        
        Customer360ViewControllerExtension.calculatePeriodLabel(20160501);
        
        Customer360ViewControllerExtension.calculatePeriodLabel(20170801);
        
        Customer360ViewControllerExtension.calculatePeriodLabel(20151101);
    }
    

    static testMethod void queryInstalledBase()
    {
        // Create test data
      InstalledBase__x installedBaseTest = new InstalledBase__x();
    installedBaseTest.Afgang_Ekstern__c = 3;
    installedBaseTest.Afgang_Intern__c = 4;
    installedBaseTest.Antal__c = 3;
    installedBaseTest.KisDatterKisIdent__c = '67890';
    installedBaseTest.Periode__c = 201601;
    installedBaseTest.ProductCategory__c = 'Erhverv';
    installedBaseTest.TopLevel__c = 'Internet';
    installedBaseTest.SecondLevel__c = 'Broadband';
    installedBaseTest.Taeller__c = 1;
    installedBaseTest.Tilgang_Ekstern__c = 2;
    installedBaseTest.Tilgang_Intern__c = 9;
    
    // Erhverv row
    Customer360ViewControllerExtension.Row erhvervRow = new Customer360ViewControllerExtension.Row('Erhverv');
    erhvervRow.columnValueMap = new Map<String, Double>{
        'Number' => 2,
        'Input' => 3,
        'Output' => 9
    };
      
      List<String> columnList = new List<String>{'Number', 'Input', 'Output'};
      Map<String, List<String>> columnMap = new Map<String, List<String>> {
        'Number' => new List<String>{'Antal__c'},
        'Input' => new List<String>{'Afgang_Ekstern__c', 'Afgang_Intern__c'},
        'Output' => new List<String>{'Tilgang_Ekstern__c', 'Tilgang_Intern__c'}
      };
      
      Customer360ViewControllerExtension.aggregatedSobjectMap.put('Erhverv', erhvervRow);
        
      // Call remoting method
      Customer360ViewControllerExtension.getInstalledBase(
        'InstalledBase__x',
        new Map<String, List<String>>{
            'KisDatterKisIdent__c' => new List<String>{'0988977'}  // Map<String, List<String>> queryCriteriaMap
        },
            'installedBaseTable' // String targetId
      );
      
      // Call revenue top level aggregation
      Customer360ViewControllerExtension.aggregateSobject(
        Customer360ViewControllerExtension.aggregatedSobjectMap,
        installedBaseTest,
        new List<String>{'ProductCategory__c',  'TopLevel__c', 'SecondLevel__c'},
        columnList,
        columnMap,
        1
      );
    }
    
    
    static testMethod void queryTraffic()
    {
        // Create test data
      Traffic_Result__x trafficTest = new Traffic_Result__x();
    trafficTest.Data_MB__c = '3';
    trafficTest.Oevrige_Antal__c = '4';
    trafficTest.Voice__c = 3;
    trafficTest.Roaming_Data_MB__c = '6';
    trafficTest.Roaming_Oevrige_Antal__c = '6';
    trafficTest.Roaming_Voice__c = 6;
    trafficTest.KisDatterKisIdent__c = '67890';
    trafficTest.AarMaaned__c = 201601;
    trafficTest.Trafiktype__c = 'FastNet';
    trafficTest.Produkt__c = 'IN - Trafik Afgående';
    trafficTest.ID__c = 1;
    
    // Erhverv row
    Customer360ViewControllerExtension.Row fastnetRow = new Customer360ViewControllerExtension.Row('FastNet');
    fastnetRow.columnValueMap = new Map<String, Double>{
        'Voice' => 2,
        'Data' => 3,
        'Other' => 9,
        'Roaming voice' => 7,
        'Roaming data' => 7,
        'Roaming other' => 7
    };
      
      List<String> columnList
            = new List<String>{'Voice', 'Data', 'Other', 'Roaming voice', 'Roaming data', 'Roaming other'};
      Map<String, List<String>> columnMap = new Map<String, List<String>> {
        'Voice' => new List<String>{'Voice__c'},
        'Data' => new List<String>{'Data_MB__c'},
        'Other' => new List<String>{'Oevrige_Antal__c'},
        'Roaming voice' => new List<String>{'Roaming_Voice__c'},
        'Roaming data' => new List<String>{'Roaming_Data_MB__c'},
        'Roaming other' => new List<String>{'Roaming_Oevrige_Antal__c'}
      };
      
      Customer360ViewControllerExtension.aggregatedSobjectMap.put('FastNet', fastnetRow);
      
      // Call remoting method
      Customer360ViewControllerExtension.getTraffic(
        'Traffic_Result__x',
        new Map<String, List<String>>{
            'KisDatterKisIdent__c' => new List<String>{'0988977'}  // Map<String, List<String>> queryCriteriaMap
        },
            'trafficTable' // String targetId
      );
      
      // Call revenue top level aggregation
      Customer360ViewControllerExtension.aggregateSobject(
        Customer360ViewControllerExtension.aggregatedSobjectMap,
        trafficTest,
        new List<String>{'Trafiktype__c',   'Produkt__c'},
        columnList,
        columnMap,
        1
      );
    }


    static testMethod void queryDebitor()
    {
        // Create test data
      NWCDebitor__x debitorTest = new NWCDebitor__x();
    debitorTest.OpenAmount__c = 3;
    debitorTest.NotDue__c = 4;
    debitorTest.DueUnder90__c = 3;
    debitorTest.DueOver90__c = 6;
    debitorTest.DatterKisIdent__c = '67890';
    debitorTest.Beholdningsdato__c = '2016-01-12';
    debitorTest.Enhed__c = 'Erhverv';
    debitorTest.ID__c = 1;
    
    // Erhverv row
    Customer360ViewControllerExtension.Row erhvervRow = new Customer360ViewControllerExtension.Row('Erhverv');
    erhvervRow.columnValueMap = new Map<String, Double>{
        'Holdings' => 2,
        'Not due' => 3,
        'Due under 90' => 9,
        'Due over 90' => 7
    };
      
      List<String> columnList
            = new List<String>{'Holdings', 'Not due', 'Due under 90', 'Due over 90'};
      Map<String, List<String>> columnMap = new Map<String, List<String>> {
        'Holdings' => new List<String>{'OpenAmount__c'},
        'Not due' => new List<String>{'NotDue__c'},
        'Due under 90' => new List<String>{'DueUnder90__c'},
        'Due over 90' => new List<String>{'DueOver90__c'}
      };
      
      Customer360ViewControllerExtension.aggregatedSobjectMap.put(erhvervRow.Label, erhvervRow);
        
      // Call remoting method
      Customer360ViewControllerExtension.getDebitor(
        'NWCDebitor__x',
        new Map<String, List<String>>{
            'DatterKisIdent__c' => new List<String>{'0988977'}  // Map<String, List<String>> queryCriteriaMap
        },
            'debitorTable' // String targetId
      );
      
      // Call revenue top level aggregation
      Customer360ViewControllerExtension.aggregateSobject(
        Customer360ViewControllerExtension.aggregatedSobjectMap,
        debitorTest,
        new List<String>{'Enhed__c'},
        columnList,
        columnMap,
        1
      );
    }
}