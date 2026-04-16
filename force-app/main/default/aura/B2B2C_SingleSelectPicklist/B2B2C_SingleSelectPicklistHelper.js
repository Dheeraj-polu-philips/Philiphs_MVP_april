({
	getPicklistValues : function(component, event, helper) {
		var action = component.get("c.getPicklistSelectOptions");		        
        action.setParams({ objectName : component.get("v.objectAPIName"),
                           fieldName  : component.get("v.fieldAPIName")});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.valueList", response.getReturnValue());                
                var valueList = response.getReturnValue();
                var options = [];
                for(var i=0; i< valueList.length; i++){
                    options.push({
                       'label' : valueList[i].picklable,
                       'value' : valueList[i].pickVal
                   });
                }                
                var picklistV = component.find('picklist');
                picklistV.set('v.options', options);
                var fvalue = component.get("v.fieldValue");
                var defaultVal = component.get("v.defaultValue");
               
                if((!fvalue || fvalue == '') && (defaultVal != null || defaultVal != '')){                    
                    component.set("v.fieldValue",defaultVal);
                }else{
                    component.set("v.fieldValue",fvalue);
                }                
                var fVal = component.get("v.fieldValue");
            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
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
    onChangePickVal : function(component, event, helper, eventName){
        console.log('***eventName:'+eventName);
        if(eventName == 'B2B2C_CountryOnChangeEvent'){
            var picklistVal = component.get("v.fieldValue");
            var appEvent = $A.get("e.c:B2B2C_CountryOnChangeEvent");
            appEvent.setParams({            
                "changedCountry" : picklistVal
            }).fire();
        }
    } ,    clearErrorMessages : function(component, event) {
         if(component.get("v.isPTP")==true){
            
         var filedAuraId = event.getSource().getLocalId(),
        fieldId = component.find(filedAuraId);
        fieldId.set("v.errors", null);
        $A.util.removeClass(fieldId, 'capture_error');
         }
       
    },
})