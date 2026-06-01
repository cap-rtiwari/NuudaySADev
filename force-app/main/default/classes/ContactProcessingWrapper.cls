/**************************************************************************************************
 * Wrapper class for LeadMapping Service Class..
 * *************************************************************************************************/
public class ContactProcessingWrapper {
	public List < Contact > contactsToUpdate;
	public Map < Id, String > checkforMoreContactMap;
	public Set < Id > duplicateCheck;
	public List < Contact > contactsToInsert; // New contacts list
	public Set < String > setEmails; // Set of emails to track uniqueness
	public Map < String, Contact > checkNewContactMap;
	public ContactProcessingWrapper() {
		contactsToUpdate = new List < Contact > ();
		checkforMoreContactMap = new Map < Id, String > ();
		duplicateCheck = new Set < Id > ();
		contactsToInsert = new List < Contact > ();
		setEmails = new Set < String > ();
		checkNewContactMap = new Map < String, Contact > ();
	}
}