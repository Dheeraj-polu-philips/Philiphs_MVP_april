({
    
    getUrlParameter : function(component, event, helper) {
        var sPageURL = decodeURIComponent(window.location.search.substring(1)),
            sURLVariables = sPageURL.split('&'),
            sParameterName,
            i;
        
        
        for (i = 0; i < sURLVariables.length; i++) {
            sParameterName = sURLVariables[i].split('=');
            
            if (sParameterName[0] === 'ErrorCode') {
                sParameterName[1] === undefined ? true : sParameterName[1];
            }
            if(sParameterName[0]=='ErrorDescription')
            { 
                try {
                    var obj = JSON.parse(sParameterName[1]);
                }
                catch(e)
                {
                    console.log(e);
                }
                
            }
            
            console.log('Param name : '+sParameterName[0]);
            console.log('Param value : '+sParameterName[1]);
        }
    },
    getLocale: function(component) {
        console.log("Hello");
        var action = component.get("c.getLocaleRecords");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var locations = response.getReturnValue(),
                    regions = [],
                    columns = [];
                locations.forEach(function(location) {
                    columns[location.Column__c] = columns[location.Column__c] || [];
                    columns[location.Column__c][location.Region__c] = columns[location.Column__c][location.Region__c] || [];
                    columns[location.Column__c][location.Region__c].push(location);
                });
                var formatedColumns = [];
                for (var number in columns) {
                    var formatedRegions = [],
                        column = {};
                    column.number = number;
                    for (var k in columns[number]) {
                        var region = {};
                        region.name = k;
                        region.values = columns[number][k];
                        formatedRegions.push(region);
                    }
                    column.regions = formatedRegions;
                    formatedColumns.push(column);
                }
                component.set("v.locRecords", formatedColumns);
                
            } else if (state === "INCOMPLETE") {
                console.log("Incomplete State");
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors && errors[0] && errors[0].message) {
                    console.log("Error message: " + errors[0].message);
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    }
    
})