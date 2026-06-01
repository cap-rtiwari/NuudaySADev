public class TemplateToBeRemoved {

    @InvocableMethod(label='Return templates to be removed')
    public static List<List<String>> templateToBeRemoved(List<Request> requestList) {

// Initial template list - subsidy, support and location not part of the list
// List<String> initialTemplateList = new List<String>{'10','20','30','40','45','70','80','90'};

        List<Quote_document_template__mdt> initialTemplateCoreList = [SELECT Template_Order__c from Quote_document_template__mdt where Document_language__c = 'Danish' and Template_Type__c = 'Core' order by Template_Order__c];
        List<string> templateCoreList = new List<string>();

        for (Quote_document_template__mdt m : initialTemplateCoreList) { //templateList is list of metadata
            templateCoreList.add(String.valueOf(Integer.valueOf(m.Template_Order__c)));
        }

        system.debug('!!!Template core list' + templateCoreList);

        List<List<String>> myResult = new List<List<String>>();
        List<String> templateTotalList = requestList.get(0).list1;

        Set<String> myset = new Set<String>();
        List<String> result = new List<String>();
        List<String> newResult = new List<String>();

// Remove dublicates
        myset.addAll(templateTotalList);
        result.addAll(myset);
        result.sort();

// Only return templates that is NOT part of the inital template list
        for (string t : templateCoreList) {
            if (!result.contains(t)) {
                newResult.add(t);
            }
        }

        myresult.add(newResult);
        return myResult;

    }

    public class Request {
        @InvocableVariable(required=true)
        public List<String> list1;

    }

}