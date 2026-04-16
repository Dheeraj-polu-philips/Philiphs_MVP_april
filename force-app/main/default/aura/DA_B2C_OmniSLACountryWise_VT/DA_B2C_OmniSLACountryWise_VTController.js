/*--===================================================================================
* Component :       DA_B2C_OmniSLACountryWise_VT 
* Author :          Anustup Biswal 
* Version :         1.0
* Description :     Controller for DA_B2C_OmniSLACountryWise_VT 
* Created Date :    30-September-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update
*/

({
   doInit : function(component, event, helper) {
   			   
		 //helper.convertInObjForm(component, event, helper);
       	 //helper.getDashboardData(component, event, helper);
		helper.pollServer(component, event, helper);
        helper.pollApex(component, event, helper);
		 
	},
    convertInObjForm_Subscribed : function(component, event, helper) {
        console.log("DA_B2C_OmniSLACountryWise_VT.convertInObjForm_Subscribed VT START");
        var action = component.get("c.getinWrapperForm");
        action.setParams({ 
            wrapperList : JSON.stringify(component.get("v.wrapperList")),
            
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log("DA_B2C_OmniSLACountryWise_VT.convertInObjForm_Subscribed "+response.getReturnValue());

            if(component.isValid() && state === "SUCCESS") {
 
                console.log("DA_B2C_OmniSLACountryWise_VT.convertInObjForm_Subscribed SUCCESS response: " + response.getReturnValue());
                component.set("{!v.wrapperList}",response.getReturnValue());
                console.log("DA_B2C_OmniSLACountryWise_VT.convertInObjForm_Subscribed !v.wrapperList.CountOfReceivedChats: " + component.get("v.wrapperList.CountOfReceivedChats"));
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
                console.log("DA_B2C_OmniSLACountryWise_VT.convertInObjForm VT Failed with state: " + state);
            }
        });
        $A.enqueueAction(action);
        
    }
    


   
})