/**
 * Created by jevgenisa on 22.07.2021.
 */

({
    close: function(component, event){
        var recordId = event.getParam("id");
        console.log(recordId);
        if (recordId){
             var navEvt=$A.get("e.force:navigateToSObject");
                navEvt.setParams({
                  "recordId": recordId,
                  "slideDevName": "detail"
                });
                navEvt.fire();
        }
        else{
            if(component.get("v.isRecordPageButton")){
                $A.get("e.force:closeQuickAction").fire();
                $A.get('e.force:refreshView').fire();
            }
            else{
                window.history.back();
                /*
                var navigateEvent = $A.get("e.force:navigateToObjectHome");
                navigateEvent.setParams({ "scope": component.get('v.objectName') });
                navigateEvent.fire();
*/
                /*
                var workspaceAPI = component.find("workspace");
                workspaceAPI.getFocusedTabInfo().then(function(response) {
                var focusedTabId = response.tabId;
                if (focusedTabId.isSubtab===true)
                    workspaceAPI.closeTab({tabId: focusedTabId});
                else{
                    //window.history.back();
                    workspaceAPI.closeTab({tabId: focusedTabId});
                    }
                })
                */
            }

        }
    }
});