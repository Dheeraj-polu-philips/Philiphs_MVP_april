({
    callgetlocale: function(component, event, helper) {
         //Added to track country selector page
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
        var url1 = window.location.href,
        	url2 = location.search.split('locale=')[1];
        helper.getLocale(component);
    }
})