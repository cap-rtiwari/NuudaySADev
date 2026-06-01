({
    doAction : function(component, event, helper){
    
      let recordId = component.get("v.recordId");
      // Setting parameters for server method
      let param = {recordId: recordId};
        
     component.find("lexbase").callServer(component, "c.updateCreditNote", param, helper.doActionOnSuccess);
}
    
    
})