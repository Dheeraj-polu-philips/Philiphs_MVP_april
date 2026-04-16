({
    doInit : function(component, event, helper) {
        var workspaceAPI = component.find("workspace");
    	workspaceAPI.getFocusedTabInfo().then(function(response) {
        var focusedTabId = response.tabId;
        workspaceAPI.setTabLabel({
            tabId: focusedTabId,
            label: "WhatsApp Dashboard" //set label you want to set
        });
        })
        helper.getAllCountries(component, event, helper);
        helper.getDashboardDataHelper(component, event, helper,  'Care');
        helper.getDashboardDataHelper(component, event, helper, 'OS');
	},  
    handleCountryChange : function(component, event, helper){ 
        helper.getDashboardDataHelper(component, event, helper,  'Care');
        helper.getDashboardDataHelper(component, event, helper, 'OS'); 
    } 
})