({
	openNewTestsComponent : function(component, event, helper) {
        var appEvent = $A.get("e.c:B2C_PTP_NewTestCompEvent");
        appEvent.setParams({
            "compid": "c:B2C_PTP_ProductOverview_Middle"
        }).fire();
        philips.analytics.trackConversion ({
            name:"interaction",
            description:"button:new_tests"
        });
	},
    openContactSupportComponent : function(component, event, helper) {
        var appEvent = $A.get("e.c:B2C_PTP_NewTestCompEvent");
        appEvent.setParams({
            "compid": "c:B2C_PTP_ContactSupport"
        }).fire();
        philips.analytics.trackConversion ({
            name:"interaction",
            description:"button:contact_us"
        });
	}
})