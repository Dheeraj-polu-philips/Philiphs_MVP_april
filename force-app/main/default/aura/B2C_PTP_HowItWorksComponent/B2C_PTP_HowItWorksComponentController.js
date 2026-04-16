({handleLogin:function(component, event, helper) { 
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
      	//Added below code to track how it works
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
        helper.termsAndCondition(component, event, helper);
      	//ends here
      	//document.title = "How it works";
        var urlParams = helper.getQueryParams(component, event, location.search);
        component.set("v.locale", urlParams.locale);
        

        var userVar = component.get("v.userObj");
        var dummyUserVar = component.get("v.dummyUserName");
        if((userVar != 'undefined' && userVar != null && userVar.UserType == 'CspLitePortal') ||(dummyUserVar != 'undefined' && dummyUserVar != null) ){
            component.set("v.isLoggedIn",true);
           
        }
      else{
           helper.getAuthURL(component, event, helper,urlParams.locale); 
      }
      
    }, 
    openLoginComponent: function(component, event, helper) {             
       var appEvent = $A.get("e.c:B2C_PTP_HowItWorksComponentEvent");
               
         appEvent.setParams({            
            "compid": "c:B2C_PTP_LoginForm"
        });
        appEvent.fire();      
    },  
})