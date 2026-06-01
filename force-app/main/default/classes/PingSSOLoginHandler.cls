global with sharing class PingSSOLoginHandler implements Auth.RegistrationHandler{

    global User createUser(Id portalId, Auth.UserData data){
        system.debug('data#######'+data);
        List<User> us=[select id,email,federationIdentifier from user where federationidentifier=:data.attributeMap.get('email')];
        if(!us.isempty())
        {
            return us[0];
        }else{
        
        return null;
        
        }
    }

    global void updateUser(Id userId, Id portalId, Auth.UserData data){

    }
}