({
    setOption1 : function(component, event, helper) {
        var isBlankRT = component.get("v.isBlankRT");
        var options1=[];
        if(isBlankRT) {
            for(var i=1; i<=20; i++) {
                options1.push({"label": 'Article and Media Section ' + i, value: i });
            }
        } else {
            for(var i=1; i<=10; i++) {
                options1.push({ "label": 'Article and Media Section ' + i, value: i });
            }
        }
        component.set("v.options1", options1);
        this.toggleSpinner(component, event);
    }, 
    
    setOption2 : function(component, event, helper, value1) {
        var options2=[];
        if(value1 < 4) {
            for(var i=1; i<=3; i++) {
                options2.push({ "label": 'Article and Media Section ' + i, value: i });
            } 
        } else {
            var isBlankRT = component.get("v.isBlankRT");
            if(isBlankRT) {
                for(var i=4; i<=20; i++) {
                    options2.push({ "label": 'Article and Media Section ' + i, value: i });
                }
            } else {
                for(var i=4; i<=10; i++) {
                    options2.push({ "label": 'Article and Media Section ' + i, value: i });
                }
            }
        }
        component.set("v.options2", options2);
    },
    
    handleEnableExecute : function(component, event, helper) {
        var value1 = parseInt(component.get("v.value1"));
        var value2 = parseInt(component.get("v.value2"));
        if(value2 != -1 && value1 != -1 && value2 != value1){
            component.set("v.enableExecute", true);
        }else{
            component.set("v.enableExecute", false);
        }
    },
    
    executeSwap : function(component, event, helper) {
        this.toggleSpinner(component, event);
        component.set("v.isLoading", true);
        var lessValue = 0;
        var higherValue = 0;
        var startPoint = parseInt(component.get("v.value1"));
        var endPoint = parseInt(component.get("v.value2"));
        if(startPoint > endPoint) {
            lessValue = endPoint;
            higherValue = startPoint;
        } else {
            lessValue = startPoint;
            higherValue = endPoint;
        }
        var recordId = component.get("v.recordId");
        
        var action = component.get("c.swapSection");
        action.setParams({
            "startPoint": lessValue,
            "endPoint": higherValue,
            "recordId": recordId,
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                component.set("v.isError", false);
                component.set("v.isSuccess", true);
                this.toggleSpinner(component, event);
            } else {
                component.set("v.isSuccess", false);
                component.set("v.isError", true);
                this.toggleSpinner(component, event);
                console.log('>>> ' + state);
                console.log(response.getError());
            }
        }); 
        $A.enqueueAction(action);
    },
    
    getValidCheck : function(component, event, helper) {
        var action = component.get('c.GetValidCheck'); 
        action.setParams({
            "recordId" : component.get('v.recordId') 
        });
        action.setCallback(this, function(a){
            var state = a.getState();
            if(state == 'SUCCESS') {
                var isValid = a.getReturnValue();
                component.set('v.isValid', isValid);
                if(isValid) {
                    this.getRecordTypeName(component, event);
                } else {
                    this.toggleSpinner(component, event);
                }
            } else {
                console.log(state);
                this.toggleSpinner(component, event);
            }
        });
        $A.enqueueAction(action);
    },
    
    getRecordTypeName : function(component, event, helper) {
        var action = component.get('c.GetRecordTypeName'); 
        action.setParams({
            "recordId" : component.get('v.recordId') 
        });
        action.setCallback(this, function(a){
            var state = a.getState();
            if(state == 'SUCCESS') {
                var storeResponse = a.getReturnValue();
                if(storeResponse == null) {
                    component.set("v.isBlankRT" , true);
                } else {
                    component.set("v.isBlankRT" , false);
                }
                this.setOption1(component, event);
            } else {
                console.log(state);
                this.toggleSpinner(component, event);
            }
        });
        $A.enqueueAction(action);
    },
    
    toggleSpinner: function (component, event) {
        var spinner = component.find("spinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    
    showToast : function(component, event, variantType, titleText, messageText) {
        component.find('notifyId').showToast({
            "variant": variantType,
            "title": titleText,
            "message": messageText
        });
	},
})