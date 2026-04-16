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
        console.log('Params'+params);
    },
    handleLoad : function(component, event, helper) { 
        var params = { compId: "c.B2C_PTP_EnlistmentThankyouPage" },
            urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : '',
            page;

        component.set("v.loc", locale);
        component.set("v.locale", locale);
        helper.retrieveFooterURL(component, locale);
        console.log('Hereee');
        },
retrieveFooterURL: function(component, LocID, callback) {
    var action = component.get("c.getLocaleGen");
        action.setParams({
            "LocID": LocID
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var Locale = response.getReturnValue();
                component.set("v.generalterms", Locale);
            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    }
})