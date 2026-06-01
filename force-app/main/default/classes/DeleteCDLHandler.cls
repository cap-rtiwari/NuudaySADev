public class DeleteCDLHandler {
    @future
    public static void deleteLinksAsync(List<Id> linkIdsToDelete) {
            List<ContentDocumentLink> links = [
                SELECT Id FROM ContentDocumentLink WHERE Id IN :linkIdsToDelete
            ];
        
        if (!links.isEmpty()) {
            Database.DeleteResult[] deleteEmailsResults = Database.delete(links, false);
            UtilityController.handleExceptionOnRecordDelete(deleteEmailsResults, links, 'DeleteCDLHandler - Delete Simcard Doc Links from Account');
        }         
    }
}