({
	myAction : function(component, event, helper) {
		
	},
     onSectionClick : function(component, event,helper) {
        var sectionId = event.currentTarget.getAttribute('data-sectionId');
        var sectionBtnId = event.currentTarget.getAttribute('data-btnId');
        helper.onSectionClick(component, helper, event,sectionId,sectionBtnId);
    }
    
})