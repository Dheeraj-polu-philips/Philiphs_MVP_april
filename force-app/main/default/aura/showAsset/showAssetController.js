({
	doInit: function(component, event, helper) {
        console.log('inside doinit');
        helper.doInitHelperMethod(component, event, helper);
	},
   
    newAsset: function(component, event, helper) {
        helper.newAssetHelper(component, event, helper);
    },
    
    attachCase: function(component, event, helper) {
       helper.attachCaseHelper(component, event, helper);
    }    
})