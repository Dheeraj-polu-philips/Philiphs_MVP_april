({
	gotoURL : function (component, event, helper) {
    var urlEvent = $A.get("e.force:navigateToURL");
    urlEvent.setParams({
      "url": "/lang=de",
       "isredirect" :true
    });
    urlEvent.fire();
}}
})