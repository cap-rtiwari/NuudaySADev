/**
 * @description       : Contains methods for workin on the User object or otherwise user related functionality that can be reused in various places
 * @author            : Lars Østergaard
 * @group             : 
 * @last modified by  : Lars Østergaard
 * Modifications Log 
 * Ver  Date        Author              Modification
 * 1.0  09-06-2021  Lars Østergaard     Initial Version - migrated UserUtil methods into this class as well as creating new methods
 * 1.1  05-07-2021  Lars Østergaard     SFT-5210: Added methods getRunningUserMID and getRunningUserFederationId
 * 1.2  02-05-2022  Manas Behera		SFT-5477: Add "Test Standard Automation User" to UserService apex class
 * 1.3  18-05-2022  Vishal Nayak		SFT-6424: Add getDataLoadUserNames & isRunningUserDataLoadUser
**/
public with sharing class UserService {
    
    // Used for  getting list of users who are API users
    public static List<String> getApiUserNames(){   
        List<String> userNames = new List<String>();
        userNames.add(System.Label.Open_Pages_Integration_Username);
        userNames.add(System.Label.Blue_Prism_Integration_Username);
        userNames.add(System.Label.Selfservice_Integration_Username_Agileroll); // Three labels are created for the selfservice user        
		userNames.add(System.Label.Selfservice_Integration_Username_Staging);   // because they are not following our normal pattern for
		userNames.add(System.Label.Selfservice_Integration_Username_Production);// usernames.
        return userNames;
    }

    // Used for  getting list of users who are DataLoad users
    public static List<String> getDataLoadUserNames(){   
        List<String> userNames = new List<String>();
        userNames.add(System.Label.Data_Migration_Username);
        userNames.add(System.Label.Data_Load_Username);
        return userNames;
    }

    // Validate if the running user is API user
    public static Boolean isRunningUserApiUser(){
        String currentUsername = UserInfo.getUserName();
        for(String apiUser : getApiUserNames()){
            if(currentUsername.startsWithIgnoreCase(apiUser)){
                return true;
            }
        }
        return false;
    }
    
    // Validate if the running user is DataLoad user
    public static Boolean isRunningUserDataLoadUser(){
        String currentUsername = UserInfo.getUserName();
        for(String apiUser : getDataLoadUserNames()){
            if(currentUsername.startsWithIgnoreCase(apiUser)){
                return true;
            }
        }
        return false;
    }
    
    public static Map<String, Id> getMapOfProfileIdsByName(){
        Map<String, Id> mapOfProfileIdByName = new Map<String, Id>();
        List<Profile> profiles = [SELECT Id, Name FROM Profile];
        
        for (Profile prof : profiles){
            mapOfProfileIdByName.put(prof.Name, prof.Id);
        }
        
        return mapOfProfileIdByName;
    }
    
    public static Map<Id, String> getMapOfProfileNamesById(){
        Map<Id, String> mapOfProfileNameById = new Map<Id, String>();
        List<Profile> profiles = [SELECT Id, Name FROM Profile];
        
        for (Profile prof : profiles){
            mapOfProfileNameById.put(prof.Id, prof.Name);
        }
        
        return mapOfProfileNameById;
    }
    
    public static Map<String, Id> getMapOfUserRoleIdsByDeveloperName(){
        Map<String, Id> mapOfUserRoleIdByDeveloperName = new Map<String, Id>();
        List<UserRole> userRoles = [SELECT Id, DeveloperName FROM UserRole];
        
        for (UserRole ur : userRoles){
            mapOfUserRoleIdByDeveloperName.put(ur.DeveloperName, ur.Id);
        }
        
        return mapOfUserRoleIdByDeveloperName;
    }

    public static String getRunningUserMID(){  
        return [SELECT MID__c FROM User WHERE Id = :UserInfo.getUserId()].MID__c;
    }

    public static String getRunningUserFederationId(){
        return [SELECT FederationIdentifier FROM User WHERE Id = :UserInfo.getUserId()].FederationIdentifier;
    }

    public static Id getUserIdByMid(String mid){  
         Id userId;
        try{
             userId= [SELECT id FROM User WHERE MID__c = :mid].Id;
        	}
        catch(QueryException qe){
                System.debug('The following exception has occurred: ' + qe.getMessage());    
        }
        return userId;
    }
}