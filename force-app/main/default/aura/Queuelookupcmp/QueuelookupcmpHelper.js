/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   09-Jul-2018
* Description   :  client class for searching queue from service side.
* Modification Log:
*    
*   Developer           Date          Description
*    
*    Vishal Kumar         19-Jul-2018       Created  
*****************************************************************************************/



({
	searchHelper : function(component,event,getInputkeyWord) {
	  // call the apex class method 
     var action = component.get("c.fetchqueue");
        debugger;
    
        action.setParams({
            'searchKeyWord': getInputkeyWord
          });
      
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                console.log('***Response***'+storeResponse)
              // if storeResponse size is equal 0 ,display No Result Found... message on screen.
                if (storeResponse.length == 0) {
                    component.set("v.Message", 'No Result Found...');
                } else {
                    component.set("v.Message", 'Search Result...');
                }
                
                // set searchResult list with return value from server.
                component.set("v.listOfSearchRecords", storeResponse);
               
            }
 
        });
      // enqueue the Action  
        $A.enqueueAction(action);
    
	},
})