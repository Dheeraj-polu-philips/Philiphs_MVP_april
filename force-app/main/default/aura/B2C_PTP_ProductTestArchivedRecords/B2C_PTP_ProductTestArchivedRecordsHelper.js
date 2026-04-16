({
	fetchProductTests : function(component,event) {
        var typeVal = component.find("TypeList").get("v.value"); 
         var searchText = component.get("v.searchText");
        var limitVarRecords = component.get("v.limitVar");
        var LocaleID= location.search.split('locale=')[1] ;
        var action = component.get("c.getProductTestsClosedRecords");
        action.setParams({ defaultRecords : limitVarRecords,
                           strLocale : LocaleID,
                          sortType : typeVal,
                          searchText : searchText});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {                
				component.set("v.ProductTests", response.getReturnValue());
                var newLimitVar = limitVarRecords + 3;
                component.set("v.limitVar", newLimitVar);
                var loadedProducts = response.getReturnValue().length;
                component.set("v.loadedProductTests", loadedProducts);
                if(searchText!='')
                {component.set("v.disabledLoadMore",true);} 
                console.log('20'+loadedProducts);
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
    fetchTotalProductTest : function(component,event) {
        var LocaleID= location.search.split('locale=')[1] ;
        var searchText = component.get("v.searchText");
	    var action = component.get("c.getTotalTestsClosedRecords");
        action.setParams({ strLocale : LocaleID,});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var productTestJSON = response.getReturnValue(); 
                component.set("v.totalProductTests",productTestJSON.length);
                var totalProducts = component.get("v.totalProductTests");
                var loadedProducts = component.get("v.loadedProductTests");                
                if(loadedProducts == 0 && searchText != '')
                {
                 component.set("v.disabledLoadMore",true);
                 component.set("v.noRecordFound", true);  
                }
                console.log('55'+loadedProducts);
                console.log('56'+totalProducts);
                if(loadedProducts >= totalProducts){
                    console.log('hi');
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