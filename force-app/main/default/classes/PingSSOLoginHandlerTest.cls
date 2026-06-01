@isTest
private class PingSSOLoginHandlerTest {
static testMethod void testCreateAndUpdateUser() {
    PingSSOLoginHandler handler = new PingSSOLoginHandler();
    Auth.UserData sampleData = new Auth.UserData('testId', 'testFirst', 'testLast',
        'testFirst testLast', 'vinn@nuuday.dk', null, 'testuserlong', 'en_US', 'facebook',
        null,new Map<String, String>{'email' => 'vinn@nuuday.dk','lastName' => 'Test', 'firstname' => 'test2' ,'federationIdentifier' => 'vinn@nuuday.dk'});
    User u = handler.createUser(null, sampleData);

    System.assertEquals('vinn@nuuday.dk', u.federationIdentifier);

    //insert(u);
    String uid = u.id;
    
    handler.updateUser(uid, null, sampleData);
}
}