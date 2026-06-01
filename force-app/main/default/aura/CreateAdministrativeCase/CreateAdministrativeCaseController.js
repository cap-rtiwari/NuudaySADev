({
    init: function(component, event, helper){
        // Before we can open the case record form, we need to specify the record type
        // Thus, we first set the value of the record type ID from the helper method
        helper.fetchOrderRequestRecordTypeId(component);
    }
})