({
	openHowItWorksComponent : function(component, event, helper) {
		var appEvent = $A.get("e.c:B2C_PTP_HowItWorksComponentEvent");
        appEvent.setParams({
            "compid": "c:B2C_PTP_HowItWorksComponent"
        }).fire();
    },
    openContactUsComponent : function(component, event, helper) {
		var appEvent = $A.get("e.c:B2C_PTP_ContactSupportEvent");
        appEvent.setParams({
            "compid": "c:B2C_PTP_ContactSupport"
        }).fire();
    },
    doInit : function(component, event, helper) {
        var params = { compId: "c:B2C_PTP_ProductOverview_Middle" },
            urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : '',
            page,id;
        component.set("v.locale", locale);
        var waitingPanel = component.find("waitingPanel");
        //Adding line no 29 to send locale obj to B2C_PTP_ProductTestRecords component
        $A.util.removeClass(waitingPanel, 'slds-hide');
        $A.createComponent(
            "c:B2C_PTP_ProductTestRecords",
            {
                "userObj" : component.get("v.userObj"),
                "loginForEnlistWrap" : component.get("v.loginForEnlistWrap"),
                "localeObj" : component.get("v.locObj")
            },
            function(homepageCom){
                //Add the new button to the body array
                if (component.isValid()) {
                    var myPage = component.find("recordDiv");
                    myPage.set("v.body", homepageCom);
                }
                $A.util.addClass(waitingPanel, 'slds-hide');
            }
        );
        $A.createComponent(
            "c:B2C_PTP_BreadCrumbComponent",
            {
                "pageName" : "TestPage"
            },
            function(breadCrumb){
                if (component.isValid()) {
                    var myPage = component.find("breadCrumbDiv");
                    myPage.set("v.body", breadCrumb);
                }
            }
        );
 		//Added below to tarck test overview page
        /*try{
             var PageName = component.get("v.PageName");
      	document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
      	philips.analytics.trackAjax({
            pagename:PageName
        }); 
        }
        catch(err){
            console.log('@@omnierror:'+err);
            
        }*/
      	var appEvent = $A.get("e.c:B2C_PTP_OmnitureEvent");
        var PageName = component.get("v.PageName");
        appEvent.setParams({
            "pageName" : PageName});
        console.log('PageName1301=='+component.get("v.PageName"));
 
        appEvent.fire();
        //ends here        
    }
})