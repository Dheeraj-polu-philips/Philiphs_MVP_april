({
    
    doInit: function(component, event, helper) {
        var myPageRef = component.get("v.pageReference");
        console.log('slls ',JSON.stringify(myPageRef));
        var id = myPageRef.state.c__id;
        let inContextOfRef =  myPageRef.state.inContextOfRef
        
        if (inContextOfRef.startsWith("1\.")) { inContextOfRef = inContextOfRef.substring(2); }
        var addressableContext = JSON.parse(window.atob(inContextOfRef));
        console.log('addressableContext attribute json....', JSON.stringify(addressableContext.attributes));
        
        const params1 = (JSON.stringify(addressableContext.attributes));
        console.log('LWC params 1  : ',params1);
        const decodedParams = decodeURIComponent(params1);
        const parsedParams = JSON.parse(decodedParams);
        var ActId  = parsedParams.recordId;         
        //component.set("v.AcctId",ActId);
        
        var action = component.get('c.fetchSoldToAccountDetails');
        action.setParams({
            "actId" : ActId
        });
        action.setCallback(this, function(a){
            var state = a.getState(); // get the response state
            if(state == 'SUCCESS') {
                var result = a.getReturnValue();
                console.log('Ressss ',JSON.stringify(result));
                if(result.ShiptoInfo.length == 0){
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title: 'Error!',
                        message: 'We are unable to fetch the Claimer details associated to the Account. Please contact the Operations team.',
                        variant: 'Error',
                        mode: 'dismissable'
                    });
                    toastEvent.fire();
                    
                    var workspaceAPI = component.find("workspace");
                    workspaceAPI.getFocusedTabInfo().then(function(response) {
                        var focusedTabId = response.tabId;
                        console.log('focusedTabId ',focusedTabId);
                        workspaceAPI.closeTab({tabId: focusedTabId});
                    })
                    .catch(function(error) {
                        console.log(error);
                    });
                }else{
                    component.set("v.wrapperInfo",result);
                    component.set("v.showTypeSelection",true);
                }
            }
        });
        
        $A.enqueueAction(action);
        
    },
    
    show: function(component, event, helper) {
        var msg = event.getParam("msg");
        if(msg === 'destroy'){
            component.set("v.showTypeSelection", true);
        }
        if(msg === 'close'){
            var workspaceAPI = component.find("workspace");
            workspaceAPI.getFocusedTabInfo().then(function(response) {
                var focusedTabId = response.tabId;
                console.log('focusedTabId ',focusedTabId);
                workspaceAPI.closeTab({tabId: focusedTabId});
            })
            .catch(function(error) {
                console.log(error);
            });
            //component.destroy();
        }
    }
})