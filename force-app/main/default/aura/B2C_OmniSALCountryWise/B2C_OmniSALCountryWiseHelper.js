({
    pollApex : function(component, event, helper) { 
        helper.getDashboardData(component,event,helper);
        
        //execute getDashboardData() again after 1 sec each
        window.setInterval(
            $A.getCallback(function() { 
                helper.getDashboardData(component,event,helper);
            }), $A.get("{!$Label.c.Refresh_Interval}")
        );      
    },
    getDashboardData: function(component,event,helper) {

        var action = component.get("c.getCalculationsButton");
        console.log(" SLAThreshold" + component.get("v.SLAThreshold"));

        action.setParams({ 
            ButtonName : component.get("v.buttonName"),
            SLAThreshold : component.get("v.slaThreshold")
        });
        console.log(" action" + action);
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log(" state" + state);
            if(component.isValid() && state === "SUCCESS") {
                
                console.log(response.getReturnValue());
                component.set("{!v.wrapperList2}",response.getReturnValue());

            } else {
                console.log("Failed with state: " + state);
            }
        });
        
        
        $A.enqueueAction(action);
        
        
    },
    convertInObjForm : function(component, event, helper) {


        var action = component.get("c.getinWrapperForm");
        action.setParams({ 
            wrapperList : JSON.stringify(component.get("v.wrapperList")),
            
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log(response.getReturnValue());
            console.log(" state" + state);

            if(component.isValid() && state === "SUCCESS") {
 
                console.log(response.getReturnValue());
                component.set("{!v.wrapperList}",response.getReturnValue());

            } else {
                console.log("Failed with state: " + state);
            }
        });
        $A.enqueueAction(action);
        
    },
})