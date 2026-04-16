({
	helperMethod : function() {
		
	},
     onSectionClick : function(component, event,helper,sectionId,sectionBtnId) {
        var sectionComp = component.find(sectionId);
        var sectionBtnIdVal = component.find(sectionBtnId);
        $A.util.toggleClass(sectionComp, "slds-is-open");
        $A.util.toggleClass(sectionBtnIdVal, "accHdnOpenCls");
    }
})