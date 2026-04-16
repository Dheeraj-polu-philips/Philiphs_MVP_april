({
	retrieveProductTest : function(component, event, helper) {
        var strUrl = location.search;
        var strUrlArray = strUrl.split('?');
        strUrl = strUrlArray[1];
        strUrlArray = strUrl.split('&');
        var productTestId;
        for (var i = 0; i < strUrlArray.length; i++){            
            var newstrArray = strUrlArray[i].split('=');
            if(newstrArray[0] == "testid"){
                productTestId = newstrArray[1];
            } 
            if(newstrArray[0] == "testNumber"){
                productTestId = newstrArray[1];
            } 
        } 
        //console.log('productTestId:'+productTestId);
        if(productTestId == null){
            productTestId = component.get("v.testId");
            console.log('productTestId:'+productTestId);
        }
        console.log('productTestId:'+productTestId);
        var action = component.get("c.getSelectedPTRecord");
        action.setParams({ productTestRecId : productTestId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {                
				component.set("v.ProductTestRec", response.getReturnValue());
                var productTest = response.getReturnValue();
                var page = component.get("v.pageName");
                if(!page){
                    page = "ArchiveTestDetailPage";
                }                
                $A.createComponent(
                    "c:B2C_PTP_BreadCrumbComponent",
                    {
                        "pageName" : page,
                        "productTestName" :productTest.Name
                    },
                    function(breadCrumb){
                        if (component.isValid()) {
                            var myPage = component.find("breadCrumbDiv");
                            myPage.set("v.body", breadCrumb);
                        }
                    }
                );
            }            
            else if (state === "INCOMPLETE") {
                console.log('INCOMPLETE:');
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
    fetchProductTestRecordType  : function(component,event) {
		var productTestId = component.get("v.testId");
        var action = component.get("c.getSelectedPTRecordType");
        action.setParams({ productTestRecId : productTestId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {                
				component.set("v.ptRecordType", response.getReturnValue());
                console.log("recordtype"+component.get("v.ptRecordType"));
               }            
            else if (state === "INCOMPLETE") {
            }            
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                    }
                } else {
                }
            }
        });        
        $A.enqueueAction(action);
    }
})