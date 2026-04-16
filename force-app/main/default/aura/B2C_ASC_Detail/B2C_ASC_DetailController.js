({
    doInit : function(component, event, helper) {        
        helper.getColumnAndAction(component);
        helper.getAccounts(component, helper);
         
        var workspaceAPI = component.find("workspace");
        workspaceAPI.getFocusedTabInfo().then(function(response) {
            var focusedTabId = response.tabId;
            workspaceAPI.setTabLabel({
                tabId: focusedTabId,
                label: "ASC Master Data",
                icon: "action:approval"
            });
        })
        .catch(function(error) {
            console.log(error);
        });
 
    },
    handleRowAction: function (component, event, helper) {
        var action = event.getParam('action');
        helper.deleteRecord(component, event);  
    },
    onSave : function (component, event, helper){
        helper.updateRecord(component, event, helper);
    },
    
    
})