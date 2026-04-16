({
    fetchProductTestdetails : function(component, event, helper) {
        console.log("hello world init method of Review Stage"+component.get("v.testId"));        
        helper.fetchMyProductTests(component,event);
        helper.setQuestions(component,event);
        helper.fetchReviewLinks(component,event);
        helper.clearReviewInfoFromUser(component,event);
        helper.fetchProductTestRecordType(component,event);
        helper.fetchProductRegTestRecord(component,event);
        /* component.set("v.divOpen", "<div>");
        component.set("v.divclose", "</div>");*/
        
        var urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : '';
        component.set("v.locale",locale);
        //component.set("v.locale","Helo");
        component.set("v.fileLength",0);
        
    },
    modelOpen: function(component, event, helper) {
        var modalContent = component.find("modalContent"),
            modalBg = component.find("modalBg"),
            ModalPlatformName = event.target.getAttribute('data-ModalPlatformName'),
            clickedButton = event.target.getAttribute('data-ModalPlatformName'),
            ModalPlatformURL = event.target.getAttribute('data-ModalPlatformURL'),
            PlatformNumber = event.target.getAttribute('data-PlatformNumber'),
            indexnum = event.target.getAttribute('data-index');
        component.set("v.Testerreviewlink", '');
        component.set("v.ModalPlatformName", ModalPlatformName);
        component.set("v.clickedButton", clickedButton);
        component.set("v.PlatformNumber", PlatformNumber);
        component.set("v.indexnum", indexnum);
        
        if (ModalPlatformURL.indexOf("https://") !== -1 || ModalPlatformURL.indexOf("http://") !== -1) {
            component.set("v.ModalPlatformURL", ModalPlatformURL);
        } else {
            var url = 'https://' + ModalPlatformURL;
            component.set("v.ModalPlatformURL", url);
        }
        
        
        reviewId = event.target.getAttribute('data-reviewId');
        reviewLiCount = document.querySelectorAll('.reviewActionSec').length;
        
        if(document.getElementById(reviewId).classList.contains("open")){
            document.getElementById(reviewId).classList.toggle("open");  
        }else{
            for(i=0;i<reviewLiCount;i++){
                document.getElementById("reviewActionId" + i).classList.remove("open");
            }
            document.getElementById(reviewId).classList.add("open");
        }
        
        var filename = component.get("v.fileName");
        if(filename != '')
        {
            component.set("v.fileName",'');
        }
        /*
        $A.util.removeClass(modalContent, "slds-fade-in-close");
        $A.util.addClass(modalContent, "slds-fade-in-open");
        $A.util.removeClass(modalBg, "slds-backdrop--close");
        $A.util.addClass(modalBg, "slds-backdrop--open");*/
        //console.log("RajuSharma : " + component.get("v.fileName"));
        component.set("v.fileLength",0);
        component.set("v.uploadErrorMgs","");
    },
    modelClose : function(component, event, helper) {
        var modalContent = component.find("modalContent"),
            modalBg = component.find("modalBg");
        var fileName = '';
        component.set("v.fileName", fileName);
        $A.util.removeClass(modalContent, "slds-fade-in-open");
        $A.util.addClass(modalContent, "slds-fade-in-close");
        $A.util.removeClass(modalBg, "slds-backdrop--open");
        $A.util.addClass(modalBg, "slds-backdrop--close");
        // $A.util.removeClass(component.find("modalContent"), 'openSecondPop-up');
        //$A.util.removeClass(component.find("modalContent"), 'showC2Btn');
    },
    updateTest: function(component, event, helper) {
        var filename = component.get("v.fileName"),
            ModalPlatformName = event.target.getAttribute('data-ModalPlatformName');
       // var reviewUrl = component.find("secret"),
        //   reviewUrlVal = reviewUrl.get("v.value");
        
        if(ModalPlatformName == 'Philips' || (filename != '' && filename != $A.get("$Label.c.B2C_PTP_ReviewScreenShotMandatory") && filename != $A.get("$Label.c.B2C_PTP_ReviewScreenShotFileExtnError")))
        {	console.log('49:'+ModalPlatformName);
         component.set("v.bringSecPopAttr",true);
         helper.UpdateReviewLinks(component, event);
     
        }
        else
        {
            component.set("v.uploadErrorMgs", $A.get("$Label.c.B2C_PTP_ReviewScreenShotMandatory") );
        }
    },
    submitanswer : function(component,event,helper)
    {
        
        
        //var waitingPanel = component.find("waitingPanel");
        //$A.util.removeClass(waitingPanel, 'slds-hide');
        var urlParams = helper.getQueryParams(component, event, location.search);
        var mode = (urlParams.mode) ? urlParams.mode : 'false';
        // alert(mode);
        if(mode != 'Preview'){
            component.set("v.showMessage", false);
            var wrapperObj;
            var target = event.getSource();  
            var buttonId = target.getLocalId();
            if(buttonId == "submitbutton"){
                wrapperObj = component.get("v.QuestionWrapper");
                component.set("v.errorMessage",false);
            }
            else if(buttonId == "submitbutton2"){
                wrapperObj = component.get("v.QuestionWrapper2");
                component.set("v.errorMessage2",false);
            }
                else  if(buttonId == "submitbutton3"){
                    wrapperObj = component.get("v.QuestionWrapper3");
                    component.set("v.errorMessage3",false);
                }
            
            
            
            var strwrapperObj = JSON.stringify(wrapperObj);
            var productTestId = component.get("v.testId");
            var action = component.get("c.submitAnswers");
            action.setParams({ Questionwrapper : strwrapperObj,
                              ProductTestid : productTestId,
                              quesBatch : buttonId});
            action.setCallback(this, function(response) {
                
                var state = response.getState();
                var strResponse = response.getReturnValue();
                
                //$A.util.addClass(waitingPanel, 'slds-hide');
                console.log('teh response is'+strResponse);
                if (strResponse == "false") {
                    console.log('inside if');
                    if(buttonId == "submitbutton"){
                        component.set("v.QuestionWrapper", null);			   
                    }
                    else if(buttonId == "submitbutton2"){
                        component.set("v.QuestionWrapper2", null);
                    }
                        else  if(buttonId == "submitbutton3"){
                            component.set("v.QuestionWrapper3", null);
                        }
                    
                    var tabScope ;
                    var ques = component.get("v.QuestionWrapper");
                    var ques2 = component.get("v.QuestionWrapper2");
                    var ques3 = component.get("v.QuestionWrapper3");
                    var reviewLinkflag = component.get("v.ReviewLink");
                    
                    
                    if(ques != null && ques.length > 0){
                        tabScope = 'tab-scoped-2';
                    }
                    else if(ques2 != null && ques2.length > 0){
                        tabScope = 'tab-scoped-3';
                        
                    }
                        else if(ques3 != null && ques3.length > 0){
                            tabScope = 'tab-scoped-4';
                            
                        }
                    if(component.get("v.ReviewTabShow")){
                        tabScope = 'tab-scoped-1';
                        
                    }
                    
                    // alert(component.get("v.ReviewTabShow"));
                    // alert(tabScope);          
                    var tabs =  component.find('tabpage');
                    for(var idx = 0; idx < tabs.length; idx++)
                    { 
                        var tab = tabs[idx].elements[0];
                        var CC = component.find(tab.children[0].getAttribute('aria-controls'));
                        var currTabScope= tab.children[0].getAttribute('aria-controls')
                        //alert (CC.Oa);
                        // console.log(CC);
                        if(tabScope == currTabScope){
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
                    if(tabScope == null){
                        component.set("v.showMessage", true);
                    }
                    
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "message": $A.get("$Label.c.B2C_PTP_YourReviewsHave")
                    });
                    toastEvent.fire();
                    
                } 
                else if(strResponse == "Not completed"){
                    if(buttonId == "submitbutton"){
                        component.set("v.errorMessage", true);
                        
                    }
                    else if(buttonId == "submitbutton2"){
                        component.set("v.errorMessage2",true);
                    }
                        else  if(buttonId == "submitbutton3"){
                            component.set("v.errorMessage3",true);
                        }
                    
                }
                    else {
                        // alert('in else');
                        console.log('inside else');
                        var appEvent = $A.get("e.c:B2C_PTP_TestDetailClickEvent");
                        appEvent.setParams({
                            "compid": "c:B2C_PTP_ProductTestCompleteStage",
                            "productTestId": productTestId,
                        });
                        appEvent.fire();
                        
                    } 
            });       
            $A.enqueueAction(action); 
        }
        
    },
    changeTab: function(component, event, helper) {
        console.log("inside changetab");
        var clickedTab = helper.getContainerDiv(event, null);
        var tabs =  component.find('tabpage');
        console.log(clickedTab);
        
        for(var idx = 0; idx < tabs.length; idx++)
        {
            tab = tabs[idx].elements[0];
            $A.util.removeClass(tab, 'slds-active');
            $A.util.removeClass(component.find(tab.children[0].getAttribute('aria-controls')), 'slds-show');
            $A.util.addClass(component.find(tab.children[0].getAttribute('aria-controls')), 'slds-hide');
        }
        
        $A.util.addClass(clickedTab, 'slds-active');
        $A.util.addClass(component.find(clickedTab.children[0].getAttribute('aria-controls')), 'slds-show');
        $A.util.removeClass(component.find(clickedTab.children[0].getAttribute('aria-controls')), 'slds-hide');
        return false; 
    },
    handleFilesChange: function(component, event, helper) {
        var fileName,file;
        //console.log('in hadlefiles');
        if (event.getSource().get("v.files").length > 0) {
            //console.log('246 08494'+event.getSource().get("v.files")[0])
            fileName = event.getSource().get("v.files")[0]['name'];
            file = event.getSource().get("v.files")[0];
        }
        var FilenameExtension = fileName.substr(fileName.indexOf('.'));
        
        
        if(FilenameExtension == '.png' || FilenameExtension == '.jpg' || FilenameExtension == '.jpeg')
        {
            component.set("v.fileName", fileName);
            component.set("v.file", file);
            component.set("v.uploadErrorMgs","");
            component.set("v.fileLength",component.get("v.fileName").length);
            //confirm submission button enable
        }
        else
        { 	
            //component.set("v.fileName", $A.get("$Label.c.B2C_PTP_ReviewScreenShotFileExtnError") );
            component.set("v.uploadErrorMgs", $A.get("$Label.c.B2C_PTP_Review_Submittion_Accordion_Error_Msg_screen") );
            component.set("v.fileName","");
            component.set("v.fileLength",component.get("v.fileName").length);
        }
    },
    afterRender : function(component, event, helper) {
        //   alert("out side CompLoad ");
        if(component.get("v.CompLoad")) {
            // component.set("v.CompLoad", false);
            var tabs =  component.find('tabpage');
             //alert(tabs);
            if(tabs != null){
                component.set("v.CompLoad", false);
                component.set("v.showMessage", false);
                var tab;
                console.log("ReviewTabShow:" + component.get("v.ReviewTabShow"));
                ////
                if(Array.isArray(tabs)){
                    if(component.get("v.ReviewTabShow")){
                        tab = tabs[(tabs.length)-1].elements[0];
                    }else{
                        tab = tab = tabs[0].elements[0];
                    }
                }
                else{
                    tab = tabs.elements[0];
                }
                  
                /////
                /*if(Array.isArray(tabs)){
                   tab = tabs[(tabs.length)-1].elements[0]; //tab = tabs[0].elements[0];
                }
                else{
                    tab = tabs.elements[0];
                }*/
                // alert(tab.children[0].getAttribute('aria-controls'));
                $A.util.addClass(tab, 'slds-active');
                $A.util.addClass(component.find(tab.children[0].getAttribute('aria-controls')), 'slds-show');
                $A.util.removeClass(component.find(tab.children[0].getAttribute('aria-controls')), 'slds-hide');
            }
            else{
                //component.set("v.showMessage", true);
            }
        } 
        
        
    },
    nextButtonMethod: function(component, event, helper) {
        var target = event.getSource();  
        var buttonId = target.getLocalId();
        
        var ques ;
        var quesNum = 0;
        if(buttonId == "nextButton"){
            ques =  component.get("v.QuestionWrapper");	
            quesNum = component.get("v.QuestionWrappermNumber");
            $A.util.removeClass(component.find("previousButton"), 'slds-show');
            $A.util.removeClass(component.find("previousButton"), 'slds-hide');
            $A.util.addClass(component.find("previousButton"), 'slds-show');
            var PaginationNumber =  component.get("v.PaginationNumber");
            component.set("v.PaginationNumber",PaginationNumber + 1);
        }
        else if(buttonId == "nextButton2"){
            ques = component.get("v.QuestionWrapper2");
            quesNum = component.get("v.QuestionWrappermNumber2");
            $A.util.removeClass(component.find("previousButton2"), 'slds-show');
            $A.util.removeClass(component.find("previousButton2"), 'slds-hide');
            $A.util.addClass(component.find("previousButton2"), 'slds-show');
            var PaginationNumber2 =  component.get("v.PaginationNumber2");
            component.set("v.PaginationNumber2",PaginationNumber2 + 1);
        }
            else  if(buttonId == "nextButton3"){
                ques = component.get("v.QuestionWrapper3");
                quesNum = component.get("v.QuestionWrappermNumber3");
                $A.util.removeClass(component.find("previousButton3"), 'slds-show');
                $A.util.removeClass(component.find("previousButton3"), 'slds-hide');
                $A.util.addClass(component.find("previousButton3"), 'slds-show');
                var  PaginationNumber3 =  component.get("v.PaginationNumber3");
                component.set("v.PaginationNumber3",PaginationNumber3 + 1);
            }
        var maxquesNum = quesNum + 5;
        var minquesNum = quesNum - 5;
        for(var idx = quesNum; idx < maxquesNum; idx++)
        {
            if(ques != null && ques.length > 0 && ques.length > idx){
                ques[idx].paginationFlage = 'true';
                quesNum = quesNum +1;
            }
            
            ques[minquesNum].paginationFlage = 'false';
            minquesNum = minquesNum + 1;
            
        }
        
        if(buttonId == "nextButton"){
            component.set("v.QuestionWrapper",ques);	
            component.set("v.QuestionWrappermNumber",quesNum);
            if(ques.length == quesNum){
                component.set("v.QuestionWrapperPagination",true);
                
            }
            
        }
        else if(buttonId == "nextButton2"){
            component.set("v.QuestionWrapper2",ques);
            component.set("v.QuestionWrappermNumber2",quesNum);
            if(ques.length == quesNum){
                component.set("v.QuestionWrapperPagination2",true);
                
            }
        }
            else  if(buttonId == "nextButton3"){
                component.set("v.QuestionWrapper3",ques);
                component.set("v.QuestionWrappermNumber3",quesNum);
                if(ques.length == quesNum){
                    component.set("v.QuestionWrapperPagination3",true);
                    
                }
            }
    },
    previousButtonMethod: function(component, event, helper) {
        var target = event.getSource();  
        var buttonId = target.getLocalId();
        //alert(buttonId);
        var ques ;
        var quesNum = 0;
        if(buttonId == "previousButton"){
            ques =  component.get("v.QuestionWrapper");	
            quesNum = component.get("v.QuestionWrappermNumber");
            component.set("v.QuestionWrapperPagination",false);
            var PaginationNumber =  component.get("v.PaginationNumber");
            component.set("v.PaginationNumber",PaginationNumber - 1);
            
            
        }
        else if(buttonId == "previousButton2"){
            ques = component.get("v.QuestionWrapper2");
            quesNum = component.get("v.QuestionWrappermNumber2");
            component.set("v.QuestionWrapperPagination2",false);
            var PaginationNumber2 =  component.get("v.PaginationNumber2");
            component.set("v.PaginationNumber2",PaginationNumber2 - 1);
        }
            else  if(buttonId == "previousButton3"){
                ques = component.get("v.QuestionWrapper3");
                quesNum = component.get("v.QuestionWrappermNumber3");
                component.set("v.QuestionWrapperPagination3",false);
                var PaginationNumber3 =  component.get("v.PaginationNumber3");
                component.set("v.PaginationNumber3",PaginationNumber3 - 1);
            }
        var maxquesNum = 0;
        var minquesNum = 0;
        if(quesNum%5 != 0){
            maxquesNum = (Math.floor(quesNum/5))*5 ;
            minquesNum = (Math.floor(quesNum/5))*5 - 5;
        }
        else{
            maxquesNum = quesNum - 5;
            minquesNum = quesNum - (5*2);
        }
        
        for(var idx = minquesNum; idx < maxquesNum; idx++)
        {  //alert('id'+idx);
            ques[idx].paginationFlage = 'true';
            if( quesNum >maxquesNum ){
                // alert('in false'+ quesNum);
                quesNum = quesNum - 1;
                ques[quesNum].paginationFlage = 'false';
            }
        }
        //  alert(quesNum);
        if(buttonId == "previousButton"){
            // alert(buttonId);
            component.set("v.QuestionWrapper",ques);	
            component.set("v.QuestionWrappermNumber",quesNum);
            if(minquesNum == 0){
                $A.util.removeClass(component.find(buttonId), 'slds-show');
                $A.util.addClass(component.find(buttonId), 'slds-hide');
            }
            if(ques.length > quesNum){
                //  alert('in if');
                $A.util.removeClass(component.find("nextButton"), 'slds-hide');
                $A.util.addClass(component.find("nextButton"), 'slds-show');
            }
        }
        else if(buttonId == "previousButton2"){
            component.set("v.QuestionWrapper2",ques);
            component.set("v.QuestionWrappermNumber2",quesNum);
            if(minquesNum == 0){
                $A.util.removeClass(component.find(buttonId), 'slds-show');
                $A.util.addClass(component.find(buttonId), 'slds-hide');
            }
            if(ques.length > quesNum){
                //  alert('in if');
                $A.util.removeClass(component.find("nextButton2"), 'slds-hide');
                $A.util.addClass(component.find("nextButton2"), 'slds-show');
            }
        }
            else  if(buttonId == "previousButton3"){
                component.set("v.QuestionWrapper3",ques);
                component.set("v.QuestionWrappermNumber3",quesNum);
                if(minquesNum == 0){
                    $A.util.removeClass(component.find(buttonId), 'slds-show');
                    $A.util.addClass(component.find(buttonId), 'slds-hide');
                }
                if(ques.length > quesNum){
                    //  alert('in if');
                    $A.util.removeClass(component.find("nextButton3"), 'slds-hide');
                    $A.util.addClass(component.find("nextButton3"), 'slds-show');
                }
            }
    }/*,
    modelOpenNew : function(component, event, helper) {
        $A.util.addClass(component.find("modalContent"), 'openSecondPop-up');
    },
    bringSecPop : function(component, event, helper) {
        console.log('hi 439');
        component.set("v.bringSecPopAttr",true);
        $A.util.addClass(component.find("modalContent"), 'showC2Btn');
    }*/
    
    ,
    bvpopupshw : function(component, event, helper) {
        var ProductRegtest;
        ProductRegtest= component.get("v.ProductRegTestRec");
        var productTestId = component.get("v.testId"); 
        var ptrEmail =  [];
        ptrEmail = ProductRegtest[0].Email__c;
        
        var name   = ptrEmail.substring(0, ptrEmail.lastIndexOf("@"));
        var domain = ptrEmail.substring(ptrEmail.lastIndexOf("@") +1);
        var ptrBVEmail = name+'%40'+domain;
        
        
        var length = $BV.ui('rr', 'submit_review', {
            productId: ((ProductRegtest[0].Product_Assigned__c)!=""&& (ProductRegtest[0].Product_Assigned__c)!=undefined&& (ProductRegtest[0].Product_Assigned__c)!=null?
                        (ProductRegtest[0].Product_Assigned__c).replace("/", "_"):
                        (ProductRegtest[0].Product_ID__c).replace("/", "_")),//Producttest.Product__r.Id, // product CTN //"S5370/81"
            campaignId: (ProductRegtest[0].Campain_Assigned__c).replace("/", "_") //Producttest.Campaign_ID__c, // bvcampaignid from the URL //"PTP_PT00001648_S5370_81_2020-01-10"
        }).length;
        
        
        
        var urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : '';
        var newurl = window.location.protocol + "//" + window.location.host + window.location.pathname + 
            '?bvinjecteddata=%7B%22IncentivizedReview%22%3A%22True%22%2C%22hostedauthentication\_authenticationemail%22%3A%22'+ptrBVEmail+'%22%7D&language='+language+'&locale='+locale;	
        
        window.history.pushState({path:newurl},'',newurl);
        
        if(length !== 0){
            var action = component.get("c.updatePhilipsReview");
            action.setParams({ProductTestId : productTestId});
            
            action.setCallback(this, function(response){
                var state = response.getState(); 
                if(state === "SUCCESS"){
                    
                }
                else if (state === "INCOMPLETE") {
                }            
                    else if (state === "ERROR") {
                        var errors = response.getError();
                        if (errors) {
                            if (errors[0] && errors[0].message) {
                                console.log("Error message: " + 
                                            errors[0].message);
                            }
                        } else {
                            console.log("Unknown error");
                        }
                    }
            });
            $A.enqueueAction(action);
        }  
    },
    openReviewMobPop: function(component, event, helper) {
        $A.util.addClass(component.find("reviewGuideId"), 'open');
    },
    closeReviewMobPop: function(component, event, helper) {
        $A.util.removeClass(component.find("reviewGuideId"), 'open');  
    },
    openTestDetailComponent : function(component, event, helper) {
        
        var testid = event.target.getAttribute('data-testid');
        //Added below to track see more button per test
        var testname = event.target.getAttribute('data-testname').replace(/ /g,"_");
        console.log(testname);
        var PageName = component.get("v.PageName");
        //document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
        document.querySelector("[name='PHILIPS.METRICS.PAGENAME']").remove(); 
        var OmintureMetaPageName = document.createElement('meta');  
        OmintureMetaPageName.name ="PHILIPS.METRICS.PAGENAME" ;
        OmintureMetaPageName.content = PageName;
        document.getElementsByTagName('head')[0].appendChild(OmintureMetaPageName);
        
        philips.analytics.trackConversion({
            name: "interaction",
            description: "button:see_more" + ":" + PageName + ":" + testname,
            pagename: PageName
        });
        //console.log('pagename---101-->'+pagename);
        //ends here
        var appEvent = $A.get("e.c:B2C_PTP_TestDetailClickEvent");
        appEvent.setParams({            
            "productTestId" : testid,
            "compid": "c:B2C_PTP_TestDetail"
        }).fire();
    }
    
})