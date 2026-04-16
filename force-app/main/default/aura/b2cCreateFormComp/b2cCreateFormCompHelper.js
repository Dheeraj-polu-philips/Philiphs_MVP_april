({
    pageRefHelper: function(component, event,helper) {
        var page_Reference = component.get("v.pageReference");
        if(page_Reference != undefined){
            if(page_Reference.state.c__recId){
                var pageRefRecId = page_Reference.state.c__recId;
                component.set("v.pageRefRecId", pageRefRecId);
            }
            if(page_Reference.state.c__phKey){
                var pageRefPhoneNo = page_Reference.state.c__phKey;
                component.set("v.pageRefPhoneNo", pageRefPhoneNo);
            }
            if(page_Reference.state.c__domKey){
                var domVal = page_Reference.state.c__domKey;
                component.set("v.domainVal", domVal);
            }
        }
    }
})