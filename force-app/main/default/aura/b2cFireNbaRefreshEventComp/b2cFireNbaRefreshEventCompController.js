({
    handleMessage:function(component, message){               
        if(message != null && message.getParam("lmsData") !=null){              
            var appEvt = $A.get("e.lightning:nextBestActionsRefresh");		
            appEvt.setParam("recordId", message.getParam("lmsData").value);
            appEvt.fire();
        }
    }, 
    
    dataChangeFlow : function(component, event, helper) {
        var eventParams = event.getParams();
        if(eventParams.changeType === "CHANGED") {
            //record is changed get via eventParams.changedFields
            // added by nithin vemula 
            console.log('Case Data Changed');
            var payload = {
                recordId: component.get("v.recordId")
            };
            var accRefresh = component.find("NBARefresh");
            accRefresh.publish(payload);
            var recordId = component.get("v.recordId");
            var appEvt = $A.get("e.lightning:nextBestActionsRefresh");		
            appEvt.setParam("recordId", recordId);
            appEvt.fire();
        }
    }
    
})