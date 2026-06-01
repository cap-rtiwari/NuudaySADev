({
  /*call apex controller method "fetchContentDocument" to get salesforce file records*/
  doInit : function(component, event, helper) {
    console.log('in do init:::::');
    component.find("LEXBase").callServer(component, "c.fetchContentDocument", {"absPlanId" : component.get('v.absPlanId')}, helper.getfilesHelper);
  },
  getSelected : function(component,event,helper){
      // display modle and set seletedDocumentId attribute with selected record Id   
      component.set("v.hasModalOpen" , true);
      component.set("v.selectedDocumentId" , event.currentTarget.getAttribute("data-Id")); 
      window.scrollTo(0, 0);
  }, 
  closeModel: function(component, event, helper) {
      // for Close Model, set the "hasModalOpen" attribute to "FALSE"  
      component.set("v.hasModalOpen", false);
      component.set("v.selectedDocumentId" , null); 
  },
  
})