({
	scriptsLoaded: function(component, event, helper) {
        console.log('here');
        helper.loadfunction(component, event, helper);   
    },
    setlocale : function(component, event, helper)
    {
        console.log('in setlocale');
        var params = { compId: "c:B2C_PTP_LoginForm" },
            urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : '',
            localeObj = locale,
            locale = locale.replace('_','_');
            component.set("v.locale", locale);
            component.set("v.localeString", localeObj);
           component.set("v.language", language);        
            
    },
    changeNavigation : function(component, event, helper) {             
        console.log('In changeNavigation');     
        compId = 'c:B2C_PTP_LoginForm';
        var appEvent = $A.get("e.c:B2C_PTP_HowItWorksComponentEvent");
         appEvent.setParams({            
            "compid": compId
        });
        appEvent.fire();
        console.log('Event Fired');
    },
})