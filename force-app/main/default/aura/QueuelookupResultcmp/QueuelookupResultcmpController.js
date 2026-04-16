/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   09-Jul-2018
* Description   :  client class for firing event when an queue is selected.
* Modification Log:
*    
*   Developer           Date          Description
*    
*    Vishal Kumar         19-Jul-2018       Created  
*****************************************************************************************/

({
	 selectAccount : function(component, event, helper){      
    // get the selected Account from list  
      var getSelectAccount = component.get("v.oAccount");
         console.log('*****'+getSelectAccount);
    // call the event   
      var compEvent = component.getEvent("oSelectedAccountEvent");
    // set the Selected Account to the event attribute.  
         compEvent.setParams({"queueByEvent" : getSelectAccount });  
    // fire the event  
         compEvent.fire();
    },
})