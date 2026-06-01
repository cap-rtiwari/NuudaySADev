({
    
    doInit : function(component, event, helper) {
        
        // helper.buttonEnableHelper(component,event,helper);
        console.log('decodeURIComponent(window.location.search):::'+decodeURIComponent(window.location.search));
        var urlStr = decodeURIComponent(window.location.search);
        console.log('window.location.search:::'+window.location.search);
        
        if (urlStr) {
            //error handling if any
            // stuff after # is not part of query string, so get rid of it
            urlStr = urlStr.split('#')[0];
            if(urlStr.startsWith('?')){urlStr = urlStr.substring(1, urlStr.length);}
            // split our query string into its component parts
            var arr = urlStr.split('&');
            
            for (var i = 0; i < arr.length; i++) {
                // separate the keys and the values
                console.log('arr[i]' + arr[i]);
                var a = arr[i].split('=');
                if(a[0]==='c__accountId'){
                    component.set('v.accountId',a[1]);
                    console.log('accId'+a[1]);
                }else {
                    
                }
            }
            component.find("accRecordLoader").reloadRecord(true);
            component.find("LEXBase").callServer(component, "c.SaveChildren", {"accountId" :component.get('v.recordId') }, helper.saveChildrenHelper);
            
            
            
            // $A.enqueueAction(action,false)
        }
    },
    openDealTool : function(component, event, helper) {
        //console.log('in open deal tool.....');
        //  let textMessage = component.find('DealToolMessage');
        //  console.log("Text Kit: " + textMessage);
        //  $A.util.removeClass(textMessage, 'slds-hide');
        //  let buttonDealTool = component.find('dealToolButton');
        //  console.log("Deal Tool: " + buttonDealTool);
        //  buttonDealTool.set('v.disabled', true);
        helper.buttonDisabledHelper(component,event,helper);
        console.log('==================='+event.getSource().getLocalId());        
        // component.find("LEXBase").callServer(component, "c.geturlForDealTool", {"accountId" :component.get('v.accountId') }, helper.openDealToolHelper);
        
        
        //line 58 to 71 added by manas for SFT-4665 and commented line 57
        var action =component.get("c.geturlForDealTool");
        action.setParams({"accountId" :component.get('v.recordId') });
        action.setCallback(this,function(response){
            var state = response.getState();
            if(state=='SUCCESS')
            {
                var returnValue = response.getReturnValue();
                console.log('returnValue------'+returnValue);
                helper.openDealToolHelper( component, returnValue);
                //$A.get('e.force:refreshView').fire();
                helper.showSuccessToast(component,event,helper); 
                
            }
            else if(state === "ERROR")
            { 
                console.log("state === ERROR");
                helper.showErrorToast(component,event,helper);
            }
            
            
        });
        $A.enqueueAction(action);          
        
        
    },
    openConversionKit : function(component, event, helper) {
        helper.buttonDisabledHelper(component,event,helper,event.getSource().getLocalId());
        console.log('==================='+event.getSource().getLocalId());   
        //component.find("LEXBase").callServer(component, "c.geturlForConversionKit", {"accountId" :component.get('v.accountId') }, helper.openDealToolHelper);
        //line 58 to 71 added by manas for SFT-4665 and commented line 57
        var action =component.get("c.geturlForConversionKit");
        action.setParams({"accountId" :component.get('v.recordId') });
        
        action.setCallback(this,function(response){
            var state = response.getState();
            if(state=='SUCCESS')
            {
                var returnValue = response.getReturnValue();
                helper.openDealToolHelper( component, returnValue);
                helper.showSuccessToast(component,event,helper);
            }
            else if(state === "ERROR")
            { 
                helper.showErrorToast(component,event,helper);
            }
        });
        $A.enqueueAction(action);          
    },
    openFiberKit : function(component, event, helper) {
        helper.buttonDisabledHelper(component,event,helper,event.getSource().getLocalId());
        console.log('==================='+event.getSource().getLocalId());   
        //component.find("LEXBase").callServer(component, "c.geturlForConversionKit", {"accountId" :component.get('v.accountId') }, helper.openDealToolHelper);
        //line 58 to 71 added by manas for SFT-4665 and commented line 57
        var action =component.get("c.geturlForFiberKit");
        action.setParams({"accountId" :component.get('v.recordId') });
        
        action.setCallback(this,function(response){
            var state = response.getState();
            if(state=='SUCCESS')
            {
                var returnValue = response.getReturnValue();
                helper.openDealToolHelper( component, returnValue);
                helper.showSuccessToast(component,event,helper);
            }
            else if(state === "ERROR")
            { 
                helper.showErrorToast(component,event,helper);
            }
        });
        $A.enqueueAction(action);          
    }        
    
    
})