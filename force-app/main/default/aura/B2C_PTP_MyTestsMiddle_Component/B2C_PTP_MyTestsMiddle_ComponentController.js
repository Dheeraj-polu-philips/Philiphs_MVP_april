({
	retreiveMyTests : function(component,event,helper) { 
        console.log('Middle component');
    	helper.fetchMyProductTests(component,event);
        helper.fetchMyTotalProductTest(component,event); 
        helper.fetchMyClosedProductTests(component,event);
        helper.fetchMyClosedTotalProductTest(component,event);
		//helper.fetchProductTestRecordType(component,event);       
     
    },
    loadMoreRecordsApproved : function(component,event,helper){  
       var appEvent = component.getEvent("productTestEvt");
                    appEvent.setParams({            
                        "isMyOpenTest": true
                    });
        appEvent.fire();
    },
    
    loadMoreRecordsClosed : function(component,event,helper){  
       var appEvent = component.getEvent("productTestEvt");
                    appEvent.setParams({            
                        "isMyOpenTest": false
                    }).fire();
    },
    
    retreiveMyTestsEvent : function(component,event,helper) { 
        if(event.getParam("isMyOpenTest") == true){
        helper.fetchMyProductTests(component,event);
        helper.fetchMyTotalProductTest(component,event); 
        }
        else if(event.getParam("isMyOpenTest") == false){
        helper.fetchMyClosedProductTests(component,event);
        helper.fetchMyClosedTotalProductTest(component,event); 
        }
    },
    
     openClosedTestDetailComponent : function(component, event, helper) {
        var testid = event.target.getAttribute('data-testid');
        var ProductCTN = event.target.getAttribute('data-ProdCTN');
        var LocaleID= location.search.split('locale=')[1] ;
         
        var appEvent = $A.get("e.c:B2C_PTP_ClosedTestDetailClickEvent");
        appEvent.setParams({            
            "productTestId" : testid,
            "compid": "c:B2C_PTP_ProductTestReviews",
            "BVResourceName" : "BVJS_"+LocaleID,
            "ProdCTN" : ProductCTN,
            "pageName" : "MyTestDetailPage"
        }).fire();
	},
    getPTR : function(component,event,helper) {
        
        var testid = event.target.getAttribute('data-testid');
        component.set("v.testid1",testid);
        console.log('testid'+testid);
 		var action = component.get("c.getMyPTR");
        action.setParams({ ptID : testid});
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('state :'+state);
            if (state === "SUCCESS") { 
                console.log('response.getReturnValue()'+response.getReturnValue());
                var ProductTestRegRec  = response.getReturnValue();
                console.log('ProductTestRegRec'+ProductTestRegRec);
                if(ProductTestRegRec != null && ProductTestRegRec.length > 0){
                    var PtrReviewsLeft = ProductTestRegRec[0].Number_of_Reviews_Left__c;
                    var PtrStatus = ProductTestRegRec[0].Status__c;
                    console.log("ptrstatus"+PtrStatus);
                    console.log("PtrReviewsLeft"+PtrReviewsLeft);
                    component.set("v.ptrStatus",PtrStatus);
                    component.set("v.reviewsLeft",PtrReviewsLeft);
                    helper.openReviewStageComponent(component,event);
                }
            }            
            else if (state === "INCOMPLETE") {
                // do something
            }            
            else if (state === "ERROR") {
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
	},
    stopOnclickParentEvent : function(component, event, helper) { //added by Raju: to prevent parent onClick event
        event.stopPropagation();
    },
     openTestDetailComponent : function(component, event, helper) {
        
        var testid = event.target.getAttribute('data-testid');
         var myTestid = event.target.getAttribute('id');
        
        //Added below to track see more button per test
        var testname = event.target.getAttribute('data-testname').replace(/ /g,"_");
        console.log('testname-->'+testname);
        var PageName = component.get("v.PageName");
         if(PageName == '' || PageName == null || PageName == undefined){
             PageName = 'MyTestPage';
         }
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