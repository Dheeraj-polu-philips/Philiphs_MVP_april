({
	doInit : function(component,event,helper) {
    // Retrieve contacts during component initialization
    helper.getProductTests(component);
    },
    onHomeClick : function(component, event, helper) {
        $A.createComponent(
            "c.B2C_PTP_HomePageComponent",
            {
                
            },
            function(newCmp){
                //Add the new button to the body array
               
                if (component.isValid()) {
                    var myPage = component.find("test2");
                    myPage.set("v.body",newCmp);
                }
            }
        );
	},

})