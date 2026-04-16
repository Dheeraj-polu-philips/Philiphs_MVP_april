({
	 handleTestDetailClickEvent : function(component, event, helper){
        //document.title = "Test Archive";
        helper.retrieveProductTest(component, event);
        helper.fetchProductTestRecordType(component,event); 
        var userVar = component.get("v.userObj");
        var dummyUserVar = component.get("v.dummyUserName");
        if((userVar != 'undefined' && userVar != null && userVar.UserType == 'CspLitePortal') ||(dummyUserVar != 'undefined' && dummyUserVar != null) ){
            component.set("v.isLoggedIn",true);
        }
     },
    afterScriptsLoaded: function(component, event, helper) {
        var CTN = component.get("v.ProdCTN");
        console.log('var'+CTN);
        CTN = CTN.replace('/','_');
        $BV.ui("rr", "show_reviews", {
        productId: CTN
        });
        //console.log('bazaarvoice');
    },
    openBVPage : function(component, event, helper) {
         var CTN = component.get("v.ProdCTN");
        console.log('var'+CTN);
        CTN = CTN.replace('/','_');
        var urlEvent = $A.get("e.force:navigateToURL");
        var staticURL = $A.get("$Label.c.B2C_PTP_ReviewURL");
    urlEvent.setParams({
      //"url": 'https://philipsb2c--b2cdev--c.cs20.visual.force.com/apex/B2C_BVReview'
      "url": staticURL+'B2C_BVReview?ctn='+CTN 
    });
    urlEvent.fire();

    },
    openLoginComponent: function(component, event, helper) {             
        compId = 'c:B2C_PTP_LoginForm';
        var appEvent = $A.get("e.c:B2C_PTP_HowItWorksComponentEvent");
         appEvent.setParams({            
            "compid": compId
        });
        appEvent.fire();
    },
    openContactUsComponent : function(component, event, helper) {
		var appEvent = $A.get("e.c:B2C_PTP_ContactSupportEvent");
        appEvent.setParams({
            "compid": "c:B2C_PTP_ContactSupport"
        }).fire();
    }
})