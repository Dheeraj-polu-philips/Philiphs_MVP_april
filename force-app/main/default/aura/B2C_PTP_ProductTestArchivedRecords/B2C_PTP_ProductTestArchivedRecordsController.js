({
	handleRefreshArchiveListEvent : function(component,event,helper) { 
    	helper.fetchProductTests(component,event);
        helper.fetchTotalProductTest(component,event);  
    },
    loadMoreRecords : function(component,event,helper){  
        var cmpEvent = component.getEvent("productTestEvt");
        cmpEvent.fire();
    },
    openClosedTestDetailComponent : function(component, event, helper) {
        //Added below to track enlist button
        var testname = event.target.getAttribute('data-testname').replace(/ /g,"_");
        var PageName = component.get("v.PageName");
      	document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
        philips.analytics.trackConversion({
                name: "interaction",
            description: "button:see_the_results" + ":" + PageName + ":" + testname,
            pagename: PageName
            });
        //ends here
        var testid = event.target.getAttribute('data-testid');
        var ProductCTN = event.target.getAttribute('data-ProdCTN');
        console.log('CTN IS-->'+ProductCTN);
        var LocaleID= location.search.split('locale=')[1] ;
        var appEvent = $A.get("e.c:B2C_PTP_ClosedTestDetailClickEvent");
        appEvent.setParams({            
            "productTestId" : testid,
            "compid": "c:B2C_PTP_ProductTestReviews",
            "BVResourceName" : "BVJS_"+LocaleID,
            "ProdCTN" : ProductCTN
        }).fire();
	},
    handleSearch : function(component,event,helper){
        var cmpTarget = component.find('toggle');
        $A.util.addClass(cmpTarget, 'showClear');
         $A.util.removeClass(cmpTarget, 'showSearch');
       	var cmpEvent = component.getEvent("productTestEvt");
        cmpEvent.fire();
    },
    clearSearch : function(component,event,helper){ 
        component.set("v.limitVar", 3); 
        component.set("v.disabledLoadMore",false);
        component.set("v.searchText", ""); 
        component.set("v.noRecordFound", false);
        var cmpTarget = component.find('toggle');
        $A.util.addClass(cmpTarget, 'showSearch');
         $A.util.removeClass(cmpTarget, 'showClear');
       	var cmpEvent = component.getEvent("productTestEvt");
        cmpEvent.fire();
    },
    handleSort : function(component, event) {
        component.set("v.warnings", null);
        component.set("v.limitVar", 3); 
        var cmpEvent = component.getEvent("productTestEvt");
        cmpEvent.fire();
    }
})