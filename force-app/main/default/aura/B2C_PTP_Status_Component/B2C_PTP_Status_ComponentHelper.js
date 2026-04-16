({
	fetchMyProductTests  : function(component,event) {
		var productTestId = component.get("v.testId");
        
        var action = component.get("c.getSelectedPTRecord");
        action.setParams({ productTestRecId : productTestId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {                
				component.set("v.ProductTestRecord", response.getReturnValue());
                var productTest = response.getReturnValue();
                $A.createComponent(
                    "c:B2C_PTP_BreadCrumbComponent",
                    {
                        "pageName" : "MyTestDetailPage", 
                        "productTestName" : productTest.Name 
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
    },
    fetchMyTotalProductTestReg : function(component,event) {
     
        var productTestId = component.get("v.testId");
        var action = component.get("c.getTrackingNumber");
        action.setParams({ productTestRecId : productTestId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {           
               var UserproductTrackingRecord = response.getReturnValue();
                console.log('UserproductTrackingRecord--->'+UserproductTrackingRecord);
               component.set("v.trackingNumberPresent",UserproductTrackingRecord) ;  
                if(UserproductTrackingRecord == "null" || UserproductTrackingRecord == null)
                {
                    component.set("v.TracknTraceButton",false);
                }
                else
                {
                    if(UserproductTrackingRecord.includes("https://") || UserproductTrackingRecord.includes("http://"))
                    {
                  		component.set("v.TracknTraceButton",true);  
                	}
                    else
                    {
                    var url = 'https://' + UserproductTrackingRecord ;
                    component.set("v.trackingNumberPresent",url) ;
                    component.set("v.TracknTraceButton",true); 
                    }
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
                var res = response.getReturnValue();
                
				component.set("v.ptRecordType", res.recTypeName);
                component.set("v.isReturnProduct", res.isReturnProduct);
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
    },
    FetchPTRStatus : function(component,event){
        var productTestId = component.get("v.testId");
        var action = component.get("c.getMyPTR");
        action.setParams({ ptID : productTestId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {                
                var res = response.getReturnValue();
                console.log('res------>'+JSON.stringify(res));
                component.set("v.ProductRegTestRec", res);
                if(res[0] != null && res[0] != undefined && res[0] != ''){
                    component.set("v.PTRStatus",res[0].Status__c);
                    console.log('PTRSTATUS After set'+component.get("v.PTRStatus"));
                }
                if(component.get("v.PTRStatus") == 'Product Test'){
                   component.set("v.StatusProductTesting", true);
                } if(component.get("v.PTRStatus") == 'Product Sent'){ 
                    component.set("v.StatusProductSent", true);
                }else if(component.get("v.PTRStatus") =='Approved'){
                    component.set("v.StatusProductSent", true);
                }else if(component.get("v.PTRStatus") =='Review'){
                     if(res[0] != null && res[0] != undefined && res[0] != ''){
                    component.set("v.PTRStatus",res[0].Status__c);
                    console.log('PTRSTATUS After set'+component.get("v.PTRStatus"));
               		 }
                    var appEvent = $A.get("e.c:B2C_PTP_ReviewStageClickEvent");
                    appEvent.setParams({            
                        "compid": 'c:B2C_PTP_ProductReviewStage',
                        "productTestId": productTestId,
                        "PTRStatus": res[0].Status__c,
                        "StatusProductSent" : false,
                        "StatusProductTesting" : false,
                        "StatusReturnProduct" : false
                    }).fire();
                }
                 
            }            
        });        
        $A.enqueueAction(action);
    },
     getQueryParams: function(component, event, url) {
        var qs = url.substring(url.indexOf('?') + 1);
        if (qs) {
            var params = {},
                tokens,
                re = /[?&]?([^=]+)=([^&]*)/g;
            while (tokens = re.exec(qs)) {
                params[decodeURIComponent(tokens[1])] = decodeURIComponent(tokens[2]);
            }
            
            return params;
        } else {
            return false;
        }
    }
})