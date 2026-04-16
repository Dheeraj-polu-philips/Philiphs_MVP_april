({
	fetchcase : function(component, event, helper) {
        
         var recordId = component.get("v.recordId");
         console.log("v.recordId  ",  recordId);
         var action = component.get("c.getRecord");
         action.setParams({
            "recordId": recordId
        });
         action.setCallback(this, function(response){
             component.set("v.caseList", response.getReturnValue());
             console.log("v.caseList  ", response.getReturnValue());
         });
         $A.enqueueAction(action);
         
        
     },
    
    handleClick : function(component, event, helper) {
    var recordId = event.target.dataset.caseid;
    var event = $A.get( 'e.force:navigateToSObject' );
    if ( event ) {
        event.setParams({
            'recordId' : recordId
        }).fire();
    }
}

})