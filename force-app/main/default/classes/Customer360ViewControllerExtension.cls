/**
 *  Customer 360 view controller extension
 *  Provides extra access control logic and exposes external objects t
 * o the page
 * Modified By      Modified Date       Purpose
 * Varsha Senapati   05/Feb/2018        To give 360 view access to ES: Sales Rep, Mobil for all accounts with Head Segment as Enterprise Solution 
 *  Manas Behera     29/Oct/2020        Changing the Head_Segment__c to Segment_Level2__c  : https://jira.tdc.dk/browse/SFT-4144
 */
global without sharing class Customer360ViewControllerExtension
{
    /* Class variables */
    public static Map<String, Row> aggregatedSobjectMap = new Map<String, Row>();
    public static Double sTotal = 0.0;

    /* Inner class used as a container for data used to draw table on the page */
    global class Table
    {
        public String Id    { get; set; }
        public List<String> headerLabels    { get; set; }
        public Map<String, Row> tableData   { get; set; }
        public Row roamingData  { get; set; }
        public Map<String, List<String>> queryCriteriaMap   { get; set; }
        public String objectApiName { get; set; }
    }
    

    /**
     *  Inner class used as a container for data used to draw single row of a table.
     *  Also holds references to child rows in hierarchy structure
     */
    global class Row
    {
        public String Label { get; set; }
        public Map<String, Double> columnValueMap   { get; set; }
        public Map<String, Row> childRowMap { get; set; }
        
        /* Constructor */
        public Row(String inputLabel)
        {
            Label = inputLabel;
            columnValueMap = new Map<String, Double>();
            childRowMap = new Map<String, Row>();
        }
        
        /* Method inserts input row as a child of this row */
        public void add(Row inputChildRow)
        {
            // Store inputChildRowMap into childRowMap
            childRowMap.put(inputChildRow.Label, inputChildRow);
            // Aggregate child row's values to this parent
            for(String periodLabel : inputChildRow.columnValueMap.keySet()) {
                if(!columnValueMap.containsKey(periodLabel)) {
                    columnValueMap.put(periodLabel, 0);
                    System.debug('Here is the Row'+inputChildRow);
                    System.debug('Here is the Row total'+Label);
                }
                Double tempValue = columnValueMap.get(periodLabel);
                tempValue += inputChildRow.columnValueMap.get(periodLabel);
                columnValueMap.put(periodLabel, tempValue);
                 System.debug('Here is the total tempValue'+tempValue );
                //if(inputChildRow.Label == 'Netdesign' && (periodLabel.contains('Q1') ||  periodLabel.contains('Q2') || periodLabel.contains('Q3') || periodLabel.contains('Q4')))
              // {
               //sum = sum + tempValue;
               //sum++;
              // }
              
            }
        }
    }
    
    
    /* Variables binded with page */
    public Boolean contentIsRendered    { get; set; }
    

    /* Other variables */
    private Account currentAccount;
    

    /**
     *  Main class constructor - resolves if user has access to Customer 360 view content
     */
    public Customer360ViewControllerExtension(ApexPages.StandardController controller)
    {
        System.debug('Entering Customer360ViewControllerExcension constructor.');
        
        // Populate list of fields to be added to standard controller
        List<String> fieldsToAddList = new List<String>();
        fieldsToAddList.add(String.valueOf(Account.KIS_Number__c));
        fieldsToAddList.add(String.valueOf(Account.Segment_Level2__c));
        fieldsToAddList.add(String.valueOf(Account.Account_Owner_Role__c));
        if(!Test.isRunningTest()) {
            controller.addfields(fieldsToAddList);
        }
        
        // Get current account record
        currentAccount = (Account) controller.getRecord();
        
        // Check if user has access to Customer 360 View content
        contentIsRendered = userHasAccess(currentAccount.Id, currentAccount.Segment_Level2__c);
        if(contentIsRendered == false) {
            // Display message informing user that he/she doesn't have access
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, Label.AccessDeniedMessage));
        }
    }
    

    /**
     *  Evaluates user agains custom access rules
     *  input:  accountId - ID of account record the user is viewing
     *                  Segment_Level2__c - value of Segment_Level2__c field of current account record
     *  output: boolean - true if user is granted access
     */
    private boolean userHasAccess(Id accountId, String segmentLevel2)
    {
        Boolean userHasAccess = false;
        
        for (ESSalesRepSameRole360ViewAccess__c customSetting : ESSalesRepSameRole360ViewAccess__c.getAll().values()) {
            if (UserInfo.getUserRoleId()!= null){
                if (UserInfo.getUserRoleId().contains(customSetting.Name) ) {
                    if(UserInfo.getUserRoleId().contains(currentAccount.Account_Owner_Role__c)){
                        userhasAccess=true;
                    }
                } 
            } 
        }
        
        
        for (ESMobil360ViewAccess__c customSettingMobil : ESMobil360ViewAccess__c.getAll().values()) {
            if (UserInfo.getUserRoleId()!= null){
                if (UserInfo.getUserRoleId().contains(customSettingMobil.Name)) {
                    if(currentAccount.Segment_Level2__c == 'KA'){
                        userhasAccess=true;
                    } 
                }
            } 
        }
            
        if(GlobalConfig__c.getInstance().Override_C360V_security__c) {
            // If custome setting is checked, grant access
            userHasAccess = true;
        }
        else {
            // Get map of profile IDs indexed by name
            Set<Id> adminProfileSet = new Set<Id>();
            //Id tdcStandardProfileId;
            set<String> tdcStandardProfileIdSet =  new set<String>();
            for(Profile profileRecord : [SELECT Id, Name, PermissionsAuthorApex FROM Profile
                WHERE (UserType = :STANDARD_USER_TYPE AND PermissionsAuthorApex = true)
                OR (Name = :PROFILE_STANDARD OR Name = :PROFILE_SALES_USER OR Name = :PROFILE_IN_OUTBOUND)])
            {
                if(profileRecord.PermissionsAuthorApex == true) {
                    adminProfileSet.add(profileRecord.Id);
                }
                //else if(profileRecord.Name == PROFILE_STANDARD) {
                else if(profileRecord.Name == PROFILE_STANDARD || profileRecord.Name == PROFILE_SALES_USER || profileRecord.Name == PROFILE_IN_OUTBOUND){
                    tdcStandardProfileIdSet.add(profileRecord.Id);
                    system.debug('tdcStandardProfileIdSet::'+tdcStandardProfileIdSet);
                }
            }
            system.debug('tdcStandardProfileIdSet:finally:'+tdcStandardProfileIdSet);
            system.debug('UserInfo.getProfileId():::'+UserInfo.getProfileId());
            if(adminProfileSet.contains(UserInfo.getProfileId()))
            {
                system.debug('making true*****');
                // Grant access to users with admin profile
                userHasAccess = true; 
            }
            else if([SELECT count() FROM PermissionSetAssignment
                WHERE AssigneeId = :UserInfo.getUserId()
                AND PermissionSet.Name = :REPORTING_PERMISSION_SET] == 1) {
                // Grant access to users with access override permission set
                userHasAccess = true;
            }
            else
            {
                if(segmentLevel2 == SEGMENTLEVEL2_B || segmentLevel2 == SEGMENTLEVEL2_SEL) {
                    //if(UserInfo.getProfileId() == tdcStandardProfileId) {
                    if(tdcStandardProfileIdSet.contains(UserInfo.getProfileId())){

                        // Grant access to users with standard profile for above two segments
                        userHasAccess = true;
                    }
                }
                else {
                    // Get list of account team member roles corresponding to a sales role
                    Set<String> salesRoleSet = new Set<String>();
                    for(Account_Team_Permissions__c accountTeamPermission : Account_Team_Permissions__c.getAll().values()) {
                        if(accountTeamPermission.Opportunity_Permission__c == 'Edit') {
                            salesRoleSet.add(accountTeamPermission.Name.toLowerCase());
                        }
                    }
                    
                    Set<Id> baseUserRoleIdSet = new Set<Id>();
                    for(AccountTeamMember queriedAccountTeamMember : [SELECT UserId, User.UserRoleId, TeamMemberRole
                        FROM AccountTeamMember WHERE AccountId = :accountId])
                    {
                        if(salesRoleSet.contains(queriedAccountTeamMember.TeamMemberRole.toLowerCase())) {
                            if(queriedAccountTeamMember.UserId == UserInfo.getUserId()) {
                                // Grant access to account team member with sales role
                                userHasAccess = true;
                                break;
                            }
                            if(queriedAccountTeamMember.User.UserRoleId != null) {
                                baseUserRoleIdSet.add(queriedAccountTeamMember.User.UserRoleId);
                            }
                        }
                    }
                    
                    if(userHasAccess == false) {
                        /* User doesn't have access because he's not on account team with sales role.
                         * Check for access through role hierarchy.
                         */
                        Map<Id, UserRole> userRoleMap
                            = new Map<Id, UserRole>([SELECT Id, Name, DeveloperName, ParentRoleId FROM UserRole]);
                        
                        while(baseUserRoleIdSet.size() > 0 && userHasAccess == false) {
                            Set<Id> parentUserRoleIdSet = new Set<Id>();
                            
                            for(Id userRoleId : baseUserRoleIdSet) {
                                if(UserInfo.getUserRoleId() != null
                                && userRoleMap.get(userRoleId).ParentRoleId == UserInfo.getUserRoleId()) {
                                    // Grant access to user hith role above account team member's role
                                    userHasAccess = true;
                                    parentUserRoleIdSet.clear();
                                    break;
                                }
                                if(String.isNotBlank(userRoleMap.get(userRoleId).ParentRoleId)) {
                                    parentUserRoleIdSet.add(userRoleMap.get(userRoleId).ParentRoleId);
                                }
                            }
                            
                            baseUserRoleIdSet = parentUserRoleIdSet;
                        }
                    }
                }
            }
        }
        system.debug('userHasAccess::'+userHasAccess);
        return userHasAccess;
    }

    
    /**
     *  Queries records from Revenue_Top_Level__c object
     *  and aggregates values in field ValueLocal__c on records grouped by fields in list revenueFieldsToGroupBy
     *  input:  queryCriteriaMap - map of field API name to list of value it should match in query criteria
     *                  targetId - HTML ID of a div where the table is supposed to be created
     *  output: Table - container with all the table related information
     */
    @RemoteAction
    global static Table getRevenueTopLevel(
        String accountId,
        String objectApiName,
        Map<String, List<String>> queryCriteriaMap,
        String targetId
    ) {
        System.debug('Entering getRevenueTopLevel'+accountId);
        
        // Prepare list of fields to group by
        List<String> revenueFieldsToGroupBy = new List<String>{'SegmentNiveau5__c', 'SalesforceForLine__c'};
        
        // Prepare list of periods - output is list of dates?
        List<String> periodDateList = calculateAggregationPeriods();
        Map<String, List<String>> revenueColumnMap = new Map<String, List<String>>();
        for(String periodLabel : periodDateList) {
            revenueColumnMap.put(periodLabel, new List<String>{'ValueLocal__c'});
        }
        
        // Create local variables
        Row roamingRevenueRow = new Row(LABEL_ROAMING);
        System.debug('Here is the Row'+LABEL_ROAMING);
        
        Integer queryPeriod = Integer.valueOf(calculateOldestPeriod() + '01');
        
        // Prepare query string
        String queryString = 'SELECT ' + getFieldsForObject(objectApiName)
            + ' FROM ' + objectApiName + ' WHERE';
        // Add query criteria passed as input parameters
        for(String fieldName : queryCriteriaMap.keySet()) {
            queryString += ' ' + fieldName + ' IN '
                + parseListIntoQueryString(queryCriteriaMap.get(fieldName), null) + ' AND';
        }
        queryString += ' Periode__c >= ' + queryPeriod;
        System.debug('Query string = ' + queryString);
        
        Map<Double, List<String>> periodToLabelMap = new Map<Double, List<String>>();
        
        // Query external data source
        for(Sobject revenueTopLevel : Database.query(queryString)) {
            Double period = (Double) revenueTopLevel.get('Periode__c');
            
            // Resolve revenue's period into period label which is present in the map
            if(!periodToLabelMap.containsKey(period)) {
                periodToLabelMap.put(
                    period,
                    new List<String>{ calculatePeriodLabel(Integer.valueOf(period)) }
                );
            }
                
            // Aggregate values
            aggregateSobject(aggregatedSobjectMap, revenueTopLevel, revenueFieldsToGroupBy,
                periodToLabelMap.get(period), revenueColumnMap, -1
            );
                
            // Aggregate only roaming values
            aggregateTopLevelRoaming(roamingRevenueRow, revenueTopLevel, periodToLabelMap.get(period).get(0));
        }
        
        // Summarize the values
        Map<String, Row> revenueTopLevelMap = new Map<String,Row>();
        revenueTopLevelMap.put(LABEL_TOTAL, new Row(LABEL_TOTAL));
        for(Row aggregatedRevenueRow : aggregatedSobjectMap.values()) {
            // Add aggregated revenue row to total summary row
            revenueTopLevelMap.get(LABEL_TOTAL).add(aggregatedRevenueRow);
        }
     
        
        Row rTotal = revenueTopLevelMap.get(LABEL_TOTAL);
        system.debug(rTotal.columnValueMap +'%%%%%%%%%%%%%%');
        for(String st:rTotal.columnValueMap.keyset()){
            if(st.Contains('Q')){
                sTotal=sTotal+rTotal.columnValueMap.get(st);
            }
        }
       // sTotal=rTotal.columnValueMap.get('Q1 - 2017')+rTotal.columnValueMap.get('Q2 - 2017')+rTotal.columnValueMap.get('Q3 - 2017')+rTotal.columnValueMap.get('Q4 - 2017');
        //sTotal=sTotal+rTotal.columnValueMap.get('Q1 - 2017')+rTotal.columnValueMap.get('Q2 - 2016')+rTotal.columnValueMap.get('Q3 - 2016')+rTotal.columnValueMap.get('Q4 - 2016');
        system.debug(sTotal+'tOTAL IN RO W TABLE');
        
        // Create return object
        Table outputTable = new Table();
        outputTable.Id = targetId;
        outputTable.headerLabels = new List<String>();
        for(String header : calculateAggregationPeriods()) {
            // Add period header labels
            outputTable.headerLabels.add(header);
        }
        outputTable.tableData = revenueTopLevelMap;
        // Add roaming data
        outputTable.roamingData = roamingRevenueRow;
        // Add query criteria map
        outputTable.queryCriteriaMap = queryCriteriaMap;
        // Add object API name, used later for querying 2nd level revenue data
        outputTable.objectApiName = objectApiName;     
// Shravan Kumar Rachapalli  02/Nov/2018  Removed the below snipper to resolve record locking issue on Account as well as Account LastModifiedBy name reflection issue. 
      /* system.debug(sTotal+'here at sum');
         Account accntRec = [SELECT iD ,Total_Revenue__c FROM account WHERE id =:accountId LIMIT 1];
         IF(sTotal != accntRec.Total_Revenue__c){
         accntRec.Total_Revenue__c = sTotal;
         update accntRec ;
         } */
        return outputTable; 
        
    }
    
    /**
     *  Queries records from Revenue_2_level__c object
     *  and aggregates values in field ValueLocal__c on records grouped by fields in list revenueFieldsToGroupBy
     *  input:  queryCriteriaMap - map of field API name to list of value it should match in query criteria
     *                  aggregateBy - API name of a field which controls how the revenueFieldsToGroupBy is going to be populated
     *                                              Only 'ArtNiveau14__c' and 'ProduktTjenesteNiveau2__c' are going to work
     *                  targetId - HTML ID of a div where the table is supposed to be created
     *  output: Table - container with all the table related information
     */
    @RemoteAction
    global static Row getRevenueSecondLevel(
        String objectApiName,
        Map<String, List<String>> queryCriteriaMap,
        String aggregateBy,
        String targetId
    ) {
        System.debug('Entering getRevenueSecondLevel');
        System.debug('Query by ' + queryCriteriaMap);
        System.debug('Aggregate by ' + aggregateBy);
        
        // Prepare list of periods for column headers
        List<String> periodDateList = calculateAggregationPeriods();
        Map<String, List<String>> revenue2ColumnMap = new Map<String, List<String>>();
        for(String periodLabel : periodDateList) {
            revenue2ColumnMap.put(periodLabel, new List<String>{'ValueLocal__c'});
        }
        
        // Prepare list of fields to group by
        List<String> revenueFieldsToGroupBy;
        
        // Map used to resolve labels passed from page into values used as query criteria
        Map<String, List<String>> productMap = new Map<String, List<String>> {
            'Internet' => new List<String>{'IA'},
            'Fastnet' => new List<String>{'IB'},    
            'Mobil' => new List<String>{'IFC'},
            'Øvrig TDC Erhverv' => new List<String>{'IFF', 'IFI', 'IFN', 'IFD'}
        };
        
        // Map used to resolve labels passed from page into values used as query criteria
        Map<String, List<String>> revenueMap = new Map<String, List<String>> {
            'Service' => new List<String>{'8164X'}, // IFD
            'HW-SW' => new List<String>{'81640'},   // IFD
            'Kompetence' => new List<String>{'81641'}, //IFD
            'Internet' => new List<String>{'81110'}, // IA
            'Fastnet' => new List<String>{'82ABA'}, // IB   
            'Mobil' => new List<String>{'82ABA'}, // IFC
            'Øvrig TDC Erhverv' => new List<String>{'81900', '81520', '81950', '81952'} // IFF, IFI, IFN, IFD
        };
        
        // Construct query string
        Integer queryPeriod = Integer.valueOf(calculateOldestPeriod() + '01');
        String queryString = 'SELECT ' + getFieldsForObject(objectApiName) + ','
            + ' ArtKey__r.artNiveauNavn11Niv__c, ArtKey__r.artNiveauNavn12Niv__c,'
            + ' ArtKey__r.artNiveauNavn13Niv__c, ArtKey__r.artNiveauNavn14Niv__c,'
            + ' ProdTjeKey__r.prodtjeNiveauNavn1Niv__c, ProdTjeKey__r.prodtjeNiveauNavn2Niv__c,'
            + ' ProdTjeKey__r.prodtjeNiveauNavn3Niv__c, ProdTjeKey__r.prodtjeNiveauNavn4Niv__c'
            + ' FROM ' + objectApiName
            + ' WHERE';
        for(String fieldName : queryCriteriaMap.keySet()) {
            List<String> queryCriteriaValueList = new List<String>();
            if(fieldName == 'ProduktTjenesteNiveau2__c') {
                for(String value : queryCriteriaMap.get(fieldName)) {
                    queryCriteriaValueList.addAll(productMap.get(value));
                } 
            }
            else if(fieldName == 'ArtNiveau14__c') {
                for(String value : queryCriteriaMap.get(fieldName)) {
                    queryCriteriaValueList.addAll(revenueMap.get(value));
                }
            }
            else {
                queryCriteriaValueList = queryCriteriaMap.get(fieldName);
            }
            queryString += ' ' + fieldName + ' IN ' + parseListIntoQueryString(queryCriteriaValueList, null) + ' AND';
        }
        queryString += ' Periode__c >= ' + queryPeriod;
        queryString += ' ORDER BY Periode__c ASC';
        System.debug('Query string = ' + queryString);
        
        // Populate list of fields to group by
        if(aggregateBy == 'ArtNiveau14__c') {
            revenueFieldsToGroupBy = new List<String>{
                'ArtKey__r.artNiveauNavn11Niv__c',
                'ArtKey__r.artNiveauNavn12Niv__c',
                'ArtKey__r.artNiveauNavn13Niv__c',
                'ArtKey__r.artNiveauNavn14Niv__c'
            };
        }
        else if(aggregateBy == 'ProduktTjenesteNiveau2__c') {
            revenueFieldsToGroupBy = new List<String>{
                'ProdTjeKey__r.prodtjeNiveauNavn2Niv__c',
                'ProdTjeKey__r.prodtjeNiveauNavn3Niv__c',
                'ProdTjeKey__r.prodtjeNiveauNavn4Niv__c'
            };
        }
        
        // Populate the revenue2LevelMap
        Map<Double, List<String>> periodToLabelMap = new Map<Double, List<String>>();
        for(Sobject revenue : Database.query(queryString)) {
            Double period = (Double) revenue.get('Periode__c');
            
            if(!periodToLabelMap.containsKey(period)) {
                periodToLabelMap.put(period, new List<String>{calculatePeriodLabel(Integer.valueOf(period))});
            }
            
            aggregateSobject(aggregatedSobjectMap, revenue, revenueFieldsToGroupBy,
                periodToLabelMap.get(period), revenue2ColumnMap, -1
            );
        }
        
        Row outputRow = new Row(targetId);
        outputRow.childRowMap = aggregatedSobjectMap;
        
        return outputRow;
    }
    
    
    /**
     *  Queries records from InstalledBase__c object
     *  and aggregates values in fields in installedBaseColumnMap on records grouped by fields in list installedBaseFieldsToGroupBy
     *  input:  queryCriteriaMap - map of field API name to list of value it should match in query criteria
     *                  targetId - HTML ID of a div where the table is supposed to be created
     *  output: Table - container with all the table related information
     */
    @RemoteAction
    global static Table getInstalledBase(
        String objectApiName,
        Map<String, List<String>> queryCriteriaMap,
        String targetId
    )   {
        System.debug('Entering getInstalledBase');
        System.debug('Query by ' + queryCriteriaMap);
        
        // Prepare list of fields to group by
        List<String> installedBasefieldsToGroupBy = new List<String>{'ProductCategory__c', 'TopLevel__c', 'SecondLevel__c'};
        List<String> installedBaseColumnList;
        Map<String, List<String>> installedBaseColumnMap;
        
        // Prepare query string
        String queryString = 'SELECT ' + getFieldsForObject(objectApiName)
            + ' FROM ' + objectApiName + ' WHERE';
        // Add query criteria passed as input parameters
        for(String fieldName : queryCriteriaMap.keySet()) {
            queryString += ' ' + fieldName + ' IN ' + parseListIntoQueryString(queryCriteriaMap.get(fieldName), null) + ' AND';
        }
        queryString = queryString.removeEnd(' AND');
        System.debug('Query string = ' + queryString);
        
        for(Sobject installedBase : Database.query(queryString)) {
            // Populate list of column headers
            if(installedBaseColumnList == null || installedBaseColumnMap == null) {
                String monthLabel
                    = ' - ' + translateMonthToDanish(String.valueOf(installedBase.get('Periode__c')).substring(4, 6));
                
                // Prepare list of column headers
                installedBaseColumnList = new List<String>{
                    Label.InstalledBaseHoldings + monthLabel, Label.Additions + monthLabel, Label.Departures + monthLabel
                };
                
                // Prepare map of column headers to list of fields to sum up for this column
                installedBaseColumnMap = new Map<String, List<String>>{
                    Label.InstalledBaseHoldings + monthLabel => new List<String>{'Antal__c'},
                    Label.Additions + monthLabel => new List<String>{'Tilgang_Ekstern__c', 'Tilgang_Intern__c'},
                    Label.Departures + monthLabel => new List<String>{'Afgang_Ekstern__c',  'Afgang_Intern__c'}
                };
            }
            
            // Call the method which does the aggregation of values
            aggregateSobject(aggregatedSobjectMap, installedBase,
                installedBasefieldsToGroupBy, installedBaseColumnList, installedBaseColumnMap, 1
            );
        }
        
        // Create return object
        Table outputTable = new Table();
        outputTable.Id = targetId;
        outputTable.headerLabels = installedBaseColumnList;
        outputTable.tableData = aggregatedSobjectMap;
        // Add query criteria map
        outputTable.queryCriteriaMap = queryCriteriaMap;
        
        return outputTable;
    }


    /**
     *  Queries records from NWCDebitor__c object
     *  and aggregates values in fields debitorColumnMap in  on records grouped by fields in list debitorFieldsToGroupBy
     *  input:  queryCriteriaMap - map of field API name to list of value it should match in query criteria
     *                  targetId - HTML ID of a div where the table is supposed to be created
     *  output: Table - container with all the table related information
     */
    @RemoteAction
    global static Table getDebitor(
        String objectApiName,
        Map<String, List<String>> queryCriteriaMap,
        String targetId
    )   {
        System.debug('Entering getDebitor');
        System.debug('Query by ' + queryCriteriaMap);
        
        // Prepare list of fields to group by
        List<String> debitorFieldsToGroupBy = new List<String>{'Enhed__c'};
        List<String> debitorColumnList;
        Map<String, List<String>> debitorColumnMap;
        
        // Prepare query string
        String queryString = 'SELECT ' + getFieldsForObject(objectApiName)
            + ' FROM ' + objectApiName + ' WHERE';
        // Add query criteria passed as input parameters
        for(String fieldName : queryCriteriaMap.keySet()) {
            queryString += ' ' + fieldName + ' IN ' + parseListIntoQueryString(queryCriteriaMap.get(fieldName), null) + ' AND';
        }
        queryString = queryString.removeEnd(' AND');
        System.debug('Query string = ' + queryString);
        
        for(Sobject debitor : Database.query(queryString)) {
            if(debitorColumnList == null || debitorColumnMap == null) {
                String dateString = String.valueOf(debitor.get('Beholdningsdato__c'));
                Integer yearNumber = Integer.valueOf(dateString.substring(0,4));
                Integer monthNumber = Integer.valueOf(dateString.substring(5,7));
                Integer dayNumber = Integer.valueOf(dateString.substring(8,10));
                String dateLabel = ' ' + Date.newInstance(yearNumber, monthNumber, dayNumber).format();
                
                // Prepare list of column headers
                debitorColumnList = new List<String>{
                    Label.DebitorHoldings + dateLabel, Label.NotDue, Label.DueUnder90, Label.DueOver90
                };
                
                // Prepare map of column headers to list of fields to sum up for this column
                debitorColumnMap = new Map<String, List<String>>{
                    Label.DebitorHoldings + dateLabel => new List<String>{'OpenAmount__c'},
                    Label.NotDue => new List<String>{'NotDue__c'},
                    Label.DueUnder90 => new List<String>{'DueUnder90__c'},
                    Label.DueOver90 => new List<String>{'DueOver90__c'}
                };
            }
            
            // Call the method which does the aggregation
            aggregateSobject(aggregatedSobjectMap, debitor, debitorFieldsToGroupBy, debitorColumnList,
                debitorColumnMap, 1
            );
        }
        
         Map<String, Row> debitorTotalMap = new Map<String,Row>();
        debitorTotalMap.put(LABEL_TOTAL, new Row(LABEL_TOTAL));
        for(Row aggregatedDebitorRow : aggregatedSobjectMap.values()) {
            // Add aggregated debitor row to total summary row
            debitorTotalMap.get(LABEL_TOTAL).add(aggregatedDebitorRow );
        }
        
        // Create return object
        Table outputTable = new Table();
        outputTable.Id = targetId;
        outputTable.headerLabels = debitorColumnList;
        outputTable.tableData = debitorTotalMap;
        // Add query criteria map
        outputTable.queryCriteriaMap = queryCriteriaMap;
        
        return outputTable;
    }


    /**
     *  Queries records from Traffic_Result__c object
     *  and aggregates values in fields trafficColumnMap in  on records grouped by fields in list trafficFieldsToGroupBy
     *  input:  queryCriteriaMap - map of field API name to list of value it should match in query criteria
     *                  targetId - HTML ID of a div where the table is supposed to be created
     *  output: Table - container with all the table related information
     */
    @RemoteAction
    global static Table getTraffic(
        String objectApiName,
        Map<String, List<String>> queryCriteriaMap,
        String targetId
    )   {
        System.debug('Entering getTraffic');
        System.debug('Query by ' + queryCriteriaMap);
        
        // Prepare list of fields to group by
        List<String> trafficFieldsToGroupBy = new List<String>{'Trafiktype__c', 'Produkt__c'};
        List<String> trafficColumnList;
        Map<String, List<String>> trafficColumnMap;
        
        // Prepare query string
        String queryString = 'SELECT ' + getFieldsForObject(objectApiName)
            + ' FROM ' + objectApiName + ' WHERE';
        // Add query criteria passed as input parameters
        Schema.DescribeSObjectResult[] descResult
            = Schema.describeSObjects(new String[]{objectApiName});
        for(String fieldName : queryCriteriaMap.keySet()) {
            queryString += ' ' + fieldName + ' IN '
                + parseListIntoQueryString(queryCriteriaMap.get(fieldName), descResult.get(0).fields.getMap().get(fieldName).getDescribe().getType()) + ' AND';
        }
        queryString = queryString.removeEnd(' AND');
        System.debug('Query string = ' + queryString);
        
        for(Sobject traffic : Database.query(queryString)) {
            if(trafficColumnList == null || trafficColumnMap == null) {
                String monthLabel
                    = ' - ' + translateMonthToDanish(String.valueOf(traffic.get('AarMaaned__c')).substring(4, 6));
                
                // Prepare list of column headers
                trafficColumnList = new List<String>{
                    Label.Voice + monthLabel, Label.Data + monthLabel, Label.OtherNumber + monthLabel,
                    Label.RoamingVoice + monthLabel, Label.RoamingData + monthLabel, Label.RoamingOtherNumber + monthLabel
                };
                
                // Prepare map of column headers to list of API names of fields which to sum up for the column
                trafficColumnMap = new Map<String, List<String>>{
                    Label.Voice + monthLabel => new List<String>{'Voice__c'},
                    Label.Data + monthLabel => new List<String>{'Data_MB__c'},
                    Label.OtherNumber + monthLabel => new List<String>{'Oevrige_Antal__c'},
                    Label.RoamingVoice + monthLabel => new List<String>{'Roaming_Voice__c'},
                    Label.RoamingData + monthLabel => new List<String>{'Roaming_Data_MB__c'},
                    Label.RoamingOtherNumber + monthLabel => new List<String>{'Roaming_Oevrige_Antal__c'}
                };
            }
            
            // Call the method which does the aggregation
            aggregateSobject(aggregatedSobjectMap, traffic, trafficFieldsToGroupBy, trafficColumnList,
                trafficColumnMap, 1
            );
        }
        
        // Create return object
        Table outputTable = new Table();
        outputTable.Id = targetId;
        outputTable.headerLabels = trafficColumnList;
        outputTable.tableData = aggregatedSobjectMap;
        // Add query criteria map
        outputTable.queryCriteriaMap = queryCriteriaMap;
        
        return outputTable;
    }


    /**
     *  Based on today's date, calculates oldest period for which to display revenue data.
     *  input:  none
     *  output: String - year and a month in format YYYYMM
     */
    @TestVisible
    private static String calculateOldestPeriod()
    {
        String oldestPeriod = '';
        
        Date currentDate = Date.today();
        if(currentDate.month() == 1 || currentDate.month() == 2 || currentDate.month() == 3) {
            oldestPeriod = currentDate.addYears(-1).year() + '01'; 
        }
        if(currentDate.month() == 4 || currentDate.month() == 5 || currentDate.month() == 6) {
            oldestPeriod = currentDate.addYears(-1).year() + '04'; 
        }
        if(currentDate.month() == 7 || currentDate.month() == 8 || currentDate.month() == 9) {
            oldestPeriod = currentDate.addYears(-1).year() + '07'; 
        }
        if(currentDate.month() == 10 || currentDate.month() == 11 || currentDate.month() == 12) {
            oldestPeriod = currentDate.addYears(-1).year() + '10'; 
        }
        
        return oldestPeriod;
    }
    

    /**
     *  Based on today, creates list of period labels for which to aggregate the revenue data.
     *  List starts with 4 previous fiscal quarters and ends with months of current quarter.
     *  input:  none
     *  output: List<String> - list of period labels which are going to be used as column headers on revenue table
     */
    @TestVisible
    private static List<String> calculateAggregationPeriods()
    {
        List<String> reversedValueColumnList = new List<String>();
        DateTime currentDate = Date.today();
        List<String> valueColumnList = new List<String>();
        
        // Set iteration date for last month of current fiscal quarter
        DateTime iterationDate;
        if(currentDate.month() >= 1 && currentDate.month() <= 3) {
            iterationDate = DateTime.newInstance(currentDate.year(), 3, 2);
        }
        else if(currentDate.month() >= 4 && currentDate.month() <= 6) {
            iterationDate = DateTime.newInstance(currentDate.year(), 6, 2);
        }
        else if(currentDate.month() >= 7 && currentDate.month() <= 9) {
            iterationDate = DateTime.newInstance(currentDate.year(), 9, 2);
        }
        else if(currentDate.month() >= 10 && currentDate.month() <= 12) {
            iterationDate = DateTime.newInstance(currentDate.year(), 12, 2);
        }
        
        do {
            // Months of current period
            String header = translateMonthToDanish(iterationDate.format('MM')) + ' - ' + String.valueOf(iterationDate.year());
            iterationDate = iterationDate.addmonths(-1);
            valueColumnList.add(header);
        } while(iterationDate.month() != 3 && iterationDate.month() != 6
        && iterationDate.month() != 9 && iterationDate.month() != 12);
                    
        do {
            // Quarters for previous year
            String header = 'Q';
            if(iterationDate.month() == 3) {
                header += '1';
            }
            else if(iterationDate.month() == 6) {
                header += '2';
            }
            else if(iterationDate.month() == 9) {
                header += '3';
            }
            else if(iterationDate.month() == 12) {
                header += '4'; 
            }
            header += ' - ' + String.valueOf(iterationDate.year());
            valueColumnList.add(header);
            iterationDate = iterationDate.addMonths(-3);
        } while(iterationDate > currentDate.addMonths(-13));
        
        for(Integer i = valueColumnList.size() - 1; i >= 0; i--) {
            reversedValueColumnList.add(valueColumnList.get(i));
        }
        
        return reversedValueColumnList;
    }
    
    /**
     *  Resolve revenue's period into period label,
     *  which is supposed to be present in map of revenue column header to API name of field (it's revenueColumnMap)
     *  input:  inputPeriod - number representing year and month in format YYYYMM
     *  output: String - label for a inputPeriod month
     */
    @TestVisible
    private static String calculatePeriodLabel(Integer inputPeriod)
    {
        String periodLabel = '';
        String periodString = String.valueOf(inputPeriod);
        DateTime periodDate = Date.valueOf(periodString.substring(0, 4) + '-'
                + periodString.substring(4, 6) + '-'
              + periodString.substring(6, 8) + 'Z06:00:00T');
        
        // Calculate beginning date of quarter of input period
        Date startDateOfCurrentQuarter = Date.today();
        while(startDateOfCurrentQuarter.month() != 1 && startDateOfCurrentQuarter.month() != 4
        && startDateOfCurrentQuarter.month() != 7 && startDateOfCurrentQuarter.month() != 10)
        {
            startDateOfCurrentQuarter = startDateOfCurrentQuarter.addMonths(-1);
        }
        
        if(DateTime.now().year() > periodDate.year()
        || periodDate.date().month() < startDateOfCurrentQuarter.month()) {
            // Period label for past 4 fiscal quarters
            if(periodDate.month() >= 1 && periodDate.month() <= 3) {
            periodLabel = 'Q1 - ' + periodDate.year();
            }
            else if(periodDate.month() >= 4 && periodDate.month() <= 6) {
                periodLabel = 'Q2 - ' + periodDate.year();
            }
            else if(periodDate.month() >= 7 && periodDate.month() <= 9) {
                periodLabel = 'Q3 - ' + periodDate.year();
            }
            else if(periodDate.month() >= 10 && periodDate.month() <= 12) {
                periodLabel = 'Q4 - ' + periodDate.year();
            }
        }
        else {
            // Period label for month of current fiscal quarter
            periodLabel = translateMonthToDanish(periodDate.format('MM')) + ' - ' + periodDate.year();
        }
        
        return periodLabel;
    }
    
    
    /**
     *  Creates string usable in query criteria from list of values.
     *  Query looks like this: SELECT Field__c FROM Sobject__c WHERE Field__c IN ('VALUE1', 'VALUE2', ...) 
     *  input:  inputList - list of string values
     *  output: String - query string in format ('VALUE1', 'VALUE2', ...)
     */
    private static String parseListIntoQueryString(List<String> inputList, Schema.DisplayType fieldType)
    {
        String separator = '';
        if(String.valueOf(fieldType) != 'DOUBLE') {
            separator = '\'';
        }
        String outputString = '(';
        for(String listItem : inputList) {
            outputString += separator + listItem + separator + ',';
        }
        outputString = outputString.removeEnd(',') + ')';
        return outputString;
    }
    

    /**
     *  Aggregates values of @record and stores them in map of previously aggregated values in @aggregatedMap.
     *  Other input parameters control how the values are aggregated.
     *  input:  aggregatedMap - previously aggregated values
     *                  record - Sobject record whose values are being aggregated
     *                  fieldsToGroupBy - list of field API names used to group records by when aggregating values
     *                  columnHeader - list of column headers
     *                  columnMap - map of column headers to list of field API names which need to be summed up for the column
     *                  magicCoefficient - number to multiply the aggregated values by
     *  output: none
     */
    @TestVisible
    private static void aggregateSobject(
        Map<String, Row> aggregatedMap,
        Sobject record,
        List<String> fieldsToGroupBy,
        List<String> columnHeaders,
        Map<String, List<String>> columnMap,
        Integer magicCoefficient /* This is used to invert the value for revenue data*/
    ) {
        Map<String, Row> tempMap = aggregatedMap;
        for(String rowLabelField : fieldsToGroupBy) {
            
            String rowLabel;
            List<String> fieldList = rowLabelField.split('[.]');

            if(fieldList.size() > 1) {
            rowLabel =  (String) record.getSobject(fieldList.get(0)).get(fieldList.get(1));
            }
            else {
            rowLabel =  (String) record.get(fieldList.get(0));
            }
            if(String.isNotBlank(rowLabel)) {
                // Create new map row if necessary
                if(!tempMap.containsKey(rowLabel)) {
                    tempMap.put(rowLabel, new Row(rowLabel));
                }
                // Aggregation
                for(String headerLabel : columnHeaders) {
                    if(!tempMap.get(rowLabel).columnValueMap.containsKey(headerLabel)) {
                        tempMap.get(rowLabel).columnValueMap.put(headerLabel, 0);
                    }
                    Double tempNumber = tempMap.get(rowLabel).columnValueMap.get(headerLabel);
                    for(String valueField : columnMap.get(headerLabel)) {
                        tempNumber += record.get(valueField) != null
                            ? (Double.valueOf(record.get(valueField)) * magicCoefficient)
                            : 0;
                    }
                    tempMap.get(rowLabel).columnValueMap.put(headerLabel, tempNumber);
                }
                // Assign reference to child level
                tempMap = tempMap.get(rowLabel).childRowMap;
                system.debug(tempMap+'temp table');
            }
        }
    }

    
    /**
     *  Special aggregation method used only for the revenue roaming row
     *  input:  roamingRow - roaming row where roaming values are being aggregated
     *                  record - Sobject record to aggregate
     *                  periodLabel - string with label of a column to which to aggregate record's value in field ValueLocal__c
     *  output: none
     */
    @TestVisible
    private static void aggregateTopLevelRoaming(
        Row roamingRow,
        Sobject record,
        String periodLabel)
    {
        // Aggregate just the roaming values
        if(record.get('Roaming__c') == LABEL_ROAMING) {
            if(!roamingRow.columnValueMap.containsKey(periodLabel)) {
                roamingRow.columnValueMap.put(periodLabel, 0);
            }
            Double tempValue = roamingRow.columnValueMap.get(periodLabel);
            tempValue += ((Double) record.get('ValueLocal__c')) * -1;
            roamingRow.columnValueMap.put(periodLabel, tempValue);
        }
    }


    /**
     *  Returns custom label's translation of a month based on month's number
     *  input:  monthNumber - number of a month in format MM
     *  output: String - month's localized label
     */
    @TestVisible
    private static String translateMonthToDanish(String monthNumber)
    {
        String monthLabel = '';
        
        // Translate month name to Danish if user's language is Danish
        if(monthNumber == '01') monthLabel = Label.Month_January;
        else if(monthNumber == '02') monthLabel = Label.Month_February;
        else if(monthNumber == '03') monthLabel = Label.Month_March;
        else if(monthNumber == '04') monthLabel = Label.Month_April;
        else if(monthNumber == '05') monthLabel = Label.Month_May;
        else if(monthNumber == '06') monthLabel = Label.Month_June;
        else if(monthNumber == '07') monthLabel = Label.Month_July;
        else if(monthNumber == '08') monthLabel = Label.Month_August;
        else if(monthNumber == '09') monthLabel = Label.Month_September;
        else if(monthNumber == '10') monthLabel = Label.Month_October;
        else if(monthNumber == '11') monthLabel = Label.Month_November;
        else if(monthNumber == '12') monthLabel = Label.Month_December;
        
        return monthLabel;
    }
    

    /**
     *  Returns string with comma separated field API names for input sobject
     *  input:  objectApiName - API name of object for which fields should be returned
     *  output: String - comma separeted list of field API names
     */
    private static String getFieldsForObject(String objectApiName)
    {
        String objectFields = '';
        Schema.DescribeSObjectResult[] describeResultList = Schema.describeSObjects(new String[]{ objectApiName });
        for(Schema.SobjectField jsaField : describeResultList.get(0).fields.getMap().values()) {
        objectFields += jsaField.getDescribe().getName() + ', ';
        }
        objectFields = objectFields.removeEnd(', ');
        return objectFields;
    }
    
    
    /* String literals */
    public static final String SEGMENT_BS = 'Business Solutions';
    public static final String SEGMENT_BC = 'Entrepreneurs SOHO';
    public static final String SEGMENTLEVEL2_B = 'B';
    public static final String SEGMENTLEVEL2_SEL = 'SEL';
    public static final String STANDARD_USER_TYPE = 'Standard';
    public static final String PROFILE_STANDARD = 'TDC: Standard User';
    public static final String PROFILE_IN_OUTBOUND = 'TDC: In - Outbound User';
    public static final String PROFILE_SALES_USER = 'TDC: Sales User';
    public static final String LABEL_TOTAL = Label.Total;
    public static final String LABEL_ROAMING = Label.Roaming;
    public static final String REPORTING_PERMISSION_SET = 'TDC_Additional_access_to_Opportunities_and_Reports';
}