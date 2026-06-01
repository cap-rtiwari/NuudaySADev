public class RemoveDuplicatesList {

    @InvocableMethod(label='remove duplicates from a list')
    public static List<List<String>> removeDuplicates(List<Request> requestList) {

// Get the List from the List

        List<String> myList = requestList.get(0).list1;
        List<List<String>> myResult = new List<List<String>>();

        Set<String> myset = new Set<String>();
        List<String> result = new List<String>();

// Remove dublicates
        myset.addAll(myList);
        result.addAll(myset);
        result.sort();

        myresult.add(result);
        return myResult;

    }

    public class Request {
        @InvocableVariable(required=true)
        public List<String> list1;

    }

}