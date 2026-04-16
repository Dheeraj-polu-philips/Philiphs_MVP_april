({
    doInit : function(component, event, helper) {
        helper.getArticleDetails(component, event);
    },
    
    handleUploadImageFinished : function(component, event, helper) {
        console.log(event);
        var uploadedFiles = event.getParam("files");  
        var documentId = uploadedFiles[0].documentId;  
        var fileName = uploadedFiles[0].name;  
        console.log('In Image');
        console.log(uploadedFiles);
        console.log(documentId);
        console.log(fileName);
        helper.updateDocument(component, event, documentId, "MW_" + fileName, 'image');
    },
    
    handleUploadVideoFinished : function(component, event, helper) {
        var uploadedFiles = event.getParam("files");  
        var documentId = uploadedFiles[0].documentId;  
        var fileName = uploadedFiles[0].name;
        helper.updateDocument(component, event, documentId, "MW_" + fileName, 'video');
    },
    
    handleUploadPdfFinished : function(component, event, helper) {
        var uploadedFiles = event.getParam("files");  
        var documentId = uploadedFiles[0].documentId;  
        var fileName = uploadedFiles[0].name;
        helper.updateDocument(component, event, documentId, "MW_" + fileName, 'pdf');
    },
    
    selectSection : function(component, event, helper) {
        var sectionValue = event.getSource().get("v.value");
        component.set("v.sectionValue", parseInt(sectionValue));
        var intSectionValue = parseInt(component.get("v.sectionValue"));
        if(intSectionValue == -1) {
            helper.resetValues(component, event, allSectionValue);
            return;
        } 
        var sections = component.get("v.sections");
        var sectionLabel = sections[intSectionValue].label;
        component.set("v.sectionLabel", sectionLabel);
        if(intSectionValue < 4) {
            component.set("v.showSelectSections", true);
            component.set("v.isMainSection", false);
            component.set("v.isDisableImageOptions", false);
            helper.setImageSectionSelectList(component, event, intSectionValue);
        } else {
            component.set("v.showSelectSections", false);
            component.set("v.isMainSection", true);
            component.set("v.isDisableImageOptions", true);
            component.set("v.sectionImageValue", -1);
            helper.checkSectionFiles(component, event, component.get("v.sectionValue"), component.get("v.sectionImageValue"));
        }
	},
    
    selectImageSection : function(component, event, helper) {
        var imageSectionValue = event.getSource().get("v.value");
        component.set("v.sectionImageValue", imageSectionValue);
        if(imageSectionValue == 0) {
            component.set("v.isMainSection", true);
        } else {
            component.set("v.isMainSection", false);
        }
        if(imageSectionValue != -1) {
            helper.checkSectionFiles(component, event, component.get("v.sectionValue"), imageSectionValue);
            component.set("v.showSelectSections", false);
            return;
        }
        
	},
    
    goBack : function(component, event, helper) {
        helper.resetValues(component, event);
    },
    
    handleRemoveImage : function(component, event, helper) {
        console.log('In handleRemoveImage ');
        helper.toggleSpinner(component, event, helper);
        helper.removeImage(component, event);
    },
    
    handleRemoveVideo : function(component, event, helper) {
        console.log('In handleRemoveVideo ');
        helper.toggleSpinner(component, event, helper);
        helper.removeVideo(component, event);
    },
    
    handleRemoveAttachment : function(component, event, helper) {
        console.log('In handleRemoveAttachment ');
        helper.toggleSpinner(component, event, helper);
        helper.removeAttachment(component, event);
    },
    
    generateDigitalAssets : function(component, event, helper) {
        helper.generateDigitalAssets(component, event);
    },
    
})