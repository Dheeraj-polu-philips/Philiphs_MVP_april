({
    pageload : function(component, event, helper)
    {
        var isedit = component.get("v.isEditProcess");  
        console.log('Isedit -->'+isedit);
        if(isedit == false)
        {
            helper.casehistorycom(component, event, helper); 
        	helper.modalOpen(component, event, helper);
        }
    },
    onclickCasehis : function(component, event, helper) 
    {
        helper.casehistorycom(component, event, helper); 
        helper.modalOpen(component, event, helper);
    },
    modalClose : function(component, event, helper) {
        var modalContent = component.find("modalContent"),
            modalBg = component.find("modalBg");
        $A.util.removeClass(modalContent, "slds-fade-in-open");
        $A.util.addClass(modalContent, "slds-fade-in-close");
        $A.util.removeClass(modalBg, "slds-backdrop--open");
        $A.util.addClass(modalBg, "slds-backdrop--close");
    },
})