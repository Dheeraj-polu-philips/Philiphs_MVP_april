({
    fetchFAQdetails : function(component, event, helper) {
      //	helper.addJqFile(component, event, helper);
        var appEvent = $A.get("e.c:B2C_PTP_OmnitureEvent");
        var PageName = component.get("v.PageName");
        appEvent.setParams({
            "pageName" : PageName});
        console.log('PageName1301=='+component.get("v.PageName"));
        
        appEvent.fire();
        
        var urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : ''
        var action = component.get("c.getFAQtopics");
        action.setParams({
            locale: locale 
        });
        component.set("v.locale",locale);
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('state:'+state);
            if (state === "SUCCESS") {
                var strResponseValue = response.getReturnValue();
                component.set("v.FAQTopics",response.getReturnValue());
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
    }
    ,
    scriptsLoad:function(component, event, helper){
     // helper.scriptsLoad(component, event, helper);
    }
})