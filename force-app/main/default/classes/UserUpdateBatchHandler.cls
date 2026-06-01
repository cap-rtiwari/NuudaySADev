/**************************************************************
Author: Bhushan Puri
Date: 19 May 2016
Release: Production Hotfix
Description: This class is the Handler class of UserUpdateBatch
**************************************************************/
public class UserUpdateBatchHandler
{
    /**************************************************************
    Author: Bhushan Puri
    Date: 19 May 2016
    Release: Production Hotfix
    Param: List<User>
    Return: N/A
    Description: This method updates the ManagerID of User
    **************************************************************/
    public static void updateManagerID(List<User> scope)
    {
        //Map of MID and User ID
        Map<String,ID> MIDUserIDMap = new Map<String,ID>();
        //Fetch all valid users in the org.
        List<User> userReferenceList = [SELECT ID, MID__c FROM User WHERE MID__c != null];
        if(userReferenceList.size() != 0)
        {
            for(User user : userReferenceList)
            {
                //Put values of MID and UserID in map while maintaining Case - Insensitivity on MID
                MIDUserIDMap.put(user.MID__c.toUpperCase(), user.ID);
                MIDUserIDMap.put(user.MID__c.toLowerCase(), user.ID);
            }
        }
        List<User> userToUpdateList = new List<User>();
        if(scope.size() != 0 && MIDUserIDMap.size() !=0)
        {
            for(User user : scope)
            {
                if(String.isNotBlank(user.Manager_MID__c))
                {
                    if(String.isNotBlank(user.ManagerID))
                    {
                        //Compare the as-is & to-be value of ManagerID
                        if(!String.valueOf(user.ManagerID).equalsIgnoreCase(String.valueOf(MIDUserIDMap.get(user.Manager_MID__c))))
                        {
                            user.ManagerID = null;
                            user.ManagerID = MIDUserIDMap.get(user.Manager_MID__c);
                            userToUpdateList.add(user);
                        }
                    }
                    else
                    {
                        user.ManagerID = null;
                        user.ManagerID = MIDUserIDMap.get(user.Manager_MID__c);
                        userToUpdateList.add(user);
                    }
                }
            }
        }
        if(userToUpdateList.size() != 0)
        {
            update userToUpdateList;
        }
    }
}