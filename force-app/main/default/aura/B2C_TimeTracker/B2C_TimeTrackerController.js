({
    onStatusChanged : function(component, event, helper) {
        var statusId = event.getParam('statusId');
        var channels = event.getParam('channels');
        var statusName = event.getParam('statusName');
        var statusApiName = event.getParam('statusApiName');
        if(channels!= undefined && channels.length){
            component.set("v.channelAvailable",true);
        }else{
            component.set("v.channelAvailable",false);
        }
        var findChildComp=component.find('focusTabLwc');
        //findChildComp.presenceValueChange(component.get("v.channelAvailable"));
    },
    
    onConnectionError : function(component, event, helper) {
        var findChildComp=component.find('focusTabLwc');
        //findChildComp.omniConnecError();
    },
    
    onOmniLogout : function(component, event, helper) {
        var findChildComp=component.find('focusTabLwc');
        //findChildComp.omniLogout();
    }
    
})