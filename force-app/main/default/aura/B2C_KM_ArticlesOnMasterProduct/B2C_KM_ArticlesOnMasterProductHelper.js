({
	getArticles : function(component, event, helper) {
        var action = component.get("c.GetArticlesOfMasterProduct");
        action.setParams({
            mpId : component.get("v.recordId"),
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state == 'SUCCESS') {
                var result = response.getReturnValue();
                console.log(result);
                var headers=[];
                var fieldAPIName=[];
                var articles=[];
                if(result != null) {
                    if(result.headers != null) {
                        for(var i=0; i < result.headers.length; i++) {
                            if(result.headers[i].Field_API__c != "ArticleNumber") {
                                headers.push({
                                    label: result.headers[i].MasterLabel,
                                    fieldName: result.headers[i].Field_API__c,
                                    sortable: true,
                                });
                            } else {
                                headers.push({
                                    label: result.headers[i].MasterLabel,
                                    fieldName: "linkName",
                                    type: "url",
                                    sortable: true,
                                    typeAttributes: {
                                        label: { 
                                            fieldName: result.headers[i].Field_API__c 
                                        }, 
                                        target: "_self"
                                    }
                                });
                            }
                        }
                        component.set("v.headers", headers);
                    }
                    if(result.articles != null) {
                        var records = result.articles;
                        records.forEach(function(record){
                            record.linkName = "/"+record.Id;
                        });
                        component.set("v.articleList", records);
                        helper.sortData(component, component.get("v.sortedBy"), component.get("v.sortedDirection"));
                    }
                }
                this.toggleSpinner(component, event);
            } else {
                console.log(' State is >>> ' + state);
                console.log(' Error is >>> ');
                console.log(response.getError());
                this.toggleSpinner(component, event);
            }
        });
        $A.enqueueAction(action);
	},
    
    toggleSpinner: function (component, event) {
        var spinner = component.find("spinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    
    sortData: function (component, fieldName, sortDirection) {
        var data = component.get("v.articleList");
        var reverse = sortDirection !== 'asc';
        //sorts the rows based on the column header that's clicked
        data.sort(this.sortBy(fieldName, reverse))
        component.set("v.articleList", data);
    },
    
    sortBy: function (field, reverse, primer) {
        var key = primer ?
            function(x) {return primer(x[field])} :
            function(x) {return x[field]};
        //checks if the two rows should switch places
        reverse = !reverse ? 1 : -1;
        return function (a, b) {
            return a = key(a), b = key(b), reverse * ((a > b) - (b > a));
        }
    }
})