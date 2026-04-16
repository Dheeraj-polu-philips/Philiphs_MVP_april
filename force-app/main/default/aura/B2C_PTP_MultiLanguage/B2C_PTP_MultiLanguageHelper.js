({
	loadMultiLanguage: function(component, event, helper ) {
       var urlParams = helper.getQueryParams(component, event, location.search);
        var locale = (urlParams.locale) ? urlParams.locale : '';
        component.set('v.localeLang',locale );
       // alert('locale:'+locale);
        var action = component.get("c.getProductTestMultiLanguage");
       
        //console.log('LOcid in container' + LocID);
        action.setParams({
            "locale": locale
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            //alert('state'+state);
            if(state === "SUCCESS") {
                console.log('1234'+response.getReturnValue());         
                component.set("v.localeRecords", response.getReturnValue());
                console.log(response.getReturnValue());
                var count = component.get("v.localeRecords").length;
                if(count > 1)
                    component.set(("v.showMultiLanguage"), true);
                //  alert("From error: " + component.get("v.showMultiLanguage"));
            } else {
                // alert("From error: " + state);
                
                console.log('Problem getting account, response state: ' + state);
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
    }
})