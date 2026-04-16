({
    doInit : function(component, event, helper) {
        var recordId = component.get("v.recordId");
        console.log("Record ID: " + recordId);
        
        var action = component.get("c.editClaim");
        action.setParams({ 
            "cid": recordId 
        });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var claim = response.getReturnValue();
                //var accc = claim.WC_Dealer_Sold_To_Identification__c != null ? claim.WC_Dealer_Sold_To_Identification__c : claim.Account__c;
                var accc = claim.Account__c;
                console.log('Response : ',JSON.stringify(claim));
                if(claim.WC_Status__c != 'Draft' && claim.WC_Status__c != 'Wait' && claim.WC_Status__c != 'Refused'){
                    component.set("v.clm",false);
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": "Claim is already submitted. You can't edit the claim",
                        mode: 'sticky',
                        variant : Error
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
                }
                else{
                    //component.set("v.clm",true);
                }
                component.set("v.claimData",claim);
                console.log("## accc==>",accc);
                component.set("v.actId",accc);
                if(accc != undefined){
                    console.log('Inside if');
                	helper.fetchAccountdetails(component,helper,event);
                }
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors && errors[0] && errors[0].message) {
                    console.error("Error message: " + errors[0].message);
                } else {
                    console.error("Unknown error");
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
    },
    
})