({
	toggleSpinner: function (component, event) {
        var spinner = component.find("spinnerXML");
        $A.util.toggleClass(spinner, "slds-hide");
    }
})