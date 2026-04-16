({
	onSaveAction : function(component, event, helper) {
        component.set("v.isSaveclickedonce", true); // US 2374803 PIL : Health Index - Prevention of New Account duplication
        console.log('start on save');
        //US 2317506:start: To show a mandatory error message 
        var HomeCountry = component.find("HomeCountryId").get("v.value");
         var lastName = component.find("lastNameId").get("v.value");
         console.log('Outside if '+HomeCountry);
        if(lastName == null || lastName == undefined || lastName == '' || HomeCountry == null || HomeCountry == undefined || HomeCountry == '' ){
            if(lastName == null || lastName == undefined || lastName == '') {
                console.log('inside if '+lastName);
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title : 'Error',
                    message: 'Please enter Last Name.',
                    type: 'error',
                    mode: 'pester'
                });
                toastEvent.fire();
            }
            
            if(HomeCountry == null || HomeCountry == undefined || HomeCountry == '') {
                console.log('inside if '+HomeCountry);
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title : 'Error',
                    message: 'Please enter Home Country Code.',
                    type: 'error',
                    mode: 'pester'
                });
                toastEvent.fire();
            }
            
     	 component.set("v.isSaveclickedonce", false);// US 2374803 PIL : Health Index - Prevention of New Account duplication
        }
       
           //US 2317506:END: To show a mandatory error message 
        else{
		component.find("accountDetails").submit();
        $A.util.removeClass(component.find("spinner"), "slds-hide");
        console.log('onsaveaction');
            }
	},
    
    handleSuccess : function(component, event, helper) {
         component.set("v.isSaveclickedonce", false); // US 2374803 PIL : Health Index - Prevention of New Account duplication
        helper.attachAccountToCase(component, event, helper);
 		$A.util.removeClass(component.find("spinner"), "slds-hide");
    },
    
    handleCancel : function(component, event, helper) {
        helper.handleCancelHelper(component, event, helper);
    },
    
    handleError : function(component, event, helper) {
         $A.util.addClass(component.find("spinner"), "slds-hide"); // US 2374803 PIL : Health Index - Prevention of New Account duplication
        component.set("v.isSaveclickedonce", false); // US 2374803 PIL : Health Index - Prevention of New Account duplication
        console.log('error block');
    },
    
    handleLoad : function(component, event, helper) {
        $A.util.addClass(component.find("spinner"), "slds-hide");
    },
    
    doInit : function(component, event, helper) {
        var action = component.get("c.retrieveAccountFields");
        action.setCallback(this, function( response ) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var fieldsList = response.getReturnValue();
                console.log('fieldsList--->'+fieldsList);
                component.set("v.accountFieldSet",fieldsList);
            }
            else {
                console.log(response.getError());
            }
        });
        $A.enqueueAction(action);
    }
})