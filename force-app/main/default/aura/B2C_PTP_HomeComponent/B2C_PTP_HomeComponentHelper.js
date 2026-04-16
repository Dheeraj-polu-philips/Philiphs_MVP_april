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
    } , 
    getAuthURL: function(component, event,helper,locale) {
        
        var action = component.get("c.getLoginOrRegisterURL");    
        action.setParams({'locale':locale});
        action.setCallback(component, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var authURL = response.getReturnValue();                
                //  component.set("v.url",authURL.pageUrl);
                // alert(authURL.pageUrl);
                component.set("v.Regurl",authURL.regUrl);
                component.set("v.url",authURL.loginUrl);
                component.set("v.oldLogin",authURL.oldLogin);  
                
                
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
    WarningMsg: function(component, event, helper){ // story-1171961
        var customLabelLocale = $A.get("$Label.c.B2C_PTP_Warning_Msg_HomePage");
        var urlParams = helper.getQueryParams(component, event, location.search);
        var splitLocale = customLabelLocale.split(',');
        for(var i = 0; i < splitLocale.length; i++) {
            if(splitLocale[i] == urlParams.locale){
                component.set("v.WarningMessage", true);
                break;
            }    
        }
    },
    
})