/*--===================================================================================
* Component :       DA_B2C_OmniSLACountryWise_VT 
* Author :          Anustup Biswal 
* Version :         1.0
* Description :     Helper for DA_B2C_OmniSLACountryWise_VT 
* Created Date :    30-September-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update
*/

({
    pollServer : function(component, event, helper) { 
        console.log("DA_B2C_OmniSLACountryWise.pollApex START");
        //helper.getDashboardData(component,event,helper);
        
        //execute getDashboardData() again after 1 min each
        window.setInterval(
            $A.getCallback(function() { 
                console.log("Sujit-long Poll Check");
                var undefinedCheck = false;
                if(typeof component.get("v.buttonName")==="undefined"){
                    undefinedCheck = true;
                }
                 console.log("Sujit-long Poll undefinedCheck "+undefinedCheck); 
                if(undefinedCheck == false){
                	helper.getDashboardData(component,event,helper);
                }
            }), $A.get("{!$Label.c.Refresh_Interval_Server}")
        ); 
        console.log("DA_B2C_OmniSLACountryWise.pollApex END Refresh_Interval "+ "{!$Label.c.Refresh_Interval}");
        console.log("DA_B2C_OmniSLACountryWise.pollApex END ");
    },
    pollApex : function(component, event, helper) { 
        console.log("DA_B2C_OmniSLACountryWise.pollApex START");
        //helper.getDashboardData(component,event,helper);
        
        //execute getDashboardData() again after 1 sec each
        window.setInterval(
            $A.getCallback(function() { 
               // helper.getDashboardData(component,event,helper);
                //Start - Logic to increase waitning time
                if(component.get("v.wrapperList.WaitingCount")>0){ 
                	//console.log("Sujit here "+component.get("v.wrapperList2.LongestWaiting"));
                var longwait = component.get("v.wrapperList2.LongestWaiting");
                if(longwait != null){
                var hrs = longwait.substring(0,2);
					var min = longwait.substring(3,5);
					var sec = longwait.substring(6,8);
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
                
                longwait = hrs+":"+min+":"+sec;
                component.set("{!v.wrapperList2.LongestWaiting}",longwait);
                }
                }
                //End - Logic to increase waitnign time
                //Start - Logic to increase user time
                if(component.get("v.wrapperList2.AvailableUsersCount")>0){ 
                	//console.log("Sujit here "+component.get("v.wrapperList2.LongestWaiting"));
                var longavail = component.get("v.wrapperList2.LongestAvailable");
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
                component.set("{!v.wrapperList2.LongestAvailable}",longavail);
                }
                }
                //End - Logic to increase user time
            }), $A.get("{!$Label.c.Refresh_Interval}")
        );  
        console.log("DA_B2C_OmniSLACountryWise.pollApex END Refresh_Interval "+ "{!$Label.c.Refresh_Interval}");
        console.log("DA_B2C_OmniSLACountryWise.pollApex END ");
    },
    
    getDashboardData: function(component,event,helper) {
		console.log("DA_B2C_OmniSLACountryWise_VT.getDashboardData START");
        console.log("DA_B2C_OmniSLACountryWise_VT.getDashboardData v.buttonName: "+component.get("v.buttonName"));
        console.log("DA_B2C_OmniSLACountryWise_VT.getDashboardData v.slaThreshold: "+component.get("v.slaThreshold"));
        console.log("copy this : " +JSON.stringify(component.get("v.wrapperList")));
        var action = component.get("c.getCalculationsButton");
        action.setParams({ 
            ButtonName : component.get("v.buttonName"),
            SLAThreshold : component.get("v.slaThreshold"),
            wrapperList : JSON.stringify(component.get("v.wrapperList"))
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS") {
                
                console.log("DA_B2C_OmniSLACountryWise_VT.getDashboardData VT SUCCESS response "+ response.getReturnValue());
                component.set("{!v.wrapperList2}",response.getReturnValue());
                console.log("DA_B2C_OmniSLACountryWise_VT.getDashboardData VT SUCCESS response wrapperList"+ response.getReturnValue().wrapperList);
                component.set("{!v.wrapperList}",response.getReturnValue().wrapperList);
                console.log("v.wrapperList2.LongestWaitingDateTime from component " + component.get("v.wrapperList2.LongestWaitingDateTime"));
                
                //var countDownDate = new Date("Jan 5, 2021 15:37:25").getTime();
                var WaitingDate = component.get("v.wrapperList2.LongestWaitingDateTime");
                var WaitingDateTime = new Date(WaitingDate).getTime();
                var WaitingDateTime1 = new Date(WaitingDate);
           /*
        		var interval = window.setInterval(
            		$A.getCallback(function() {
                        var now = new Date();
                        var nowTime = new Date().getTime();
						var distance = nowTime - WaitingDateTime;
                		// code to execute periodically goes here
                		component.set("{!v.waitingTime}",distance);
                        console.log("WaitingDateTime " + WaitingDateTime);
                        console.log("distance " + distance);
                        console.log("now " + now);
                        console.log("WaitingDateTime1 " + WaitingDateTime1);
                        console.log("v.waitingTime " + component.get("v.waitingTime"));
            		}), 2000
        		);   
				*/

            } else {
                console.log("DA_B2C_OmniSLACountryWise_VT.getDashboardData VT Failed with state: " + state);
            }
        });
        
        
        $A.enqueueAction(action);
        
        
    }
})