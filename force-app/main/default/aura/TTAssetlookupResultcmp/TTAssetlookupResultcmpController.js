({
	 selectAccount : function(component, event, helper){      
    // get the selected Account from list  
      var getSelectAccount = component.get("v.oAccount");
    // call the event   
      var compEvent = component.getEvent("oSelectedAccountEvent");
    // set the Selected Account to the event attribute.  
         compEvent.setParams({"assetByEvent" : getSelectAccount });  
    // fire the event  
         compEvent.fire();
    },
    createNewAsset : function(component, event, helper){
       var createRecordEvent = $A.get("e.force:createRecord");
        createRecordEvent.setParams({ 
            "entityApiName": "Asset"
        });
        createRecordEvent.fire();
    }
})