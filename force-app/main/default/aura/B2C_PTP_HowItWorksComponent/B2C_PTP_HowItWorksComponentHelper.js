({
	getQueryParams: function(component, event, url) {
        var qs = url.substring(url.indexOf('?') + 1);
        if (qs) {
            var params = {},
                tokens,
                re = /[?&]?([^=]+)=([^&]*)/g;
            while (tokens = re.exec(qs)) {
                params[decodeURIComponent(tokens[1])] = decodeURIComponent(tokens[2]);
            }
           
            return params;
        } else {
            return false;
        }
    },
     
   getAuthURL: function(component, event,helper,locale) {
    
        var action = component.get("c.getLoginOrRegisterURL");    
       action.setParams({'locale':locale});
        action.setCallback(component, function(response) {
         var state = response.getState();
            if (state === "SUCCESS") {
                var authURL = response.getReturnValue();                
            
             // component.set("v.url","https://b2csit-philips1.cs105.force.com/producttesterprogram/services/auth/sso/Akamai_IDP");
           if(authURL != null){
                component.set("v.Regurl",authURL.regUrl);
                component.set("v.url",authURL.loginUrl);
                component.set("v.oldLogin",authURL.oldLogin);  
                }
              // helper.checkCookie(authURL.cooki);

            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });

       $A.enqueueAction(action);
    },
    termsAndCondition: function(component, event, helper){
        var customLabelLocale = $A.get("$Label.c.B2C_PTP_HowItWorks_TC");
        var urlParams = helper.getQueryParams(component, event, location.search);
        var splitLocale = customLabelLocale.split(',');
        for(var i = 0; i < splitLocale.length; i++) {
            if(splitLocale[i] == urlParams.locale){
                component.set("v.selectedlocale", true);
                break;
            }    
        }
    },
})