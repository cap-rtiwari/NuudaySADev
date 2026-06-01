/**********************************************************
Author: Accenture
Date: 20 Sep 2017
Description: This is a custom controller executing in system context to allow users to edit contacts irrespective of user permissions.
**********************************************************/
public class ContactUpdateController{
    private final Contact contact;
    //constructor 
    public ContactUpdateController() {
        try{ 
        
        contact = [SELECT Id,Email,MobilePhone,Phone,Inactive__c,Owner.Name,OwnerId,Name,Title,Is_Primary_Contact__c,Role__c,
        HasOptedOutOfEmail,SMS_Marketing_Opt_In__c,Email_Opt_In__c,Department,Fax,Birthdate,ReportsTo.Id FROM Contact
                   WHERE Id = :ApexPages.currentPage().getParameters().get('id') LIMIT 1];
        
        }
        Catch(Exception e ){
            
        }
    }
    //method to return the contact
    public Contact getContact() {
        return contact;
        }
    //save method
    public PageReference save() {
        try
        {
         database.update(contact);
        }
        catch(exception e){
        ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR,System.Label.ContactDuplicateEmailError));
   
        System.debug('The following exception has occurred: ' + e.getMessage());
        return null;
        }
        PageReference conPage = new PageReference('/'+contact.id);
        conPage.setRedirect(true);
        return conPage ;
    }
    //cancel method        
    public PageReference cancel() {
        PageReference conPage = new PageReference('/'+contact.id);
        conPage.setRedirect(true);
        return conPage ;
    }
}