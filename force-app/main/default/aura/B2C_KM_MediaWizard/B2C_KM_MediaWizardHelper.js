({
    toggleSpinner: function (component, event) {
        var spinner = component.find("spinnerMedia");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    
	getArticleDetails : function(component, event) {
        var action = component.get('c.ArticleRequiredDetails'); 
        action.setParams({
            "knaid" : component.get('v.recordId')  
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state == 'SUCCESS') {
                var result = response.getReturnValue();
                if(result.PublishStatus == 'Draft') {
                    component.set("v.isArticlePublished", false);
                    document.getElementById("draft").classList.remove("displayNone");
                    document.getElementById("published").classList.add("displayNone");
                } else {
                    component.set("v.isArticlePublished", true);
                    document.getElementById("draft").classList.add("displayNone");
                    document.getElementById("published").classList.remove("displayNone");
                }
                component.set("v.articleDetail", result);
                this.sectionMenuItems(component, event);
            } else {
                console.log(' State is >>> ' + state);
                console.log(' Error is >>> ');
                console.log(response.getError());
                this.toggleSpinner(component, event);
            }
        });
        $A.enqueueAction(action);
    },
    
    checkSectionFiles: function (component, event, sectionValue, sectionImageValue) {
        var articleDetail = component.get("v.articleDetail");
        var imageName;
        var videoName;
        var attchName;
        var altTagImg;
        var altTagAttachment = "";
        if(sectionValue == 0) {
            if(sectionImageValue == 0) {
                imageName = articleDetail.Main_Image__c;
                videoName = articleDetail.Main_Video__c;
                attchName = articleDetail.Main_Atachment__c;
                altTagImg = articleDetail.Alt_Tag_Image__c;
                altTagAttachment = articleDetail.Alt_Tag_Attachment__c;
            } 
            if(sectionImageValue == 1){
                imageName = articleDetail.Main_Image1__c;
                altTagImg = articleDetail.Main_Alt_Tag_Image1__c;
            }
            if(sectionImageValue == 2){
                imageName = articleDetail.Main_Image2__c;
                altTagImg = articleDetail.Main_Alt_Tag_Image2__c;
            }
            if(sectionImageValue == 3){
                imageName = articleDetail.Main_Image3__c;
                altTagImg = articleDetail.Main_Alt_Tag_Image3__c;
            }
            if(sectionImageValue == 4){
                imageName = articleDetail.Main_Image4__c;
                altTagImg = articleDetail.Main_Alt_Tag_Image4__c;
            }
            if(sectionImageValue == 5){
                imageName = articleDetail.Main_Image5__c;
                altTagImg = articleDetail.Main_Alt_Tag_Image5__c;
            }
        }
        if(sectionValue == 1) {
            if(sectionImageValue == 0) {
                imageName = articleDetail.Image1__c;
                videoName = articleDetail.Video1__c;
                attchName = articleDetail.Attachment1__c;
                altTagImg = articleDetail.Alt_Tag_Image1__c;
                altTagAttachment = articleDetail.Alt_Tag_Attachment1__c;
            } 
            if(sectionImageValue == 1) {
                imageName = articleDetail.Image1_1__c;
                altTagImg = articleDetail.Alt_Tag_Image1_1__c;
            }
            if(sectionImageValue == 2) {
                imageName = articleDetail.Image1_2__c;
                altTagImg = articleDetail.Alt_Tag_Image1_2__c;
            }
            if(sectionImageValue == 3) {
                imageName = articleDetail.Image1_3__c;
                altTagImg = articleDetail.Alt_Tag_Image1_3__c;
            }
            if(sectionImageValue == 4) {
                imageName = articleDetail.Image1_4__c;
                altTagImg = articleDetail.Alt_Tag_Image1_4__c;
            }
            if(sectionImageValue == 5) {
                imageName = articleDetail.Image1_5__c;
                altTagImg = articleDetail.Alt_Tag_Image1_5__c;
            }
        }
        if(sectionValue == 2) {
            if(sectionImageValue == 0) {
                imageName = articleDetail.Image2__c;
                videoName = articleDetail.Video2__c;
                attchName = articleDetail.Attachment2__c;
                altTagImg = articleDetail.Alt_Tag_Image2__c;
                altTagAttachment = articleDetail.Alt_Tag_Attachment2__c;
            }
            if(sectionImageValue == 1) {
                imageName = articleDetail.Image2_1__c;
                altTagImg = articleDetail.Alt_Tag_Image2_1__c;
            }
            if(sectionImageValue == 2) {
                imageName = articleDetail.Image2_2__c;
                altTagImg = articleDetail.Alt_Tag_Image2_2__c;
            }
            if(sectionImageValue == 3) {
                imageName = articleDetail.Image2_3__c;
                altTagImg = articleDetail.Alt_Tag_Image2_3__c;
            }
            if(sectionImageValue == 4) {
                imageName = articleDetail.Image2_4__c;
                altTagImg = articleDetail.Alt_Tag_Image2_4__c;
            }
            if(sectionImageValue == 5) {
                imageName = articleDetail.Image2_5__c;
                altTagImg = articleDetail.Alt_Tag_Image2_5__c;
            }
        }
        if(sectionValue == 3) {
            if(sectionImageValue == 0) {
                imageName = articleDetail.Image3__c;
                videoName = articleDetail.Video3__c;
                attchName = articleDetail.Attachment3__c;
                altTagImg = articleDetail.Alt_Tag_Image3__c;
                altTagAttachment = articleDetail.Alt_Tag_Attachment3__c;
            } 
            if(sectionImageValue == 1) {
                imageName = articleDetail.Image3_1__c;
                altTagImg = articleDetail.Alt_Tag_Image3_1__c;
            }
            if(sectionImageValue == 2) {
                imageName = articleDetail.Image3_2__c;
                altTagImg = articleDetail.Alt_Tag_Image3_2__c;
            }
            if(sectionImageValue == 3) {
                imageName = articleDetail.Image3_3__c;
                altTagImg = articleDetail.Alt_Tag_Image3_3__c;
            }
            if(sectionImageValue == 4) {
                imageName = articleDetail.Image3_4__c;
                altTagImg = articleDetail.Alt_Tag_Image3_4__c;
            }
            if(sectionImageValue == 5) {
                imageName = articleDetail.Image3_5__c;
                altTagImg = articleDetail.Alt_Tag_Image3_5__c;
            }
        }
        if(sectionValue == 4) {
            imageName = articleDetail.Image4__c;
            videoName = articleDetail.Video4__c;
            attchName = articleDetail.Attachment4__c;
            altTagImg = articleDetail.Alt_Tag_Image4__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment4__c;
        }
        if(sectionValue == 5) {
            imageName = articleDetail.Image5__c;
            videoName = articleDetail.Video5__c;
            attchName = articleDetail.Attachment5__c;
            altTagImg = articleDetail.Alt_Tag_Image5__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment5__c;
        }
        if(sectionValue == 6) {
            imageName = articleDetail.Image6__c;
            videoName = articleDetail.Video6__c;
            attchName = articleDetail.Attachment6__c;
            altTagImg = articleDetail.Alt_Tag_Image6__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment6__c;
        }
        if(sectionValue == 7) {
            imageName = articleDetail.Image7__c;
            videoName = articleDetail.Video7__c;
            attchName = articleDetail.Attachment7__c;
            altTagImg = articleDetail.Alt_Tag_Image7__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment7__c;
        }
        if(sectionValue == 8) {
            imageName = articleDetail.Image8__c;
            videoName = articleDetail.Video8__c;
            attchName = articleDetail.Attachment8__c;
            altTagImg = articleDetail.Alt_Tag_Image8__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment8__c;
        }
        if(sectionValue == 9) {
            imageName = articleDetail.Image9__c;
            videoName = articleDetail.Video9__c;
            attchName = articleDetail.Attachment9__c;
            altTagImg = articleDetail.Alt_Tag_Image9__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment9__c;
        }
        if(sectionValue == 10) {
            imageName = articleDetail.Image10__c;
            videoName = articleDetail.Video10__c;
            attchName = articleDetail.Attachment10__c;
            altTagImg = articleDetail.Alt_Tag_Image10__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment10__c;
        }
        if(sectionValue == 11) {
            imageName = articleDetail.Image11__c;
            videoName = articleDetail.Video11__c;
            attchName = articleDetail.Attachment11__c;
            altTagImg = articleDetail.Alt_Tag_Image11__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment11__c;
        }   
        if(sectionValue == 12) {
            imageName = articleDetail.Image12__c;
            videoName = articleDetail.Video12__c;
            attchName = articleDetail.Attachment12__c;
            altTagImg = articleDetail.Alt_Tag_Image12__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment12__c;
        }
        if(sectionValue == 13) {
            imageName = articleDetail.Image13__c;
            videoName = articleDetail.Video13__c;
            attchName = articleDetail.Attachment13__c;
            altTagImg = articleDetail.Alt_Tag_Image13__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment13__c;
        }
        if(sectionValue == 14) {
            imageName = articleDetail.Image14__c;
            videoName = articleDetail.Video14__c;
            attchName = articleDetail.Attachment14__c;
            altTagImg = articleDetail.Alt_Tag_Image14__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment14__c;
        }
        if(sectionValue == 15) {
            imageName = articleDetail.Image15__c;
            videoName = articleDetail.Video15__c;
            attchName = articleDetail.Attachment15__c;
            altTagImg = articleDetail.Alt_Tag_Image15__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment15__c;
        }
        if(sectionValue == 16) {
            imageName=articleDetail.Image16__c;
            videoName=articleDetail.Video16__c;
            attchName=articleDetail.Attachment16__c;
            altTagImg = articleDetail.Alt_Tag_Image16__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment16__c;
        }
        if(sectionValue == 17) {
            imageName = articleDetail.Image17__c;
            videoName = articleDetail.Video17__c;
            attchName = articleDetail.Attachment17__c;
            altTagImg = articleDetail.Alt_Tag_Image17__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment17__c;
        }
        if(sectionValue == 18) {
            imageName = articleDetail.Image18__c;
            videoName = articleDetail.Video18__c;
            attchName = articleDetail.Attachment18__c;
            altTagImg = articleDetail.Alt_Tag_Image18__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment18__c;
        }
        if(sectionValue == 19) {
            imageName = articleDetail.Image19__c;
            videoName = articleDetail.Video19__c;
            attchName = articleDetail.Attachment19__c;
            altTagImg = articleDetail.Alt_Tag_Image19__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment19__c;
        }
        if(sectionValue == 20) {
            imageName = articleDetail.Image20__c;
            videoName = articleDetail.Video20__c;
            attchName = articleDetail.Attachment20__c;
            altTagImg = articleDetail.Alt_Tag_Image20__c;
            altTagAttachment = articleDetail.Alt_Tag_Attachment20__c;
        }
        
        
        if(imageName != undefined){
            component.set("v.imageName", imageName);
            component.set("v.isDisableImage", true);
        } else {
            component.set("v.imageName", "");
            component.set("v.isDisableImage", false);
        }
        if(videoName != undefined){
            component.set("v.videoName", videoName);
            component.set("v.isDisableVideo", true);
        } else {
            component.set("v.videoName", "");
            component.set("v.isDisableVideo", false);
        }
        if(attchName != undefined){
            component.set("v.attchName", attchName);
            component.set("v.isDisableAttach", true);
        } else {
            component.set("v.attchName", "");
            component.set("v.isDisableAttach", false);
        }
        if(altTagImg != undefined){
            component.set("v.altTagImg", altTagImg);
        } else {
            component.set("v.altTagImg", "");
        }
        if(altTagAttachment != undefined){
            component.set("v.altTagAttachment", altTagAttachment);
        } else {
            component.set("v.altTagAttachment", "");
        }
    },

    sectionMenuItems : function(component, event) {
        let articleDetail = component.get("v.articleDetail");
        let mainSection = articleDetail.Title != null ? " - " + articleDetail.Title : "";
        let section1 = articleDetail.Title1__c != null ? " - " + articleDetail.Title1__c : "";
        let section2 = articleDetail.Title2__c != null ? " - " + articleDetail.Title2__c : "";
        let section3 = articleDetail.Title3__c != null ? " - " + articleDetail.Title3__c : "";
        let section4 = articleDetail.Title4__c != null ? " - " + articleDetail.Title4__c : "";
        let section5 = articleDetail.Title5__c != null ? " - " + articleDetail.Title5__c : "";
        let section6 = articleDetail.Title6__c != null ? " - " + articleDetail.Title6__c : "";
        let section7 = articleDetail.Title7__c != null ? " - " + articleDetail.Title7__c : "";
        let section8 = articleDetail.Title8__c != null ? " - " + articleDetail.Title8__c : "";
        let section9 = articleDetail.Title9__c != null ? " - " + articleDetail.Title9__c : "";
        let section10 = articleDetail.Title10__c != null ? " - " + articleDetail.Title10__c : "";
        let section11 = articleDetail.Title11__c != null ? " - " + articleDetail.Title11__c : "";
        let section12 = articleDetail.Title12__c != null ? " - " + articleDetail.Title12__c : "";
        let section13 = articleDetail.Title13__c != null ? " - " + articleDetail.Title13__c : "";
        let section14 = articleDetail.Title14__c != null ? " - " + articleDetail.Title14__c : "";
        let section15 = articleDetail.Title15__c != null ? " - " + articleDetail.Title15__c : "";
        let section16 = articleDetail.Title16__c != null ? " - " + articleDetail.Title16__c : "";
        let section17 = articleDetail.Title17__c != null ? " - " + articleDetail.Title17__c : "";
        let section18 = articleDetail.Title18__c != null ? " - " + articleDetail.Title18__c : "";
        let section19 = articleDetail.Title19__c != null ? " - " + articleDetail.Title19__c : "";
        let section20 = articleDetail.Title20__c != null ? " - " + articleDetail.Title20__c : "";
        var sections = [
            {value: 0, label: "Main Media Section" + mainSection},
            {value: 1, label: "Section 1" + section1},
            {value: 2, label: "Section 2" + section2},
            {value: 3, label: "Section 3" + section3},
            {value: 4, label: "Section 4" + section4},
            {value: 5, label: "Section 5" + section5},
            {value: 6, label: "Section 6" + section6},
            {value: 7, label: "Section 7" + section7},
            {value: 8, label: "Section 8" + section8},
            {value: 9, label: "Section 9" + section9},
            {value: 10, label: "Section 10" + section10},
            {value: 11, label: "Section 11" + section11},
            {value: 12, label: "Section 12" + section12},
            {value: 13, label: "Section 13" + section13},
            {value: 14, label: "Section 14" + section14},
            {value: 15, label: "Section 15" + section15},
            {value: 16, label: "Section 16" + section16},
            {value: 17, label: "Section 17" + section17},
            {value: 18, label: "Section 18" + section18},
            {value: 19, label: "Section 19" + section19},
            {value: 20, label: "Section 20" + section20},
        ];
        component.set("v.sections", sections);
        this.toggleSpinner(component, event);
    },
    
    setImageSectionSelectList : function(component, event, sectionId) {
        component.set("v.sectionImageValue", -1);
        if(sectionId > 0) {
            var imageSections = [
                {value: 0, label: "Upload Digital Assets" + sectionId},
                {value: 1, label: "Upload Image " + (sectionId) + '.2'},
                {value: 2, label: "Upload Image " + (sectionId) + '.3'},
                {value: 3, label: "Upload Image " + (sectionId) + '.4'},
                {value: 4, label: "Upload Image " + (sectionId) + '.5'},
                {value: 5, label: "Upload Image " + (sectionId) + '.6'},
        	];
        	component.set("v.imageSections", imageSections);
    	} else if(sectionId == 0) {
    		var imageSections = [
                {value: 0, label: "Upload Main Digital Assets"},
                {value: 1, label: "Upload Main Image 2"},
                {value: 2, label: "Upload Main Image 3"},
                {value: 3, label: "Upload Main Image 4"},
                {value: 4, label: "Upload Main Image 5"},
                {value: 5, label: "Upload Main Image 6"},
        	];
        	component.set("v.imageSections", imageSections);
		}
    },
    
    resetValues : function(component, event) {
        var generateAssets = component.get("v.isDisableGenerateAssets");
        if(!generateAssets) {
            let isConfirm = confirm("Do you want to go back to select uploading assets in other sections too? Note that any non generated assets will be lost.");
            if(isConfirm) {
                component.set("v.isDisableGenerateAssets", true);
                this.toggleSpinner(component, event);
                this.getArticleDetails(component, event);
            } else{
                return;
            }
        }
        var isSuccess = component.get("v.isSuccess");
        if(isSuccess) {
            this.toggleSpinner(component, event);
            this.getArticleDetails(component, event);
            component.set("v.isSuccess", false);
        }
        component.set("v.showSelectSections", true);
        component.set("v.isDisableImageOptions", true);
        component.set("v.isMainSection", false);
        component.set("v.sectionValue", -1);
        component.set("v.sectionImageValue", -1);
        component.set("v.fileName", "No File Selected..");
        component.set("v.errorMsg", "");
        component.set("v.imageName", "");
        component.set("v.videoName", "");
        component.set("v.attchName", "");
        component.set("v.altTagImg", "");
        component.set("v.altTagAttachment", "");
        component.set("v.isDisableImage", false);
        component.set("v.isDisableVideo", false);
        component.set("v.isDisableAttach", false);
    },
            
    removeImage : function(component, event) {
        var action = component.get('c.RemoveImage'); 
        action.setParams({
            knowledgeId: component.get("v.recordId"), 
            sectionId: component.get("v.sectionValue"),
            imgId: component.get("v.sectionImageValue")
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state == 'SUCCESS') {
                component.set("v.imageName", "");
                component.set("v.isDisableImage", false);
                console.log('Remove Image state is >>> ' + state);
                this.toggleSpinner(component, event);
            } else {
                console.log('Remove Image State is >>> ' + state);
                this.toggleSpinner(component, event);
                console.log(response.getError());
            }
        });
        $A.enqueueAction(action);
    },
        
    removeVideo : function(component, event) {
        var action = component.get('c.RemoveVideo'); 
        action.setParams({
            knowledgeId: component.get("v.recordId"), 
            sectionId: component.get("v.sectionValue")
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state == 'SUCCESS') {
                component.set("v.videoName", "");
                component.set("v.isDisableVideo", false);
                console.log('Remove Video state is >>> ' + state);
                this.toggleSpinner(component, event);
            } else {
                console.log('Remove Video State is >>> ' + state);
                this.toggleSpinner(component, event);
                console.log(response.getError());
            }
        });
        $A.enqueueAction(action);
    },
        
    removeAttachment : function(component, event) {
        var action = component.get('c.RemoveAttchment'); 
        action.setParams({
            knowledgeId: component.get("v.recordId"), 
            sectionId: component.get("v.sectionValue")
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state == 'SUCCESS') {
                component.set("v.attchName", "");
                component.set("v.isDisableAttach", false);
                console.log('Remove Attachment state is >>> ' + state);
                this.toggleSpinner(component, event);
            } else {
                console.log('Remove Attachment State is >>> ' + state);
                this.toggleSpinner(component, event);
                console.log(response.getError());
            }
        });
        $A.enqueueAction(action);
    },

	generateDigitalAssets : function (component, event) {
        this.toggleSpinner(component, event);
        var action = component.get('c.RenameFileandGeneratURL');
        action.setParams({
            knowledgeId: component.get("v.recordId"), 
            sectionId: component.get("v.sectionValue"),
            imgId: component.get("v.sectionImageValue"),
            altTagImg: component.get("v.altTagImg"),
            altTagAttachment: component.get("v.altTagAttachment"),
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state == 'SUCCESS') {
                component.set("v.isSuccess", true);
                component.set("v.isDisableGenerateAssets", true);
                this.toggleSpinner(component, event);
            } else {
                this.toggleSpinner(component, event);
                component.set("v.isSuccess", false);
                console.log(' State is >>> ' + state);
                console.log(response.getError());
            }
        });
        $A.enqueueAction(action);
    },
    
    updateDocument : function(component, event, contentId, contentTitle, contentType) {  
        var action = component.get("c.UpdateContentTitle");  
        action.setParams({
            "documentId": contentId,  
            "title": contentTitle, 
        });  
        action.setCallback(this,function(response){  
            var state = response.getState();  
            if(state=='SUCCESS') {  
                var result = response.getReturnValue();
                console.log('Result Returned:- ' + result); 
                if(result == 'successful') {
                    component.set("v.isDisableGenerateAssets", false);
                    if(contentType == 'image') {
                        component.set("v.isDisableImage", true);
                    } else if(contentType == 'video') {
                        component.set("v.isDisableVideo", true);
                    } else if(contentType == 'pdf') {
                        component.set("v.isDisableAttach", true);
                    }
                }
            }
        });  
        $A.enqueueAction(action);  
   },  
    
})