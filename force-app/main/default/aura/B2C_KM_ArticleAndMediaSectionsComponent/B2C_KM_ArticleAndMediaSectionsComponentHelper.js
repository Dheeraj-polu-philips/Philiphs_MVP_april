({
    toggleSpinner: function (component, event) {
        var spinner = component.find("spinnerMedia");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    
	setAssetsURL : function(component, event) {
        var sectionId = component.get("v.sectionId");
        var articleDetail = component.get("v.articleDetail");
        if(sectionId == 0) {
            var completeValue = articleDetail.Upload_Digital_Assets__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            console.log(finalMediaUrl.replaceAll('amp;',''));
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 1) {
            var completeValue = articleDetail.Upload_Digital_Assets1__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 2) {
            var completeValue = articleDetail.Upload_Digital_Assets2__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 3) {
            var completeValue = articleDetail.Upload_Digital_Assets3__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 4) {
            var completeValue = articleDetail.Upload_Digital_Assets4__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 5) {
            var completeValue = articleDetail.Upload_Digital_Assets5__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 6) {
            var completeValue = articleDetail.Upload_Digital_Assets6__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 7) {
            var completeValue = articleDetail.Upload_Digital_Assets7__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 8) {
            var completeValue = articleDetail.Upload_Digital_Assets8__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 9) {
            var completeValue = articleDetail.Upload_Digital_Assets9__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 10) {
            var completeValue = articleDetail.Upload_Digital_Assets10__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 11) {
            var completeValue = articleDetail.Upload_Digital_Assets11__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 12) {
            var completeValue = articleDetail.Upload_Digital_Assets12__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 13) {
            var completeValue = articleDetail.Upload_Digital_Assets13__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 14) {
            var completeValue = articleDetail.Upload_Digital_Assets14__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 15) {
            var completeValue = articleDetail.Upload_Digital_Assets15__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 16) {
            var completeValue = articleDetail.Upload_Digital_Assets16__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 17) {
            var completeValue = articleDetail.Upload_Digital_Assets17__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 18) {
            var completeValue = articleDetail.Upload_Digital_Assets18__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 19) {
            var completeValue = articleDetail.Upload_Digital_Assets19__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 20) {
            var completeValue = articleDetail.Upload_Digital_Assets20__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else {
            component.set("v.mediaURL", "");
        }        
        setTimeout(function(){ 
            var spinner = component.find("spinnerMedia");
            $A.util.toggleClass(spinner, "slds-hide");
        }, 3000);
	}, 
    
    setImagesURL : function(component, event) {
        var sectionId = component.get("v.sectionId");
        var articleDetail = component.get("v.articleDetail");
        var selectedImgValue = component.get("v.selectedImgValue");
        if(sectionId == 0 && selectedImgValue == 1) {
            var completeValue = articleDetail.Upload_Main_Image_1__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 0 && selectedImgValue == 2) {
            var completeValue = articleDetail.Upload_Main_Image_2__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 0 && selectedImgValue == 3) {
            var completeValue = articleDetail.Upload_Main_Image_3__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 0 && selectedImgValue == 4) {
            var completeValue = articleDetail.Upload_Main_Image_4__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 0 && selectedImgValue == 5) {
            var completeValue = articleDetail.Upload_Main_Image_5__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 1 && selectedImgValue == 1) {
            var completeValue = articleDetail.Upload_Image1_1__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 1 && selectedImgValue == 2) {
            var completeValue = articleDetail.Upload_Image1_2__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 1 && selectedImgValue == 3) {
            var completeValue = articleDetail.Upload_Image1_3__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 1 && selectedImgValue == 4) {
            var completeValue = articleDetail.Upload_Image1_4__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 1 && selectedImgValue == 5) {
            var completeValue = articleDetail.Upload_Image1_5__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 2 && selectedImgValue == 1) {
            var completeValue = articleDetail.Upload_Image2_1__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 2 && selectedImgValue == 2) {
            var completeValue = articleDetail.Upload_Image2_2__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 2 && selectedImgValue == 3) {
            var completeValue = articleDetail.Upload_Image2_3__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 2 && selectedImgValue == 4) {
            var completeValue = articleDetail.Upload_Image2_4__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 2 && selectedImgValue == 5) {
            var completeValue = articleDetail.Upload_Image2_5__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 3 && selectedImgValue == 1) {
            var completeValue = articleDetail.Upload_Image3_1__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 3 && selectedImgValue == 2) {
            var completeValue = articleDetail.Upload_Image3_2__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 3 && selectedImgValue == 3) {
            var completeValue = articleDetail.Upload_Image3_3__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 3 && selectedImgValue == 4) {
            var completeValue = articleDetail.Upload_Image3_4__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        } else if(sectionId == 3 && selectedImgValue == 5) {
            var completeValue = articleDetail.Upload_Image3_5__c;
            var splitHrefStart = completeValue.split('href="');
            var splitHrefEnd = splitHrefStart[1].split('"');
            var finalMediaUrl = splitHrefEnd[0];
            component.set("v.mediaURL", finalMediaUrl.replaceAll('amp;',''));
        }
        setTimeout(function(){ 
            var spinner = component.find("spinnerMedia");
            $A.util.toggleClass(spinner, "slds-hide");
        }, 3000);
	},
    
    getArticleDetails : function(component, event) {
        var action = component.get('c.ArticleDetails'); 
        action.setParams({
            "knaid" : component.get('v.recordId')  
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state == 'SUCCESS') {
                var result = response.getReturnValue();
                if(result.PublishStatus == 'Draft') {
                    document.getElementById("draft").classList.remove("displayNone");
                    document.getElementById("published").classList.add("displayNone");
                } else {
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
    }
})