({
	getRecDetails : function(component,event, helper) {
        var action = component.get("c.getRecDetails");
        //alert('Hello');
        action.setParams({
            recId : component.get("v.recordId")
        });
        action.setCallback(this,function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var resultData = response.getReturnValue();
                if(resultData==true)
                {
                   
                    var toastEvent = $A.get("e.force:showToast");
               		toastEvent.setParams({
                     "mode": "dismissible",
                     "duration":'10000',
                    "title": "Warning!",
                     "type" : "Warning",
                    "message": "This record is not Editable!!"
                });
                toastEvent.fire();
                }
            }
        });
        $A.enqueueAction(action);
    }
})