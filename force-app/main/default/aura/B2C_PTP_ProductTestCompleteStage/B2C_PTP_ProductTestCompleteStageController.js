({
	fetchProductTestdetails : function(component, event, helper){
        helper.fetchMyProductTests(component,event); 
        helper.handleLoad(component, event, helper); 
        helper.fetchProductTestRecordType(component,event);
        //Omniture
        var appEvent = $A.get("e.c:B2C_PTP_OmnitureEvent");
        var PageName = component.get("v.PageName");
        appEvent.setParams({
            "pageName" : PageName});
        appEvent.fire();
	}	
})