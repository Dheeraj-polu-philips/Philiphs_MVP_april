({
	rename: function(respVal) {
        let sfList = respVal.sfList;
        sfList.forEach(obj => this.renameKey(obj, 'Name', 'FullName'));
        sfList.forEach(obj => this.renameKey(obj, 'PersonEmail', 'Email'));
        sfList.forEach(obj => this.renameKey(obj, 'PersonOtherCountry', 'Country'));
        sfList.forEach(obj => this.renameKey(obj, 'Primary_Phone__c', 'Phone'));
        sfList.forEach(function(record) {
            record.linkName = '/'+record.Id;
            record.source = 'Salesforce';
        });
        respVal.sfList = sfList;
        
        let janRainList = respVal.janRainList;
        janRainList.forEach(obj => this.renameKey(obj, 'FullName360', 'FullName'));
        janRainList.forEach(obj => this.renameKey(obj, 'email360', 'Email'));
        janRainList.forEach(obj => this.renameKey(obj, 'country360', 'Country'));
        janRainList.forEach(obj => this.renameKey(obj, 'mobile360', 'Phone'));
        janRainList.forEach(obj => this.renameKey(obj, 'uuid360', 'Id'));
        janRainList.forEach(function(record){
            record.linkName = 'https://www.atyourservice.philips.com/Pages/Home/';
            //record.linkName = '/'+record.Id;
            record.source = 'JanRain 360';
        });
        respVal.janRainList = janRainList;
        
        return respVal;
    },
    
    renameKey: function(obj, oldKey, newKey) {
        if (obj[oldKey]!=undefined && oldKey !== newKey) {
            Object.defineProperty(obj, newKey, Object.getOwnPropertyDescriptor(obj, oldKey));
            //delete obj[oldKey];
        }
    },
    
    associateSFAccountToCase: function(component, event, id) {
        var action = component.get("c.associateAccountToCase");
        action.setParams({
            'recordId': component.get("v.recordId"), 
            'objectName': component.get("v.sObjectName"),
            'accountId': id
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(state === "SUCCESS") {
                console.log('success Salesforce');
                $A.get('e.force:refreshView').fire();
                component.find('notifLib').showToast({
                    "variant": "success",
                    "title": "Account Attached"
                });
                component.set("v.currentRow", {});
            }
            else {
                console.log('error block');
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        // log the error passed in to AuraHandledException
                        console.log("Error message: " + errors[0].message);
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            title : 'Error',
                            message: errors[0].message,
                            type: 'error',
                            mode: 'pester'
                        });
                        toastEvent.fire();
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action, false);
        $A.get('e.force:refreshView').fire();
    },
    
    associateJRAccountToCase: function(component, event, id) {
        var action = component.get("c.associateAccount360ToCase");
        action.setParams({
            'recordId': component.get("v.recordId"), 
            'objectName': component.get("v.sObjectName"),
            'uuid': id,
            'janRainList': JSON.stringify(component.get("v.janRainList"))
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            
            if(state === "SUCCESS") {
                console.log('success Janrain');
                /*/ US 2317506:start: To show an error message 
                var acc = response.getReturnValue();
                console.log('acc--->'+acc); 
                if(acc == 'AccNotPresent'){
                     var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            title : 'Error',
                            message: 'Please create the account in Salesforce first & then associate with case.',
                            type: 'error',
                            mode: 'pester'
                        });
                        toastEvent.fire();
                } //US 2317506:END
                else{ */
                    $A.get('e.force:refreshView').fire();
                    component.find('notifLib').showToast({
                        "variant": "success",
                        "title": "Account Attached"
                    });
                    component.set("v.currentRow", {});
               // }
            }
            else {
                console.log('error block');
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            title : 'Error',
                            message: errors[0].message,
                            type: 'error',
                            mode: 'pester'
                        });
                        toastEvent.fire();
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action, false);
        $A.get('e.force:refreshView').fire();
    }
})