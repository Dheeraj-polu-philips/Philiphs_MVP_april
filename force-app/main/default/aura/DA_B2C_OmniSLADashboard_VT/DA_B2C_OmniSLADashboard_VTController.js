/*--===================================================================================
* Component :       DA_B2C_OmniSLADashboard_VT 
* Author :          Anustup Biswal 
* Version :         1.0
* Description :     Controller for DA_B2C_OmniSLADashboard_VT component .
* Created Date :    30-September-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update
*/

({
    doInit : function(component, event, helper) {  
        helper.getAllCountries(component, event, helper);
        helper.getWrapAllCareOnlineProactive(component, event, helper); 
        // Get the empApi component
        const empApi = component.find('empApi');
        // Uncomment below line to enable debug logging (optional)
        empApi.setDebugFlag(true);
        // Register error listener and pass in the error handler function
        empApi.onError($A.getCallback(error => {
            // Error can be any type of error (subscribe, unsubscribe...)
            console.error('EMP API error: ', error);
        }));          
    },
    
    handleCountryChange : function(component, event, helper) {  
        console.log('Country Changed to: '+component.find("comboCountry").get("v.value")); 
        helper.getWrapAllCareOnlineProactive_Subscribed(component, event, helper);
        console.log("*** After Country Changed *** v.CountryButtonValues.DA_Care_Button__c : "+component.get("v.CountryButtonValues.DA_Care_Button__c"));
        console.log("*** After Country Changed *** v.wrapCare : "+component.get("v.wrapCare"));
        console.log("*** After Country Changed *** v.wrapCare.CountOfReceivedChats : "+component.get("v.wrapCare.CountOfReceivedChats"));

    },
     
    // Invokes the subscribe method on the empApi component
    subscribe : function(component, event, helper) {
        // Get the empApi component
        const empApi = component.find('empApi');
        // Get the channel from the input box
        //const channel = component.find('channel').get('v.value');
        const channel = component.get("v.channel");
        // Replay option to get new events
        const replayId = -1;

        // Subscribe to an event
        empApi.subscribe(channel, replayId, $A.getCallback(eventReceived => {
            // Process event (this is called each time we receive an event)
            console.log('Received event ', JSON.stringify(eventReceived));
            var countryCode = eventReceived.data.payload.CountyCode__c;
            var comboCountryCode = component.find("comboCountry").get("v.value");
            console.log('CountryCode is '+ countryCode+", comboCountryCode is "+comboCountryCode);
            if(countryCode === comboCountryCode){
            	helper.getWrapAllCareOnlineProactive_Subscribed(component, event, helper);
            	console.log("*** After Subscription *** v.CountryButtonValues.DA_Care_Button__c : "+component.get("v.CountryButtonValues.DA_Care_Button__c"));
            	console.log("*** After Subscription *** v.wrapCare : "+component.get("v.wrapCare"));
            	console.log("*** After Subscription *** v.wrapCare.CountOfReceivedChats : "+component.get("v.wrapCare.CountOfReceivedChats"));
        	}
            
        }))
        .then(subscription => {
            // Confirm that we have subscribed to the event channel.
            // We haven't received an event yet.
            console.log('Subscribed to channel ', subscription.channel);
            // Save subscription to unsubscribe later
            component.set('v.subscription', subscription);
            // refresh the lightning components
            helper.getWrapAllCareOnlineProactive_Subscribed(component, event, helper);
        });
    },
    
    // Invokes the unsubscribe method on the empApi component
    unsubscribe : function(component, event, helper) {
        // Get the empApi component
        const empApi = component.find('empApi');
        // Get the subscription that we saved when subscribing
        const subscription = component.get('v.subscription');

        // Unsubscribe from event
        empApi.unsubscribe(subscription, $A.getCallback(unsubscribed => {
          // Confirm that we have unsubscribed from the event channel
          console.log('Unsubscribed from channel '+ unsubscribed.subscription);
          component.set('v.subscription', null);
        }));
    }
   
})