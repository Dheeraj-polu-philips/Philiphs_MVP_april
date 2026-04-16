({ 
    scriptsLoaded: function(component, event, helper) {
        helper.loadfunction(component, event, helper);      
    },
    setlocale : function(component, event, helper)
    {
        console.log('**in setlocale');
        
        var params = { compId: "c:B2C_PTP_UserRegistration" },
            urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : '',
            localeObj = locale,
            locale = locale.replace('_','-');
        console.log('&&&&locale'+locale);
        component.set("v.locale", locale);
        component.set("v.localeString", localeObj);
        if(language == 'cy')
        {
            component.set("v.language", 'en_US');
        }
        //US630336
        else if(language == 'xh')
        {
            component.set("v.language", 'en_US');
        }
        else if(language == 'zu')
        {
            component.set("v.language", 'en_US');
        }
        else
        {
            component.set("v.language", language);        
        }
        helper.retrivePrivacyNoticeLink(component, event, helper,localeObj);
        //Added belwo to track user registration page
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
        //ends here
    },
    modelClose: function(component, event, helper) {
        var model = document.getElementById("info-modal-content");
        var modelBg = document.getElementById("info-modal-bg");
        model.classList.remove('slds-fade-in-open');
        modelBg.classList.remove('slds-fade-in-open');
        model.classList.add('slds-fade-in-close');
        modelBg.classList.add('slds-fade-in-close');
    },
    //Janraind Model Close
    janrainModelClose : function(component, event, helper) {
        var janrain = window.janrain || {};        
        janrain.capture.ui.modal.close();
    }
})