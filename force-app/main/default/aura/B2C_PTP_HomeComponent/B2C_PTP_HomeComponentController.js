({ handleLogin:function(component, event, helper) { 
        var params = {};
  
        var urlEvent = $A.get("e.force:navigateToURL");       
        params.compId = event.target.getAttribute('data-compid');
        if(params.compId=='c:B2C_PTP_LoginForm')
        {
            var urlValue=component.get('v.url'); 
            philips.analytics.trackConversion ({
                name:"interaction",
                description:"button:login_or_register"
            });
            
        }
        if(params.compId=='c:B2C_PTP_UserRegistration')
        {
            var urlValue=component.get('v.Regurl'); 
            philips.analytics.trackConversion ({
                name:"interaction",
                description:"button:become_tester"
            });
            
        }
        urlEvent.setParams({
            "url": urlValue,
            "isredirect":true
        });
        
        urlEvent.fire();
        
    },
    callgetlocale: function(component, event, helper) {
       
        
        
        var urlParams = helper.getQueryParams(component, event, location.search);
        component.set("v.locale", urlParams.locale);
        component.set("v.language", urlParams.language);
        var userVar = component.get("v.userObj");
        var dummyUserVar = component.get("v.dummyUserName");
        helper.WarningMsg(component, event, helper);
        if((userVar != 'undefined' && userVar != null && userVar.UserType == 'CspLitePortal') ||(dummyUserVar != 'undefined' && dummyUserVar != null) ){
            component.set("v.isLoggedIn",true);
        }
        else{
              helper.getAuthURL(component, event, helper,urlParams.locale); 
        }
        //Added to track home page
        /*var PageName = component.get("v.PageName");
      	document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
      	philips.analytics.trackAjax({
            pagename:PageName
        });*/
     
        var appEvent = $A.get("e.c:B2C_PTP_OmnitureEvent");
        var PageName = component.get("v.PageName");
        appEvent.setParams({
            "pageName" : PageName});
        
        appEvent.fire();
        //ends here
        
    },
    openNewTestsComponent : function(component, event, helper) {
        var appEvent = $A.get("e.c:B2C_PTP_NewTestCompEvent");
        appEvent.setParams({
            "compid": "c:B2C_PTP_ProductOverview_Middle"
        }).fire();
        philips.analytics.trackConversion ({
            name:"interaction",
            description:"link:new_tests"
        });
        
        
    },
    openArchiveTestsComponent : function(component, event, helper) {
        
        var appEvent = $A.get("e.c:B2C_PTP_ArchiveTestEvent");
        appEvent.setParams({
            "compid": "c:B2C_PTP_TestArchiveComponent"
        }).fire();
        philips.analytics.trackConversion ({
            name:"interaction",
            description:"link:tests_archive"
        });
        
        
    },
    openRegistrationComponent : function(component, event, helper) {
        philips.analytics.trackConversion ({
            name:"interaction",
            description:"button:become_tester"
        });
        var label = $A.get("$Label.c.B2C_PTP_Dummy_Logout_URL");	
        var regUrl = label+'?language='+component.get("v.language")+'&locale='+component.get("v.locale")+'&pagename=userRegistration';
        window.location.replace(regUrl);
    },
    openHowItWorksComponent : function(component, event, helper) {
        var IdVal = event.target.id;
            
        var appEvent = $A.get("e.c:B2C_PTP_HowItWorksComponentEvent");
        appEvent.setParams({
            "compid": "c:B2C_PTP_HowItWorksComponent"
        }).fire();
        if(IdVal == 'read-more'){
            philips.analytics.trackConversion ({
                name:"interaction",
                description:"button:read_more"
            });
            
        }
        else{
            philips.analytics.trackConversion ({
                name:"interaction",
                description:"link:how_it_works"
            });
        } 
    },
    openLoginComponent: function(component, event, helper) {   
        var appEvent = $A.get("e.c:B2C_PTP_HowItWorksComponentEvent");
        appEvent.setParams({            
            "compid": "c:B2C_PTP_LoginForm"
        });
        appEvent.fire();
        philips.analytics.trackConversion ({
            name:"interaction",
            description:"button:login_or_register"
        });
        
    },
})