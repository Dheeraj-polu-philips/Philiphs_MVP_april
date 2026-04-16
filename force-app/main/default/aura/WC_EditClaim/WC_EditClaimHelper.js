({
    fetchAccountdetails : function(component,event,helper) {
        console.log('*************************************',component.get("v.actId"));
        var recordId = component.get("v.actId");
        var action = component.get("c.fetchSoldToAccountDetails");
        action.setParams({
            "actId" : recordId
        });
        action.setCallback(this, function(a){
            var state = a.getState(); // get the response state
            if(state == 'SUCCESS') {
                var result = a.getReturnValue();
                console.log('Edit Result : ',JSON.stringify(result));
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
                    console.log('result where shipto length > 0'+result);
                    component.set("v.wrapperInfo",result);
                    component.set("v.clm",true);
                }
            }
        });
        $A.enqueueAction(action);
        
    }
})