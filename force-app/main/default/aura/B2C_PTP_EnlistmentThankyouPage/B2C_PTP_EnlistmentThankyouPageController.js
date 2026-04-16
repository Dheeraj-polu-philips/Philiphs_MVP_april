({
	doinit : function(component, event, helper) {
        
        helper.handleLoad(component, event, helper); 
        //var isRej = component.get("v.isRejected");
        //console.log('isRejected:'+isRejected);
        var appEvent = $A.get("e.c:B2C_PTP_OmnitureEvent");
        var PageName = component.get("v.PageName");
        appEvent.setParams({
            "pageName" : PageName});
        appEvent.fire();
    },
    openNewTestsComponent : function(component, event, helper) {
        var appEvent = $A.get("e.c:B2C_PTP_NewTestCompEvent");
        appEvent.setParams({
            "compid": "c:B2C_PTP_ProductOverview_Middle"
        }).fire();
	},
})