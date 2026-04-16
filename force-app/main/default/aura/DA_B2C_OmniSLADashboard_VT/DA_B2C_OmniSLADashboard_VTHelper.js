/*--===================================================================================
* Component :       DA_B2C_OmniSLADashboard_VT 
* Author :          Anustup Biswal 
* Version :         1.0
* Description :     Helper for DA_B2C_OmniSLADashboard_VT component .
* Created Date :    30-September-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update
*/

({
	getWrapAllCareOnlineProactive : function(component, event, helper) {
        var action = component.get("c.getWrapCareOnlineProactive");
        var comboCountryCode = component.find("comboCountry").get("v.value");
        action.setParams({ 
            countryCode : comboCountryCode
        });
        action.setCallback(this,function(response){           
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS" && response.getReturnValue() != null){
                var records = response.getReturnValue();
                console.log('records-> ' + JSON.stringify(records));           
                for (var i=0; i< records.length; i++)
                {
                    var record = records[i];
                    console.log('record-> ' + JSON.stringify(record));
                    if(i === 0){
                        component.set("{!v.wrapCare}",record);
                        console.log('v.wrapCare-> ' + record); 
                    }else if(i === 1){
                        component.set("{!v.wrapOnline}",record);
                        console.log('v.wrapOnline-> ' + record);
                    }else if(i === 2){
                        component.set("{!v.wrapProactive}",record);
                        console.log('v.wrapProactive-> ' + record);
                    }else{
                        console.log("Too many list items returned from c.getWrapCareOnlineProactive !!!!");
                    }
                        
                }
                helper.getCountryWiseDashboardSettings(component, event, helper);
            }
        });
        $A.enqueueAction(action);
 },
    
    
    
    getCountryWiseDashboardSettings : function (component, event, handler) {
        var action = component.get("c.getCountryWiseDashboardSettings");
		var comboCountryCode = component.find("comboCountry").get("v.value");
        action.setParams({ 
            countryCode : comboCountryCode
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS" && response.getReturnValue() != null) {
                console.log("getCountryWiseDashboardSettings {!v.CountryButtonValues}: "+response.getReturnValue());
                
                component.set("{!v.CountryButtonValues}",response.getReturnValue());

            } else {
                console.log("Failed with state: " + state);
                alert("We are currently not providing support for this Country or Country Code is not Valid.");
            }
        });
        $A.enqueueAction(action);
    },
    
    getWrapAllCareOnlineProactive_Subscribed : function(component, event, helper) {
        var action = component.get("c.getWrapCareOnlineProactive");
        var comboCountryCode = component.find("comboCountry").get("v.value");
        action.setParams({ 
            countryCode : comboCountryCode
        });
        action.setCallback(this,function(response){           
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS" && response.getReturnValue() != null){
                var records = response.getReturnValue();
                console.log('records-> ' + JSON.stringify(records));           
                for (var i=0; i< records.length; i++)
                {
                    var record = records[i];
                    console.log('record-> ' + JSON.stringify(record));
                    if(i === 0){
                        component.set("{!v.wrapCare}",record);
                        console.log('v.wrapCare-> ' + record); 
                    }else if(i === 1){
                        component.set("{!v.wrapOnline}",record);
                        console.log('v.wrapOnline-> ' + record);
                    }else if(i === 2){
                        component.set("{!v.wrapProactive}",record);
                        console.log('v.wrapProactive-> ' + record);
                    }else{
                        console.log("Too many list items returned from c.getWrapCareOnlineProactive !!!!");
                    }
                        
                }
                helper.getCountryWiseDashboardSettings(component, event, helper);
                helper.callConvertInObjForm_Subscribed(component, event, helper);
            }
        });
        $A.enqueueAction(action);
 },
    
        getAllCountries : function (component, event, helper) {
        var action = component.get("c.getCountries");
        var options = [];  
        //options.push({ value: "None", label: "None" });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS" && response.getReturnValue() != null) {
                console.log("getAllCountries - response: "+response.getReturnValue());
                var arr = response.getReturnValue() ;
                arr.forEach(function(element) {
                    options.push({ value: element, label: element });
                });
                component.set("v.countryList", options);
                console.log("getAllCountries -v.countryList : "+component.get("v.countryList"));
            } else {
                console.log("Failed with state: " + state);
                alert("getAllCountries - We are currently not providing support for this Country or Country Code is not Valid.");
            }
        });
        $A.enqueueAction(action);
    },
    
    callConvertInObjForm_Subscribed : function(component, event, helper) {
        console.log("callConvertInObjForm_Subscribed START ");
        var childCareCmp = component.find("careComponent");
        console.log("callConvertInObjForm_Subscribed 1 childCareCmp ");
        console.log("callConvertInObjForm_Subscribed 2 childCareCmp: "+childCareCmp);
        // call the aura:method in the child component
        childCareCmp.convertInObjForm_Subscribed(function(result) {
            console.log("childCareCmp.callConvertInObjForm_Subscribed callback for aura:method was executed");
            console.log("childCareCmp.callConvertInObjForm_Subscribed result: " + result);
        });
        
        var childOnlineCmp = component.find("onlineComponent");
        console.log("callConvertInObjForm_Subscribed 1 childOnlineCmp ");
        console.log("callConvertInObjForm_Subscribed 2 childOnlineCmp: "+childOnlineCmp);
        // call the aura:method in the child component
        childOnlineCmp.convertInObjForm_Subscribed(function(result) {
            console.log("childOnlineCmp.callConvertInObjForm_Subscribed callback for aura:method was executed");
            console.log("childOnlineCmp.callConvertInObjForm_Subscribed result: " + result);
        });
        
        var proactiveButton = component.get("v.CountryButtonValues.DA_Proactive_button__c");
        console.log("proactiveButton: "+proactiveButton);
        if (proactiveButton != null){
        	var childProactiveCmp = component.find("proactiveComponent");
       		console.log("callConvertInObjForm_Subscribed 1 childProactiveCmp ");
        	console.log("callConvertInObjForm_Subscribed 2 childProactiveCmp: "+childProactiveCmp);
        	// call the aura:method in the child component
        	childProactiveCmp.convertInObjForm_Subscribed(function(result) {
            console.log("childProactiveCmp.callConvertInObjForm_Subscribed callback for aura:method was executed");
            console.log("childProactiveCmp.callConvertInObjForm_Subscribed result: " + result);
        	});    
        }
        
    }

   
})