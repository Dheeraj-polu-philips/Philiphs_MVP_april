({
	getAllCountries : function (component, event, helper) {
        var action = component.get("c.getCountries");
        var options = [];     
        action.setCallback(this, function(response) {
            var state = response.getState();  
            if(component.isValid() && state === "SUCCESS" && response.getReturnValue() != null) {
                console.log("getAllCountries - response: "+response.getReturnValue());
                var arr = response.getReturnValue() ;
                arr.forEach(function(element) {
                    options.push({ value: element, label: element });
                });
                component.set("v.countryList", options);
               // helper.showDataHelper(component, event, helper);
            } else {
                console.log("Failed with state: " + state);
                alert("getAllCountries - We are currently not providing support for this Country or Country Code is not Valid.");
            }
        });
        $A.enqueueAction(action);
    },
     
    getDashboardDataHelper : function(component, event, helper, queueName){
        if(component.find("comboCountry1") != undefined){
        window.setInterval(
            $A.getCallback(function() { 
                if(component.find("comboCountry1") != undefined){
                var comboCountryCode = component.find("comboCountry1").get("v.value");
                var action_CountUnansweredMsgs = component.get('c.UnansweredMessages');
                 action_CountUnansweredMsgs.setParams({ 
                    countryCode : comboCountryCode,
                     queueCode: queueName
                });
                  action_CountUnansweredMsgs.setCallback(this, function(response) {
                      if(queueName == 'OS'){
                          component.set("v.NumberOfUnansweredMsgsOS", response.getReturnValue());
                      }
                      if(queueName == 'Care'){
                          component.set("v.NumberOfUnansweredMsgsCare", response.getReturnValue());
                      }
                    
                });
                $A.enqueueAction(action_CountUnansweredMsgs);
                
                var action_CountMsgs = component.get('c.CountActiveMsgs');
                action_CountMsgs.setParams({ 
                    countryCode : comboCountryCode,
                     queueCode: queueName
                });
                action_CountMsgs.setCallback(this, function(response) {
                    if(queueName == 'OS'){
                        component.set("v.NumberOfActiveMsgsOS", response.getReturnValue());
                    }if(queueName == 'Care'){
                        component.set("v.NumberOfActiveMsgsCare", response.getReturnValue());
                    }
                    
                });
                $A.enqueueAction(action_CountMsgs);
                var action_AverageResponseTime = component.get('c.AverageResponseTime');
                action_AverageResponseTime.setParams({ 
                    countryCode : comboCountryCode,
                     queueCode: queueName
                });
                action_AverageResponseTime.setCallback(this, function(response) {
                    if(queueName == 'OS'){
                        component.set("v.AverageResponseTimeOS", response.getReturnValue());
                    }
                    if(queueName == 'Care'){
                      console.log('Avg Response Time- '+response.getReturnValue());
                        if(response.getReturnValue() != null){
                            component.set("v.AverageResponseTimeCare", response.getReturnValue()); 
                        }
                    }
                });
				$A.enqueueAction(action_AverageResponseTime);
                
                var action_ServiceLevel = component.get('c.ServiceLevel');
                action_ServiceLevel.setParams({ 
                    countryCode : comboCountryCode,
                     queueCode: queueName
                });
                action_ServiceLevel.setCallback(this, function(response) {
                    if(queueName == 'OS'){
                        component.set("v.ServiceLevelOS", response.getReturnValue());
                    }
                    if(queueName == 'Care'){
                         console.log('service-- '+response.getReturnValue());
                        if(response.getReturnValue() != null){
                             component.set("v.ServiceLevelCare", response.getReturnValue());
                        }
                    }
                    
                });
                $A.enqueueAction(action_ServiceLevel);
                
                var action_LongestUnansweredMessage = component.get('c.LongestUnansweredMessage');
                action_LongestUnansweredMessage.setParams({ 
                    countryCode : comboCountryCode,
                     queueCode: queueName
                }); 
                action_LongestUnansweredMessage.setCallback(this, function(response) {
                    if(queueName == 'Care'){
                        component.set("v.LongestUnansweredMessageCare", response.getReturnValue());
                    }
                    if(queueName == 'OS'){
                        component.set("v.LongestUnansweredMessageOS", response.getReturnValue());
                    }
                    
                });
                $A.enqueueAction(action_LongestUnansweredMessage);
                
                
                var action_GetActiveTime = component.get('c.GetActiveTimeOfLatestMsg');
                 action_GetActiveTime.setCallback(this, function(response) {
                     if(queueName == 'Care'){
                          component.set("v.ActiveTimeCare", response.getReturnValue());
                     }
                     if(queueName == 'OS'){
                          component.set("v.ActiveTimeOS", response.getReturnValue());
                     }
                   
                });
                $A.enqueueAction(action_GetActiveTime);
                
                var action_GetActiveAgentCount = component.get('c.CountActiveAgents');
                action_GetActiveAgentCount.setParams({ 
                    countryCode : comboCountryCode,
                     queueName: queueName
                });
                action_GetActiveAgentCount.setCallback(this, function(response) {
                    if(queueName == 'Care'){
                        component.set("v.AgentCntrCare", response.getReturnValue());
                    }
                    if(queueName == 'OS'){
                        component.set("v.AgentCntrOS", response.getReturnValue());
                    }
                    
                }); 
                $A.enqueueAction(action_GetActiveAgentCount);
                if(component.get("v.AgentCntr")>0){ 
                var longavail = component.get("v.ActiveTime");
                if(longavail != null){
                var hrs = longavail.substring(0,2);
                var min = longavail.substring(3,5);
                var sec = longavail.substring(6,8);
                sec = parseInt(sec) + 1;
                    if(sec < 10){
                        sec = "0"+sec;
                    }    
                if(sec > 59){
                    min = parseInt(min) + 1;
                    sec = "00";
                    if(min < 10){
                        min = "0"+min;
                    }
                }  
                if(min >59){
                    hrs = parseInt(hrs) + 1;
                    min = "00";
                    if(hrs < 10){
                        hrs = "0"+hrs; 
                    }
                }
                longavail = hrs+":"+min+":"+sec;
                component.set("{!v.ActiveTime}",longavail);
                }
                }
                }
              
            }), $A.get("{!$Label.c.Refresh_Interval}")
        )
        }
    }
    
})