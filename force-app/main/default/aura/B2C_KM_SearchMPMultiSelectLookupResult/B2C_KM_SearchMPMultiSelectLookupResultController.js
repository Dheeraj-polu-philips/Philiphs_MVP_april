({
    selectRecord : function(component, event, helper){      
        // get the selected record from list  
        var getSelectRecord = component.get("v.oRecord");
        // call the event   
        var compEvent = component.getEvent("oSelectedRecordEventMP");
        // set the Selected sObject Record to the event attribute.  
        compEvent.setParams({"recordByEventMP" : getSelectRecord });  
        // fire the event  
        compEvent.fire();
    },
})