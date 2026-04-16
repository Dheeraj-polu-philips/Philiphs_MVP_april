({        
    onClickAccept : function(component, event, helper) {
        helper.openAcceptFlowSubtab(component, event, helper);
    },
      

    
        onTabClosed : function(component, event, helper) {   
            var subtabId = component.get("v.subtabId");           
        	const messageChannel = component.find("messageChannel");                        
            
            let msg = component.get("v.subtabId");
            let message={
                lmsData:{
                    value:msg
                }
            }
 
            if(subtabId){
            	component.find("messageChannel").publish(message); 
            }        
        },        
})