({
	fetchMyProductTests : function(component,event) {
        
        var limitVarRecords = component.get("v.limitVar");
 		var action = component.get("c.getMyProductTestsApprovedRecords");
        action.setParams({ defaultRecords : limitVarRecords});
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('state : '+state);
            if (state === "SUCCESS") {  
                var ProductTestRec  = response.getReturnValue();
                console.log('state : '+ProductTestRec);
                if(ProductTestRec != null && ProductTestRec.length > 0){
                    var PtrReviewsLeft = ProductTestRec[0].Product_Test_Registrations__r[0].Number_of_Reviews_Left__c;
                    var PtrStatus = ProductTestRec[0].Product_Test_Registrations__r[0].Status__c;
                    component.set("v.PTestApprovedRecords", ProductTestRec);             
                    
                    var newLimitVar = limitVarRecords + 3;
                    component.set("v.limitVar", newLimitVar);
                    var loadedProducts = response.getReturnValue().length;
                    component.set("v.loadedProductTests", loadedProducts);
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
        fetchMyTotalProductTest : function(component,event) {
	    var action = component.get("c.getTotalMyApprovedTestsRecords");
        action.setCallback(this, function(response) {
            var state = response.getState();
                
            if (state === "SUCCESS") {
				
                var productTestJSON = response.getReturnValue(); 
            	if(productTestJSON != null){
                    component.set("v.totalProductTests",productTestJSON.length);
                }
               
                var loadedProducts = component.get("v.loadedProductTests");
                var totalProducts = component.get("v.totalProductTests");                
                if(loadedProducts >= totalProducts){
                    component.set("v.disabledLoadMore",true);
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
    fetchMyClosedProductTests : function(component,event) {
        
        var limitVarRecords = component.get("v.limitVar");
 		var action = component.get("c.getMyProductTestsClosedRecords");
        action.setParams({ defaultRecords : limitVarRecords});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {  
                var ProductTestRec  = response.getReturnValue();
                if(ProductTestRec != null){
                    
                    component.set("v.PTestClosedRecords", ProductTestRec);                
                    var newLimitVar = limitVarRecords + 3;
                    component.set("v.limitVar", newLimitVar);
                    var loadedProducts = response.getReturnValue().length;
                    component.set("v.loadedProductTestsClosed", loadedProducts);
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
       fetchMyClosedTotalProductTest : function(component,event) {
	    var action = component.get("c.getTotalMyClosedTestsRecords");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
				
                var productTestJSON = response.getReturnValue(); 
                if(productTestJSON != null){
                    component.set("v.totalProductTestsClosed",productTestJSON.length);
                }
               // component.set("v.totalProductTestsClosed",productTestJSON.length);
                var loadedProducts = component.get("v.loadedProductTestsClosed");
                var totalProducts = component.get("v.totalProductTestsClosed");
                if(loadedProducts >= totalProducts){
                    component.set("v.disabledLoadMoreClosed",true);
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
     openReviewStageComponent : function(component, event, helper) {
        console.log('Chiru debug');
        var testId = component.get("v.testid1");
        console.log('tstid'+testId); 
        var testNoReview = component.get("v.reviewsLeft"); 
        console.log('testNoReview'+testNoReview);
        var PTRstatus = component.get("v.ptrStatus");
        console.log('PTRstatus'+PTRstatus); 
        var compIdForStatus;
         if(PTRstatus=='Product Sent' && testNoReview != 0){ 
             console.log('PTRstatus'+PTRstatus); 
             compIdForStatus = 'c:B2C_PTP_Status_Component';
             var StatusProductSent = true;
         }else if(PTRstatus=='Approved' && testNoReview != 0){
             compIdForStatus = 'c:B2C_PTP_Status_Component';
             var StatusProductSent = true;
         }else if(PTRstatus == 'Product Test' && testNoReview != 0){
             compIdForStatus = 'c:B2C_PTP_Status_Component';
             var StatusProductTesting = true;
         }else if(PTRstatus == 'Return Product'){
             compIdForStatus = 'c:B2C_PTP_Status_Component';
             var StatusReturnProduct = true;
         }else if(PTRstatus == 'Review' && testNoReview != 0){
             console.log('PTRstatus'+PTRstatus);
             compIdForStatus = 'c:B2C_PTP_ProductReviewStage';
         }
         else
         {
             compIdForStatus = 'c:B2C_PTP_ProductReviewStage';
         }
         console.log("***StatusProductSent:"+StatusProductSent);
         var appEvent = $A.get("e.c:B2C_PTP_ReviewStageClickEvent");
         appEvent.setParams({            
            "compid": compIdForStatus,
            "productTestId": testId,
            "PTRStatus": PTRstatus,
            "StatusProductSent" : StatusProductSent,
            "StatusProductTesting" : StatusProductTesting,
            "StatusReturnProduct" : StatusReturnProduct
        }).fire();
         console.log("***StatusProductSent1:"+StatusProductSent);
	}
    
})