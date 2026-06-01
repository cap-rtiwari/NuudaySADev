/**********************************************************************************************************************
 * @author Pradnya Sabnis
 * @date 22-Sept-2015
 * @description - This class includes all the web services written for Tilbudmodul(TM)
 **********************************************************************************************************************/
public class ProductTriggerHandler extends TriggerHandler{
    
    // The variables of the records in the trigger context
    private List<Product2> newList;
    
    // In the constructor you populate the variables with the records
    public ProductTriggerHandler() {
        this.newList = (List<Product2>) Trigger.new;
    }
    
    // Here you write, which methods will be used and in which order
    // The content of the methods are written below
    // In here you also specify the order of execution of logic
    public override void afterInsert() {
        createPricebookEntries(newList);
    }

    private void createPricebookEntries(List<Product2> products){
        // First we check, whether the trigger should be muted
        GlobalConfig__c globalConfig = GlobalConfig__c.getOrgDefaults();
        if (!globalConfig.Mute_Trigger__c){
            
            // Then for each product, we create a pricebook entry in the standard price book
            List<PricebookEntry> priceBookEntries = new List<PricebookEntry>();
            Id stdPricebookId = getStandardPricebook();
            
            for (Product2 product : products){
                PricebookEntry pbe = new PricebookEntry();
                pbe.IsActive = product.IsActive; //true;
                pbe.Product2Id = product.Id;
                pbe.UnitPrice = 0.0;
                pbe.Pricebook2Id = stdPricebookId;
                priceBookEntries.add(pbe);
            }
            
            Database.Saveresult[] saveRes = Database.insert(priceBookEntries, false);
            
            // If there are any errors, we add each error to each product
            for (Integer i=0 ; i<saveRes.size(); i++){
                if (!saveRes.get(i).isSuccess()){
                    products.get(i).addError(saveRes.get(i).getErrors().get(0).getMessage());
                }
            }
        }
  	}
    
    private Id getStandardPricebook(){
        // Depending on the context
        // If it is in test context, we get the ID from the Test Class
        // If it is in live context, we get the ID from a query
		if (Test.isRunningTest()){
			return Test.getStandardPricebookId();
        } else {
			return [SELECT Id FROM Pricebook2 WHERE IsStandard = true].get(0).Id;
		}
    }
}