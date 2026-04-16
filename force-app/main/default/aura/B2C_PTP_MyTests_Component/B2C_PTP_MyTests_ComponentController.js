({
	doInit : function(component, event, helper) {
		$A.createComponent(
            "c:B2C_PTP_BreadCrumbComponent",
            {
                "pageName" : "MyTestPage"
            },
            function(breadCrumb){
                if (component.isValid()) {
                    var myPage = component.find("breadCrumbDiv");
                    myPage.set("v.body", breadCrumb);
                }
            }
        ); 
        //Added below code to track mytest page
        /*var PageName = component.get("v.PageName");
      	document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
      	philips.analytics.trackAjax({
            pagename:PageName
        });*/
        var appEvent = $A.get("e.c:B2C_PTP_OmnitureEvent");
        var PageName = component.get("v.PageName");
        appEvent.setParams({
            "pageName" : PageName});
        console.log('PageName1301=='+component.get("v.PageName"));
 
        appEvent.fire();
        //ends here        
	}
})