({
    doInit : function(component, event, helper) {        
        helper.getPicklistValues(component, event, helper);
    },
    onPicklistValueChange : function(component, event, helper) { 
        helper.clearErrorMessages(component, event, helper, eventName);
        var isEventRequired = component.get("v.isEventRequired");
        if(isEventRequired == true){
            var eventName = component.get("v.eventName");
            helper.onChangePickVal(component, event, helper, eventName);
        }
    },
    updateError: function(component, event, helper) {        
        var params = event.getParam('arguments');
        if (params) {
            var param= params.addOrRemove;
            component.set("v.isPTP",params.ptpCheck);
            if(param==true)
            {

                    $A.util.addClass(component.find("picklist"), 'capture_error');
                    component.find("picklist").set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_EnlistValidationCountry") }]);   
                    console.log("picklist2020");
                
            }
            
            
            
        }
        
    },
    
})