({
    handleOnLoad : function(component, event, helper) {   
        document.title = "Asset Edit";
        $A.util.addClass(component.find("spinner"), "slds-hide");
        helper.handleOnLoadHelperMethod(component, event, helper);
        helper.setFocusedTabLabel(component, event, helper);
    },
    
    handleSuccess : function(component, event, helper) {
        helper.handleUpdateCaseHelper(component, event, helper);
    },
    
    handleCreateAsset : function(component, event, helper) {   
        component.find("assetForm").submit();
        $A.util.removeClass(component.find("spinner"), "slds-hide");
    },
    
    onProductChange : function(component, event, helper) {
        helper.handleAssetLoadHelperMethod(component, event, helper);
    },
    
    handleCancel : function(component, event, helper) {
        helper.handleCancelHelper(component, event, helper);
    }
})