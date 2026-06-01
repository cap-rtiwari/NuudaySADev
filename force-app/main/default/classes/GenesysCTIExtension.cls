/*********************************************************************************************************************
* Author            : Manas Kumaar Behera
* Date              : 12th of December, 2022
* Modification      : Test Classes Added
**********************************************************************************************************************/

global class GenesysCTIExtension implements purecloud.CTIExtension.SaveLog {

    public String onSaveLog(String data) {
        // Example: Save interaction log as Task record after interaction is disconnected.
        System.debug('###data:' + data);
        Map<String, Object> saveLogData = (Map<String, Object>) JSON.deserializeUntyped(data);
        Map<String, Object> interaction = (Map<String, Object>) saveLogData.get('interaction');
        Map<String, Object> callLog = (Map<String, Object>) saveLogData.get('callLog');
        System.debug('callLog ::' + callLog);
        Boolean isDisconnected = (Boolean) interaction.get('isDisconnected');
        String callLogId = '';
        String callType = (String) callLog.get('CallType');
        String callDisposition = (String) callLog.get('CallDisposition');
        String eventName = (String) saveLogData.get('eventName');
        String direction = (String) interaction.get('direction');
        Id taskId = (Id) callLog.get('id');
        List<Task> existingTask = [SELECT Id, Description, CallDurationInSeconds,WhatId, WhoId, CreatedById FROM Task Where id =: taskId];
        Task t = (Task) JSON.deserialize(JSON.serialize(callLog), Task.class);
        System.debug('###task:' + t);
        String originalWhatId = t.WhatId;
        System.debug('**t.WhatId' +t.WhatId);
        //System.debug('**t.existingTask[0].WhatId' +existingTask[0].WhatId);
        Map<String, Schema.RecordTypeInfo> recordTypes = Schema.SObjectType.Task.getRecordTypeInfosByName();
        Schema.RecordTypeInfo selectedType = recordTypes.get('Call Task');
        t.recordTypeId = selectedType.recordTypeId;
        if (existingTask.size() == 0) {
            // Scenario: when user Entered the wrap up code Interation logs are getting generate
            // So callType is NULL and Wrap- up code or API name of Wrap upcode is callDisposition is not NULL for Inbound call
            if (isDisconnected) {
                if (callType != null) {
                    t.Subject = t.Subject.replace('Call', callType).replace('Opkald', callType);
                    if (t.WhatId != null) {
                        String relatedToSObject = t.WhatId.getSObjectType().getDescribe().getName();
                        System.debug('relatedToSObject :' + relatedToSObject);
                        if (relatedToSObject == 'Case' && callType == 'Outbound') {
                            List<Case> caseList = [SELECT Id, AccountId, ContactId FROM Case WHERE Id = :t.WhatId];
                            if (!caseList.isEmpty()) {
                                t.Account_Copy__c = caseList[0].AccountId;
                                t.WhoId = caseList[0].ContactId;
                            }
                        } else if (relatedToSObject == 'Account_Campaign_Member__c') {
                            // We are only interested in tasks, which are related to ACM's and of types outbound calls.
                            if (callType == 'Inbound') {
                                Map<Id, Account_Campaign_Member__c> acmNoAccs = new Map<Id, Account_Campaign_Member__c>([SELECT Id, Account__c FROM Account_Campaign_Member__c WHERE Id = :t.WhatId]);
                                if (t.AccountId == null) {
                                    t.Account_Copy__c = acmNoAccs.get(t.WhatId).Account__c;
                                    t.WhatId = acmNoAccs.get(t.WhatId).Account__c;
                                }
                            } else if (callType == 'Outbound') {
                                Map<Id, Account_Campaign_Member__c> acms = new Map<Id, Account_Campaign_Member__c>([SELECT Id, Account__c, Contact__c, Contact__r.AccountId, CampaignType__c FROM Account_Campaign_Member__c WHERE Id = :t.WhatId]);
                                if (t.WhoId == null) {
                                    t.WhoId = acms.get(t.WhatId).Contact__c;
                                }
                                if ((t.AccountId == null || t.AccountId == '')) {
                                    t.Account_Copy__c = acms.get(t.WhatId).Account__c;
                                }
                                
                            }
                        }
                                            }
                } else if (callType == null && callDisposition != null) {
                    t.CallDisposition = callDisposition;
                }
            } else {
                t.Subject = t.Subject.replace('Call', callType).replace('Opkald', callType);
                if (String.isNotBlank(originalWhatId) && originalWhatId.startsWith('a4H')) {
                    Map<Id, Account_Campaign_Member__c> acms = new Map<Id, Account_Campaign_Member__c>([SELECT Id, Account__c, Contact__c, Contact__r.AccountId, CampaignType__c FROM Account_Campaign_Member__c WHERE Id = :originalWhatId]);
                    if (t.WhoId == null) {
                        t.WhoId = acms.get(t.WhatId).Contact__c;
                    }
                    if ((t.AccountId == null || t.AccountId == '')) {
                        t.Account_Copy__c = acms.get(t.WhatId).Account__c;
                    }
                    t.WhatId = originalWhatId;                  
                }
                
            }
            
            if (t.WhoId != null && callType == 'Outbound') {
                    String relatedWhoIdName = t.WhoId.getSObjectType().getDescribe().getName();
                    if (relatedWhoIdName == 'Lead') {
                        List<Lead> leadList = [SELECT Id, Account_Name__c, Contact__c FROM Lead WHERE Id = :t.WhoId];
                        if(!leadList.isEmpty()) {
                            t.Account_Copy__c = leadList[0].Account_Name__c;
                            t.Lead__c = t.WhoId;
                            t.WhatId = leadList[0].Account_Name__c;
                            t.WhoId = leadList  [0].Contact__c != null ? leadList[0].Contact__c : null;
                        } 
                    }
            } 
            try {
                System.debug(t);
                upsert t;
            } catch (DmlException e) {
                System.debug('Genesys Task Error ::' + e.getMessage());
            }
        } else {
            Boolean shouldUpdate = updateChangedFields(existingTask, t, callType, direction, eventName);

            if(shouldUpdate) {
                try {
                    system.debug('**shouldUpdate');
                    update existingTask[0];
                } catch (DmlException e) {
                    System.debug('Genesys Task Error ::' + e.getMessage());
                }
            }
        }
        callLogId = t.Id;
        return callLogId;
    }

    private Boolean updateChangedFields(List<Task> existingTask, Task t, String callType, String direction, String eventName) {
        Boolean shouldUpdate = false;
        if (existingTask[0].CallDurationInSeconds == null && t.CallDurationInSeconds != null) {
            existingTask[0].CallDurationInSeconds = t.CallDurationInSeconds;
            shouldUpdate = true;
        }

        if (t.Description != null && existingTask[0].Description != t.Description) {
            existingTask[0].Description = t.Description;
            shouldUpdate = true;
        }

        if(eventName != 'interactionChangedAfterDisconnected') {
            if (t.WhatId != null && existingTask[0].WhatId != t.WhatId && ((direction != null && direction == 'Inbound')
                    || (existingTask[0].WhatId == null && t.WhatId != null))) {
                existingTask[0].WhatId = t.WhatId;
                shouldUpdate = true;
            }
            if (t.WhoId != null && existingTask[0].WhoId != t.WhoId && ((direction != null && direction == 'Inbound')
                    || (existingTask[0].WhoId == null && t.WhoId != null))) {
                existingTask[0].WhoId = t.WhoId;
                shouldUpdate = true;
            }
        }
        return shouldUpdate;
    }
}