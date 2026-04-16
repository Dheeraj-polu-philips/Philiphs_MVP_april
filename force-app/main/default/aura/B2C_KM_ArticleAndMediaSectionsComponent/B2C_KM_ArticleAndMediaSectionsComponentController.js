({
    doInit : function(component, event, helper) {
        helper.getArticleDetails(component, event);
    },
    
	sectionSelected : function(component, event, helper) {
        var sectionValue = event.getSource().get("v.value");
        component.set("v.sectionValue", sectionValue);
        component.set("v.sectionId", parseInt(component.get("v.sectionValue")));
	},
    
    setAssetsURL : function(component, event, helper) {
        helper.toggleSpinner(component, event, helper);
        component.set("v.mediaURL", "");
        component.set("v.showMediaUpload", true);
        helper.setAssetsURL(component, event);
    },
    
    setImagesURL : function(component, event, helper) {
        helper.toggleSpinner(component, event, helper);
        component.set("v.mediaURL", "");
        var selectedImgValue = event.getSource().get("v.value");
        component.set("v.selectedImgValue", selectedImgValue);
        component.set("v.showMediaUpload", true);
        helper.setImagesURL(component, event);
    },
            
    goBack : function(component, event, helper) {
        let isConfirm = confirm("Do you want to go back to select uploading assets in other sections too? Note that any non generated assets will be lost.");
        if(isConfirm) {
        	component.set("v.mediaURL", "");
       	 	component.set("v.showMediaUpload", false);
        }
    }
})