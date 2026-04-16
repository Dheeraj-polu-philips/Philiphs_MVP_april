({
    createRec : function(component,event,helper) {
		var action = component.get("c.createACSrec");
        var rec = component.get("v.ASCrec");
        if(rec.Name!=='')//write logic for all mandatory fileds
        {
        
        action.setParams({'createSettingList':component.get("v.ASCrec")});
        
        action.setCallback(this,function(response){
            var state = response.getState();
            if(state==="SUCCESS")
            {
                if(response.getReturnValue() === true){
                    
                    $A.get('e.force:refreshView').fire();
                    var toastEvent = $A.get("e.force:showToast");
               		toastEvent.setParams({
                    "title": "Success!",
                     "type" : "success",
                    "message": "The record has been updated successfully."
                });
                toastEvent.fire();
                }
                else{ 
                    error('Record Update Failed!Enter all Required Fields!');
                }
            }
        });
    }
    else{
    alert("Fill all Required fields");
}
            $A.enqueueAction(action);
	}
})