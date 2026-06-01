({
   toggleHelper : function(component,event) {
       var toggleText = component.find("tooltip");
       if(component.get("v.side") == 'left'){
           $A.util.addClass(toggleText, "slds-nubbin_bottom-left");
           
           //Adding popover width style dynamically
           if(component.get("v.content").length >51){
               $A.util.addClass(toggleText, "slds-popover_large");
               $A.util.addClass(toggleText, "leftLargeStyle");
           }else if(component.get("v.content").length >38){
               $A.util.addClass(toggleText, "slds-popover_medium");
               $A.util.addClass(toggleText, "leftMediumStyle");
           }else{
               $A.util.addClass(toggleText, "slds-popover_small");
               $A.util.addClass(toggleText, "leftSmallStyle");
           }
           
            if(component.get("v.isComment") == 'true'){
               $A.util.addClass(toggleText, "commentStyle");
           }
           
       }else{
           $A.util.addClass(toggleText, "slds-nubbin_bottom-right");
           $A.util.addClass(toggleText, "rightStyle");
           //Adding popover width style dynamically
           if(component.get("v.content").length >51){
               $A.util.addClass(toggleText, "slds-popover_large");
           }else if(component.get("v.content").length >38){
               $A.util.addClass(toggleText, "slds-popover_medium");
           }else{
               $A.util.addClass(toggleText, "slds-popover_small");
           }
       }
       $A.util.toggleClass(toggleText, "toggle");
   }
})