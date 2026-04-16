({
	doinit : function(component, event, helper) {
        var url1 = window.location.href,
        	url2 = location.search.split('locale=')[1];
        component.set("v.locale", url2);
        helper.handleLoad(component, event, helper);         
    }
})