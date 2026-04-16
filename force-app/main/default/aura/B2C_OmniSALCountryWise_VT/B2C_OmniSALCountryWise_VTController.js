({
   doInit : function(component, event, helper) {
   			   
		 //helper.convertInObjForm(component, event, helper);
       	 //helper.getDashboardData(component, event, helper);
		helper.pollServer(component, event, helper);
        helper.pollApex(component, event, helper);
		 
	},
    convertInObjForm_Subscribed : function(component, event, helper) {
        console.log("B2C_OmniSALCountryWise_VT.convertInObjForm_Subscribed VT START");
        var action = component.get("c.getinWrapperForm");
        action.setParams({ 
            wrapperList : JSON.stringify(component.get("v.wrapperList")),
            
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log("B2C_OmniSALCountryWise_VT.convertInObjForm_Subscribed "+response.getReturnValue());

            if(component.isValid() && state === "SUCCESS") {
 
                console.log("B2C_OmniSALCountryWise_VT.convertInObjForm_Subscribed SUCCESS response: " + response.getReturnValue());
                component.set("{!v.wrapperList}",response.getReturnValue());
                console.log("B2C_OmniSALCountryWise_VT.convertInObjForm_Subscribed !v.wrapperList.CountOfReceivedChats: " + component.get("v.wrapperList.CountOfReceivedChats"));
                console.log("Sujit Poll Check");
                var undefinedCheck = false;
                //alert('component.get("v.buttonName")'+component.get("v.buttonName"));
                if(typeof component.get("v.buttonName")==="undefined"){
                    undefinedCheck = true;
                }
                 console.log("Sujit Poll undefinedCheck "+undefinedCheck); 
                if(undefinedCheck == false){
                	helper.getDashboardData(component,event,helper);
                }
                //helper.getDashboardData(component, event, helper);
            } else {
                console.log("B2C_OmniSALCountryWise_VT.convertInObjForm VT Failed with state: " + state);
            }
        });
        $A.enqueueAction(action);
        
    }
    


   
})