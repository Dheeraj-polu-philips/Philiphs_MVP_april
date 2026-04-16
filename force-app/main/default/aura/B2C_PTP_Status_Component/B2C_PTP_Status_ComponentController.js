({
    fetchProductTestdetails : function(component, event, helper){
    
    helper.FetchPTRStatus(component,event);
    helper.fetchMyProductTests(component,event);
    helper.fetchMyTotalProductTestReg(component,event);
    helper.fetchProductTestRecordType(component,event); 
   
    console.log('INside PTRStatus'+component.get("v.PTRStatus"));
	},
     openTestDetailComponent : function(component, event, helper) {
        
        var testid = event.target.getAttribute('data-testid');
        //Added below to track see more button per test
        var testname = event.target.getAttribute('data-testname').replace(/ /g,"_");
        console.log(testname);
        var PageName = component.get("v.PageName");
        //document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
        document.querySelector("[name='PHILIPS.METRICS.PAGENAME']").remove(); 
        var OmintureMetaPageName = document.createElement('meta');  
        OmintureMetaPageName.name ="PHILIPS.METRICS.PAGENAME" ;
        OmintureMetaPageName.content = PageName;
        document.getElementsByTagName('head')[0].appendChild(OmintureMetaPageName);
        
        philips.analytics.trackConversion({
            name: "interaction",
            description: "button:see_more" + ":" + PageName + ":" + testname,
            pagename: PageName
        });
        //console.log('pagename---101-->'+pagename);
        //ends here
        var appEvent = $A.get("e.c:B2C_PTP_TestDetailClickEvent");
        appEvent.setParams({            
            "productTestId" : testid,
            "compid": "c:B2C_PTP_TestDetail"
        }).fire();
    }
})