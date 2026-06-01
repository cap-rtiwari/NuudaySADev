({
    createResourceSignOffCase: function(component, event, helper) {
        var param = {"objectName" : "Case"};
        helper.createCaseOnRecordType(component,param);
    },
})