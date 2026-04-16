({
    fetchMyProductTests  : function(component,event) {
        console.log("fetchMyProductTests 2021");
        var productTestId = component.get("v.testId");        
        var action = component.get("c.getSelectedPTRecord");
        action.setParams({ productTestRecId : productTestId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {                
                component.set("v.ProductTestRec", response.getReturnValue());
                if(component.get("v.ProductTestRec").RecordType.Name == "Unknown Products"){
                	component.set("v.Qtab1", true);
                }else{component.set("v.Qtab1", false);}
                var productTest = response.getReturnValue();
                $A.createComponent(
                    "c:B2C_PTP_BreadCrumbComponent",
                    {
                        "pageName" : "MyTestDetailPage", 
                        "productTestName" : productTest.Name 
                    },
                    function(breadCrumb){
                        if (component.isValid()) {
                            var myPage = component.find("breadCrumbDiv");
                            myPage.set("v.body", breadCrumb);
                        }
                    }
                );
            }            
            else if (state === "INCOMPLETE") {
            }            
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                        }
                    } else {
                    }
                }
        });        
        $A.enqueueAction(action);
    },
    fetchReviewLinks  : function(component,event) {
        console.log('inside fetchReviewLinks ');
        var productTestId = component.get("v.testId");   
        var urlParams = this.getQueryParams(component, event, location.search);
        var mode = (urlParams.mode) ? urlParams.mode : 'false';
        var action = component.get("c.getReviewLinks");
        action.setParams({ ProductTestId : productTestId,
                          mode : mode});
        // action.setParams({ mode : mode});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") { 
                console.log('Inside Success');
                var result = response.getReturnValue();
                console.log('>>>>>>>>>>'+JSON.stringify(result));
                component.set("v.ReviewLink", response.getReturnValue());
                console.log('reviewlink value'+component.get("v.ReviewLink"));
                var reviewLinkflag = component.get("v.ReviewLink");
                for(var idx = 0; idx < reviewLinkflag.length; idx++){
                    //component.set("v.ReviewTabShow", true);   
                    if(!reviewLinkflag[idx].Disablebutton || mode == 'Preview')
                    {
                        component.set("v.ReviewTabShow", true);   
                        break; 
                    }
                    
                }
            }            
            else if (state === "INCOMPLETE") {
                console.log('Inside Incomplete');
            }            
                else if (state === "ERROR") {
                    console.log('Inside Error');
                    var errors = response.getError();
                    
                    if (errors) {
                        var resultError = errors
                        console.log('error......'+JSON.stringify(resultError));
                        if (errors[0] && errors[0].message) {
                        }
                    } else {
                    }
                }
        });        
        $A.enqueueAction(action);
    },
    setQuestions: function(component,event)
    {
        var urlParams = this.getQueryParams(component, event, location.search);
        var mode = (urlParams.mode) ? urlParams.mode : 'false';
        var productTestId = component.get("v.testId");        
        var action = component.get("c.getQuestions");
        action.setParams({ ProductTestId : productTestId,
                          mode : mode});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") { 
                // alert("key");
                var ques ;
                var ques2;
                var ques3;
                var quesNum = 0 ;
                var quesNum2 = 0;
                var quesNum3 = 0;
                var responseVar = response.getReturnValue();
                for(var key in responseVar){
                    if(key == "Questionnaire1"){
                        ques = responseVar[key]
                    }
                    if(key == "Questionnaire2"){
                        ques2 = responseVar[key]
                    }
                    if(key == "Questionnaire3"){
                        ques3 = responseVar[key]
                    }
                    // records.push({key : key, value : responseVar[key]});
                }
                for(var idx = 0; idx < 5; idx++)
                {
                    if(ques != null && ques.length > 0 && ques.length > idx){
                        ques[idx].paginationFlage = 'true';
                        quesNum = quesNum + 1;
                    }
                    if(ques2 != null && ques2.length > 0 && ques2.length > idx){
                        ques2[idx].paginationFlage = 'true';
                        quesNum2 = quesNum2 + 1;
                    }
                    if(ques3 != null && ques3.length > 0 && ques3.length > idx){
                        ques3[idx].paginationFlage = 'true';
                        quesNum3 = quesNum3 +1;
                    }
                }
                component.set("v.QuestionWrapper", ques);
                component.set("v.QuestionWrapper2", ques2);
                component.set("v.QuestionWrapper3", ques3);
                component.set("v.QuestionWrappermNumber", quesNum);
                component.set("v.QuestionWrappermNumber2",quesNum2);
                component.set("v.QuestionWrappermNumber3", quesNum3);
                
                if(ques.length == quesNum){
                    console.log('component is nextButton' + component.find("nextButton"));
                    component.set("v.QuestionWrapperPagination",true);
                }
                if(ques2.length == quesNum2){
                    console.log('component is nextButton' + component.find("nextButton2"));
                    component.set("v.QuestionWrapperPagination2",true);
                }
                // var n = component.get("PaginationSize");
                if(ques3.length == quesNum3){
                    component.set("v.QuestionWrapperPagination3",true);
                    //alert( ques3.length +"...."+  component.get("v.QuestionWrapperPagination3"));
                }
                if(ques != null && ques.length > 0 ){
                    
                    var total = (Math.ceil(ques.length/5));
                    component.set("v.TotalPaginationNumber",total);
                    //  alert( component.get("v.TotalPaginationNumber"));
                    
                }
                if(ques2 != null && ques2.length > 0 ){
                    var total =(Math.ceil(ques2.length/5));
                    component.set("v.TotalPaginationNumber2",total);
                }
                if(ques3 != null && ques3.length > 0 ){
                    var total =(Math.ceil(ques3.length/5));
                    component.set("v.TotalPaginationNumber3",total);
                }
                console.log('QuestionWrapper :'+JSON.stringify(responseVar));
                //  this.hideShowTab(component,event); 
                //component.set("v.QuestionWrapper", response.getReturnValue());
            }            
            else if (state === "INCOMPLETE") {
            }            
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                        }
                    } else {
                    }
                }
        });        
        $A.enqueueAction(action);
        
    },
    
    UpdateReviewLinks : function(component,event) {   
        var fileName = component.get("v.fileName");
        console.log('UpdateReviewLinks  '+fileName);
        if (fileName != '')
        {
            console.log('UpdateReviewLinks  '+fileName);
            this.uploadSS(component,event);
        }
        var productTestId = component.get("v.testId");
        //var reviewURL = component.get("v.Testerreviewlink");
        var PlatformNumbers = component.get("v.PlatformNumber");
        var philipsReviewSubmitted = component.get("v.bringSecPopAttr");
        var indexnum = component.get("v.indexnum");
        var fileName = '';
        console.log("Rahul TOday: " + philipsReviewSubmitted + " , " + PlatformNumbers);
        var action = component.get("c.getPTRupdate");
        action.setParams({ PTId : productTestId,
                          philipsReview : philipsReviewSubmitted,
                          PlatformNumber : PlatformNumbers});
        action.setCallback(this, function(response) {
            console.log('component is valide' + component.isValid());
            var methodresponse = response.getReturnValue();
            
            if (methodresponse == false) {
                console.log('87:'+methodresponse);
                component.set("v.fileName", fileName);
                var modalContent = component.find("modalContent"),
                    modalBg = component.find("modalBg");
                /*   $A.util.removeClass(modalContent, "slds-fade-in-open");
                $A.util.addClass(modalContent, "slds-fade-in-close");
                $A.util.removeClass(modalBg, "slds-backdrop--open");
                $A.util.addClass(modalBg, "slds-backdrop--close");*/
                
                reviewId = event.target.getAttribute('data-reviewId');
                document.getElementById(reviewId).classList.remove("open");
                
                /*if(PlatformNumbers == 1)
                {
                    this.modelOpenNew(component, event);
                }*/
                
            }            
            else {
                console.log('97:'+methodresponse);
                component.set("v.fileName", fileName);
                var modalContent = component.find("modalContent"),
                    modalBg = component.find("modalBg");
                
                /* $A.util.removeClass(modalContent, "slds-fade-in-open");
                $A.util.addClass(modalContent, "slds-fade-in-close");
                $A.util.removeClass(modalBg, "slds-backdrop--open");
                $A.util.addClass(modalBg, "slds-backdrop--close");*/
                
                reviewId = event.target.getAttribute('data-reviewId');
                document.getElementById(reviewId).classList.remove("open");
                /*if(PlatformNumbers == 1)
                {
                    this.modelOpenNew(component, event);
                }*/
                console.log('hereee');
                console.log('here val is'+productTestId);
                var appEvent = $A.get("e.c:B2C_PTP_TestDetailClickEvent");
                appEvent.setParams({
                    "compid": "c:B2C_PTP_ProductTestCompleteStage",
                    "productTestId": productTestId,
                });
                appEvent.fire();
            }            
            
        });        
        $A.enqueueAction(action);
        var indexnum = component.get("v.indexnum"),        
            currentLinks = component.get("v.ReviewLink");
        currentLinks[indexnum].Disablebutton = true;
        component.set("v.ReviewLink", currentLinks);
        
        /* US#854262 */
        var productTestId = component.get("v.testId");
        var action = component.get("c.getMyPTR");
        action.setParams({ ptID : productTestId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {                
                var res = response.getReturnValue();
                component.set("v.ProductRegTestRec", res);
                if(res[0] != null && res[0] != undefined && res[0] != ''){
                    if(res[0].Number_of_Reviews_Left__c == 0){
                        this.UpdateTabs(component, event);
                    }
                }
                
            }            
        });        
        $A.enqueueAction(action);
        
       // $A.getCallback(); // /* US#854262 */ 05/04/2021 we have commented this line, as we found no use of this line.
        
        
        
    },
    uploadSS: function(component,event) {
        console.log('243***');
        //var fileInput = component.find("fileId").get("v.files");
        //console.log('file  '+fileInput);
        var file = component.get("v.file");
        console.log('file  '+file);
        var objFileReader = new FileReader();
        var self = this;  
        objFileReader.onload = (function() {
            var fileContents = objFileReader.result;
            var base64 = 'base64,';
            var dataStart = fileContents.indexOf(base64) + base64.length;
            fileContents = fileContents.substring(dataStart);
            self.uploadProcess(component, file, fileContents);
        });
        objFileReader.readAsDataURL(file);
        
    },
    uploadProcess: function(component, file, fileContents) {
        console.log("in uploadprocess");
        var productTestId = component.get("v.testId");
        var reviewplatformname = component.get("v.ModalPlatformName");
        console.log('filename'+filename);
        console.log('filename'+file.type);
        var filename = file.name;
        var bfrdotFilename = filename.substr(0, filename.indexOf('.')); 
        var FilenameExtension = filename.substr(filename.indexOf('.'));
        var action = component.get("c.createPTRattachement");
        action.setParams({
            parentId: productTestId,
            fileName1: reviewplatformname,
            fileName2: bfrdotFilename,
            fileName3:FilenameExtension,
            base64Data: encodeURIComponent(fileContents),
            contentType: file.type});
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {  
            }            
            else if (state === "INCOMPLETE") {
            }            
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                        }
                    } else {
                    }
                }
        });
        $A.enqueueAction(action);
        
    },
    getContainerDiv: function(event, element) {
        var elem;
        if (!element) {
            elem = event.currentTarget;
            //elem = event.srcElement;
        }
        else {
            elem = element;
        }
        //console.log('elemt is'+elem);
        if (elem.classList.contains('slds-tabs--scoped__item')) {
            return elem;
        }
        else {
            return this.getContainerDiv(event, elem.parentElement);
        }
    },
    clearReviewInfoFromUser: function(component,event)
    {
        var action = component.get("c.clearPageRedirectionInfo");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {  
            }            
            else if (state === "INCOMPLETE") {
            }            
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                        }
                    } else {
                    }
                }
        });        
        $A.enqueueAction(action);
        
    },
    fetchProductTestRecordType  : function(component,event) {
        var productTestId = component.get("v.testId");
        var action = component.get("c.getSelectedPTRecordType");
        action.setParams({ productTestRecId : productTestId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {                
                var res = response.getReturnValue();
                component.set("v.ptRecordType", res.recTypeName);
                component.set("v.isReturnProduct", res.isReturnProduct);
                console.log("recordtype"+component.get("v.ptRecordType"));
            }            
            else if (state === "INCOMPLETE") {
            }            
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                        }
                    } else {
                    }
                }
        });        
        $A.enqueueAction(action);
    },
    fetchProductRegTestRecord : function(component,event,helper) {
        var productTestId = component.get("v.testId");
        var action = component.get("c.getMyPTR");
        action.setParams({ ptID : productTestId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {                
                var res = response.getReturnValue();
                component.set("v.ProductRegTestRec", res);
                if(res[0] != null && res[0] != undefined && res[0] != ''){
                    
                    if(res[0].Number_of_Reviews_Left__c == 0){
                        component.set("v.reviewCompleted", true);
                    }
                  
                }
                //alert(component.get("c.reviewCompleted"));
                
                //var ProductRegtest= component.get("v.ProductRegTestRec");
                // var numOfReviewLeft = ProductRegtest[0].Number_of_Reviews_Left__c;
                //alert(numOfReviewLeft);
                //alert(component.get("v.ProductRegTestRec.Number_of_Reviews_Left__c"));
                //  console.log("Product Test Registration Record : "+component.get("v.ProductRegTestRec"));
            }            
            else if (state === "INCOMPLETE") {
            }            
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                        }
                    } else {
                    }
                }
        });        
        $A.enqueueAction(action);
    },
    getQueryParams: function(component, event, url) {
        var qs = url.substring(url.indexOf('?') + 1);
        if (qs) {
            var params = {},
                tokens,
                re = /[?&]?([^=]+)=([^&]*)/g;
            while (tokens = re.exec(qs)) {
                params[decodeURIComponent(tokens[1])] = decodeURIComponent(tokens[2]);
            }
            
            return params;
        } else {
            return false;
        }
    }
    /*  modelOpenNew : function(component, event) {
        console.log("Hello1");
        $A.util.addClass(component.find("modalContent"), 'openSecondPop-up');
        console.log("Hello2");
    }*/
    ,
    /* US#854262 */
    UpdateTabs: function(component, event) {
        console.log("UpdateTabs");
            var tabScope ;
            var ques = component.get("v.QuestionWrapper");
            var ques2 = component.get("v.QuestionWrapper2");
            var ques3 = component.get("v.QuestionWrapper3");
            if(ques != null && ques.length > 0){
                tabScope = 'tab-scoped-2';
            }
            else if(ques2 != null && ques2.length > 0){
                tabScope = 'tab-scoped-3';
                
            }
                else if(ques3 != null && ques3.length > 0){
                    tabScope = 'tab-scoped-4';
                    
                }
                    else if(component.get("v.ReviewTabShow")){
                        tabScope = 'tab-scoped-1';
                        
                    }
            var tabs =  component.find('tabpage');
            for(var idx = 0; idx < tabs.length; idx++)
            { 
                var tab = tabs[idx].elements[0];
                var CC = component.find(tab.children[0].getAttribute('aria-controls'));
                if(idx == 0){
                    $A.util.addClass(tab, 'slds-active');
                    $A.util.addClass(component.find(tab.children[0].getAttribute('aria-controls')), 'slds-show');
                    $A.util.removeClass(component.find(tab.children[0].getAttribute('aria-controls')), 'slds-hide');
                }
                else{
                    $A.util.removeClass(tab, 'slds-active');
                    $A.util.removeClass(component.find(tab.children[0].getAttribute('aria-controls')), 'slds-show');
                    $A.util.addClass(component.find(tab.children[0].getAttribute('aria-controls')), 'slds-hide');
                }
            }
        component.set("v.ReviewTabShow",false);
    }
    
    })