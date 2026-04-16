({
	openAcceptFlowSubtab : function(component, event, helper) {
        var workspaceAPI = component.find("workspace");
        var recordId = component.get("v.caseId"); 
        var flowName = component.get("v.flowName");
        var flowUrl = '/flow/' + flowName + '?recordId=' + recordId + '&recordid=' + recordId + '&isRecommendationAccepted=true';
          
    
        workspaceAPI.getFocusedTabInfo().then(function(response) {
            var parentTabId = response.tabId;
            workspaceAPI.openSubtab({
                parentTabId: parentTabId,
                url: flowUrl,
                focus: true
            }).then(function(subTabId) {
           		console.log('Subtab opened with ID:', subTabId);
				component.set("v.subtabId" ,parentTabId );
                
               }).catch(function(error) {
                   console.error('Error opening subtab:', error);
               });
        }).catch(function(error) {
            console.log(error);
        });
    },        
})