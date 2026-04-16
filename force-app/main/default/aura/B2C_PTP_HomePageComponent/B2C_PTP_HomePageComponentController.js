({
    onTabClick : function(component, event, helper) {
        $A.createComponent(
            "c.B2C_PTP_Test_Overview",
            {
                
            },
            function(newCmp){
                //Add the new button to the body array
               
                if (component.isValid()) {
                    var myPage = component.find("test1");
                    myPage.set("v.body",newCmp);
                }
            }
        );
	},
    toggleMenu : function(component, event) {
        console.log('no');
        var toggleMenu = component.find("mainMenu");
        $A.util.toggleClass(toggleMenu, "menu-open");
    },
    openSubMenu : function(component, event) {
        var togglesubMenu = component.find("subMenu");
        $A.util.addClass(togglesubMenu, "sub-menu__open");
    },
    closeSubMenu : function(component, event) {
        var togglesubMenu = component.find("subMenu");
        $A.util.removeClass(togglesubMenu, "sub-menu__open");
    },
    toggleSubMenu : function(component, event) {
        var togglesubMenu = component.find("subMenu");
        $A.util.toggleClass(togglesubMenu, "sub-menu__open");
    }
})