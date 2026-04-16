({
    doInit : function(component, event, helper) {
        var d = new Date();
        var n = d.getFullYear();
        component.set("v.currentYear",n);
        helper.getUrlParameter(component, event, helper);
        helper.getLocale(component);
    }
})