({
	loadOptions:function(component, event, helper) {
		helper.fetchOptionsHelper(component,event,helper);
       
	},
    changeCountryCode:function(component,event,helper)
    {
        helper.handleCountryCodeChangeHelper(component,event,helper);
               
    },
    changeProductCategory:function(component,event,helper)
    {
        helper.handleProductCategoryChangeHelper(component,event,helper);
               
    },
    changeComplaint:function(component,event,helper)
    {
        helper.handleComplaintChangeHelper(component,event,helper);
               
    }
    
})