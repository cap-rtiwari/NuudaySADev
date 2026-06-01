public class GroupUtil {
    
    /* Author: Nicky Torstensson
     * Date 26-08-2019
     * Descrption: Returns a map of all queue IDs by developer name
     */ 
    public static Map<String, Id> getMapOfQueueIdsByDeveloperNames(){
        Map<String, Id> mapOfQueueIdsByDeveloperNames = new Map<String, Id>();
        
        List<Group> groups = [SELECT Id, DeveloperName FROM Group WHERE Type =: 'Queue'];
        for (Group grp : groups){
            mapOfQueueIdsByDeveloperNames.put(grp.DeveloperName, grp.Id);
        }
        
        return mapOfQueueIdsByDeveloperNames;
    }
}