({
	fetchMyProductTests  : function(component,event) {
		var productTestId = component.get("v.testId");
        console.log('productTestId:'+productTestId);
        var action = component.get("c.getSelectedPTRecord");
        action.setParams({ productTestRecId : productTestId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {    
                var pt = response.getReturnValue();
                console.log('rec id'+pt);
				component.set("v.ProductTestRecord", response.getReturnValue());               
            }            
            else if (state === "INCOMPLETE") {
            }            
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                    }
                } else {
                }
            }
        });        
        $A.enqueueAction(action);
    },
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
    },
    fetchProductTestRecordType  : function(component,event) {
		var productTestId = component.get("v.testId");
        var action = component.get("c.getSelectedPTRecordType");
        action.setParams({ productTestRecId : productTestId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {                
				var res = response.getReturnValue();
                component.set("v.ptRecordType", res.recTypeName);
                component.set("v.isReturnProduct", res.isReturnProduct);
                console.log("recordtype"+component.get("v.ptRecordType"));
               }            
            else if (state === "INCOMPLETE") {
            }            
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                    }
                } else {
                }
            }
        });        
        $A.enqueueAction(action);
    }
})