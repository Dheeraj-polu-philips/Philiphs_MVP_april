({
    handleOnLoadHelperMethod : function(component, event, helper)  {
        var action = component.get('c.getAccountInfo');  
        action.setParams({ 
            recordId : component.get("v.RecordId"),
            objectName : component.get("v.ObjectName")
        });  
        action.setCallback(this, function(response) { 
            var state = response.getState();  
            if ( state === 'SUCCESS' && component.isValid() ) {
                //alert(JSON.stringify(response.getReturnValue()));
                component.set('v.AccountRec', response.getReturnValue()); 
            }  
        });  
        $A.enqueueAction(action);  
        
    },  
    
    handleAssetLoadHelperMethod : function(component, event, helper)  {
        var action = component.get('c.getProdInfo');  
        action.setParams({ 
            prodId : component.find('prdId').get('v.value')
            
        });  
        action.setCallback(this, function(response) { 
            var state = response.getState();  
            if ( state === 'SUCCESS' && component.isValid() ) {
                //alert(JSON.stringify(response.getReturnValue()));
                component.set('v.AssetName', response.getReturnValue()); 
                
            }  
        });  
        $A.enqueueAction(action);  
        
    },
    
    setFocusedTabLabel : function(component, event, helper) {
        var workspaceAPI = component.find("workspace");
        workspaceAPI.getFocusedTabInfo().then(function(response) {
            var focusedTabId = response.tabId;
            workspaceAPI.setTabLabel({
                tabId: focusedTabId,
                icon: "standard:asset_object",
                iconAlt: "Asset",
                label: "Asset Edit"
            });
        })
        .catch(function(error) {
            console.log(error);
        });
    },
    
    handleCancelHelper : function(component, event, helper) {
        var workspaceAPI = component.find("workspace");
        workspaceAPI.getFocusedTabInfo().then(function(response) {
            var focusedTabId = response.tabId;
            workspaceAPI.closeTab({tabId: focusedTabId});
            $A.get('e.force:refreshView').fire();
        })
        .catch(function(error) {
            console.log(error);
        });
    },
    
    handleUpdateCaseHelper : function(component, event, helper) {
        $A.util.addClass(component.find("spinner"), "slds-hide");
        var params = event.getParams(); //get event params
        var asstrecordId = params.response.id; //get record id
        var action = component.get('c.updateCaseInfo');  
        action.setParams({ 
            recordId : component.get("v.RecordId"),
            objectName : component.get("v.ObjectName"),
            assetPaylodId : asstrecordId
        }); 
        action.setCallback(this, function(response) { 
            var state = response.getState();  
            if ( state === 'SUCCESS' ) {
                this.handleSuccessHelper(component, event, helper);
            }  
        });  
        $A.enqueueAction(action); 
    },
    
    handleSuccessHelper : function(component, event, helper)  {
        var toastEvent = $A.get("e.force:showToast");
        var payload = event.getParams().response;
        var navService = component.find("navService");
        
        toastEvent.setParams({
            "title": "Success!",
            "type": 'success',
            "message": "Asset has been created successfully"
        });
        toastEvent.fire();
        this.handleCancelHelper(component, event, helper);
        /*
        var pageReference = {
            type: 'standard__recordPage',
            attributes: {
                "recordId": payload.id,
                "objectApiName": "Asset",
                "actionName": "view"
            }
        }
        event.preventDefault();
        navService.navigate(pageReference);*/
    }
})