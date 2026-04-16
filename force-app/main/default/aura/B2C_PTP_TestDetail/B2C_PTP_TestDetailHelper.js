({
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
    },
    getAuthURL: function(component, event,helper,locale) {
    
        var action = component.get("c.getLoginOrRegisterURL");    
       action.setParams({'locale':locale});
        action.setCallback(component, function(response) {
         var state = response.getState();
            if (state === "SUCCESS") {
                var authURL = response.getReturnValue();                
            
             // component.set("v.url","https://b2csit-philips1.cs105.force.com/producttesterprogram/services/auth/sso/Akamai_IDP");
           if(authURL != null){
                component.set("v.Regurl",authURL.regUrl);
                component.set("v.url",authURL.loginUrl);
                component.set("v.oldLogin",authURL.oldLogin);  
                }
              // helper.checkCookie(authURL.cooki);

            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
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
    },
    retrieveProductTest : function(component, event, helper) {
        var strUrl = location.search;
        var strmode;
        var strUrlArray = strUrl.split('?');
        strUrl = strUrlArray[1];
        strUrlArray = strUrl.split('&');
        var productTestId,productTestNumber, testId;
        for (var i = 0; i < strUrlArray.length; i++){            
            var newstrArray = strUrlArray[i].split('=');
            if(newstrArray[0] == "testid"){
                productTestId = newstrArray[1];
            } 
            
            if(newstrArray[0] == "mode"){
                strmode = newstrArray[1];
                component.set("v.previewMode", strmode); 
                //console.log('mode:'+strmode);
            } 
        } 
        testId = component.get("v.testId");
        productTestNumber = component.get("v.testnumber");
        if(productTestId == null){
            if(testId != null)
            {
                productTestId = testId;
            }
            else
            {
                productTestId = productTestNumber;
            }
            
        }        
        var action = component.get("c.getSelectedPTRecord");
        action.setParams({ productTestRecId : productTestId
                         });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {                
                component.set("v.ProductTestRec", response.getReturnValue());
                var productTest = response.getReturnValue();
                productIndex = component.get("v.parentCarousalIndex");
                console.log('productIndex'+productIndex);
                var productCount = 0;
                if(productTest.Product_Name__c != null)
                    productCount = productCount +1;
                if(productTest.Product_Name_1__c != null)
                    productCount = productCount +1;
                if(productTest.Product_Name_2__c != null)
                    productCount = productCount +1;
                if(productTest.Product_Name_3__c != null)
                    productCount = productCount +1;
                if(productTest.Product_Name_4__c != null)
                    productCount = productCount +1;
                
                console.log('productCount'+productCount);
                component.set("v.noOfProducts",productCount);
                console.log('productCount'+component.get("v.noOfProducts"));
                if(productIndex == 1)
                {
                    component.set("v.productName", productTest.Product_Name__c);
                    component.set("v.productDetailURL", productTest.Product_Detail_Page__c);
                    component.set("v.productDescription", productTest.Product_Description__c);
                   /* if(productTest.Unknwon_PDLM_Product_CTN__c != null)
                    {
                        component.set("v.productCTN", productTest.Unknwon_PDLM_Product_CTN__c);
                    }
                    else if(productTest.Product__r.Name != null)
                    {
                        component.set("v.productCTN", productTest.Product__r.Name);   
                    }
                    else
                    {
                        component.set("v.productCTN", 'abc');
                    }
                    console.log('CTN '+component.get("v.productCTN"));  */
                }    
                /*if (productTest.Locale__r.Name === "nl_NL" ||productTest.Locale__r.Name === "nl_BE"||productTest.Locale__r.Name === "fr_BE"){
                    component.set("v.isBNLEnabled", true);
                }else{
                    component.set("v.isBNLEnabled", false);
                }*/
                console.log('PAgeName------1->'+component.get("v.PageName"));
                $A.createComponent(
                    "c:B2C_PTP_BreadCrumbComponent",
                    {
                        "pageName" : "TestDetailPage",
                        "productTestName" :productTest.Name
                    },
                    function(breadCrumb){
                        if (component.isValid()) {
                            var myPage = component.find("breadCrumbDiv");
                            myPage.set("v.body", breadCrumb);
                        }
                    }
                );
                console.log('PAgeName------2->'+component.get("v.PageName"));
            }            
            else if (state === "INCOMPLETE") {
                // do something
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
    },
    helperFile : function(component, event, helper) {
        console.log("-----Helper File-----");
        var overlayCarouseId = component.find("overlayCarouseId");
        $A.util.removeClass(overlayCarouseId,'slds-hidden');
        
        var productTestId,productTestNumber,testId,productctn;
        testId = component.get("v.testId");
        productTestNumber = component.get("v.testnumber");
        if(component.get("v.productCTN") == undefined)
        {
            productctn='1';
        }
        else
        {
            productctn=component.get("v.productCTN");
        }
        if(productTestId == null){
            if(testId != null)
            {
                productTestId = testId;
            }
            else
            {
                productTestId = productTestNumber;
            }
            
        }   
        var action = component.get("c.getProductTestFile");
        action.setParams({"prodTestID": productTestId,
                          "prdtCTN": productctn});
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('state'+state); 
            if(state === "SUCCESS") {
                component.set("v.wrapperRecord", response.getReturnValue());
                console.log(response.getReturnValue());
                component.set("v.fileCount", component.get("v.wrapperRecord").length);
                console.log("file count"+component.get("v.fileCount"));
                //this.testCarousel(component, event, helper);
                
                component.set('v.translateValue',"transform:translateX(0%);"); // To reset the inner Carousal
                component.set('v.actIndiValue',0); // To reset the inner Carousal
                $A.util.addClass(overlayCarouseId,'slds-hidden');
                
            } else {
                console.log('state'+state+response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    },
    indicatorClick : function(component, event,helper){
        var childPosId, childPos, styleValue, indicatorCount, i;
        indicatorCount=component.get("v.fileCount"); /* total count child item in UL indicator Item */
        childPosId=event.target.id;
        childPos=(childPosId).match(/\d+/g);
        component.set('v.actIndiValue',childPos);
        childPos= childPos * (-100);
        styleValue= "transform:translateX(" + childPos  + "%);";
        component.set('v.translateValue',styleValue);
        for(i=0;i<indicatorCount;i++)
        {
            document.getElementById((childPosId.substring(0, 12))+i).className='slds-carousel__indicator-action';
        }
        document.getElementById(childPosId).className = 'slds-carousel__indicator-action slds-is-active';
    },
    
    navigatRightClick : function(component, event,helper){
        var i, moveRtVal, translateValue, indicatorMAX;
        moveRtVal=parseInt(component.get("v.actIndiValue"));
        indicatorMAX=component.get("v.fileCount"); /* total count child item in UL indicator Item */
        if(moveRtVal==0)
        {
            //do nothing, upgradation will be setting dissable class on arrow
        }
        else
        {
            moveRtVal=moveRtVal-1;
            translateValue=moveRtVal*(-100);
            var moveRtStyleValue= "transform:translateX(" + translateValue  + "%);";
        }
        component.set('v.translateValue',moveRtStyleValue);
        component.set('v.actIndiValue',moveRtVal);
        for(i=0;i<indicatorMAX;i++)
        {
            document.getElementById("indicatorId-" + i).className='slds-carousel__indicator-action';
        }
        document.getElementById("indicatorId-" + moveRtVal).className = 'slds-carousel__indicator-action slds-is-active';
    },
    navigatLeftClick : function(component, event,helper){
        var i, moveRtVal, translateValue, indicatorMAX;
        moveRtVal=parseInt(component.get("v.actIndiValue"));
        indicatorMAX=component.get("v.fileCount"); /* total count child item in UL indicator Item */
        if(moveRtVal < (indicatorMAX)-1)
        {
            moveRtVal=moveRtVal+1;
            translateValue=moveRtVal*(-100);
            var moveRtStyleValue= "transform:translateX(" + translateValue  + "%);";
        }
        else
        {
            //do nothing, upgradation will be setting dissable class on arrow
        }
        component.set('v.translateValue',moveRtStyleValue);
        component.set('v.actIndiValue',moveRtVal);
        for(i=0;i<indicatorMAX;i++)
        {
            document.getElementById("indicatorId-" + i).className='slds-carousel__indicator-action';
        }
        document.getElementById("indicatorId-" + moveRtVal).className = 'slds-carousel__indicator-action slds-is-active';
    },
    testCarousel : function(component, event, helper){
        //alert(component.get("v.fileCount"));
        if(parseInt(component.get("v.fileCount"))<=1){
            $A.util.addClass(component.find("carouselId"),'noCarouselCls');
        }else{
            $A.util.removeClass(component.find("carouselId"),'noCarouselCls');
        }
    },
    parentNavigatRightClick : function(component, event,helper){
        console.log("-----Right Click-----");
        var str = component.get("v.parentCarousalIndex");
        var str1=component.get("v.totalProduct");
        if(str < 5)
        {
            str = str + 1;
        }
        console.log('str 251'+str)
        var productTest = component.get("v.ProductTestRec");
        if(str == 2 && productTest.Product_Name_1__c == undefined)
			str=3;
        if(str == 3 && productTest.Product_Name_2__c == undefined)
            str=4;
        if(str == 4 && productTest.Product_Name_3__c == undefined)
            str=5;
        
        component.set("v.parentCarousalIndex",str);
        if(str == 2 && productTest.Product_Name_1__c != undefined)
        {
            component.set("v.productName", productTest.Product_Name_1__c);
            component.set("v.productDetailURL", productTest.Product_Detail_Page_1__c);
            component.set("v.productDescription", productTest.Product_Description_1__c);
            if(productTest.Unknwon_PDLM_Product_CTN__c != null)
            {
                component.set("v.productCTN", productTest.Unknwon_PDLM_Product_CTN_1__c);
            }
            else
            {
                component.set("v.productCTN", productTest.Product2__r.Name);   
            }
            console.log('CTN '+component.get("v.productCTN"));  
            str1=str1+1;
            component.set("v.totalProduct",str1);
        }  
        else if(str == 3 && productTest.Product_Name_2__c != undefined)
        {
            component.set("v.productName", productTest.Product_Name_2__c);
            component.set("v.productDetailURL", productTest.Product_Detail_Page_2__c);
            component.set("v.productDescription", productTest.Product_Description_2__c);
            if(productTest.Unknwon_PDLM_Product_CTN__c != null)
            {
                component.set("v.productCTN", productTest.Unknwon_PDLM_Product_CTN_2__c);
            }
            else
            {
                component.set("v.productCTN", productTest.Product3__r.Name);   
            }
            console.log('CTN '+component.get("v.productCTN"));  
            str1=str1+1;
            component.set("v.totalProduct",str1);
        }  
            else if(str == 4 && productTest.Product_Name_3__c != undefined)
            {
                console.log('285 helper '+productTest.Product_Name_3__c);
                component.set("v.productName", productTest.Product_Name_3__c);
                component.set("v.productDetailURL", productTest.Product_Detail_Page_3__c);
                component.set("v.productDescription", productTest.Product_Description_3__c);
                if(productTest.Unknwon_PDLM_Product_CTN__c != null)
                {
                    component.set("v.productCTN", productTest.Unknwon_PDLM_Product_CTN_3__c);
                }
                else
                {
                    component.set("v.productCTN", productTest.Product4__r.Name);   
                }
                console.log('CTN '+component.get("v.productCTN")); 
                str1=str1+1;
                    console.log('CTN '+str1);  
           		   component.set("v.totalProduct",str1);
            }
                else if(str == 5 && productTest.Product_Name_4__c != undefined)
                {
                    component.set("v.productName", productTest.Product_Name_4__c);
                    component.set("v.productDetailURL", productTest.Product_Detail_Page_4__c);
                    component.set("v.productDescription", productTest.Product_Description_4__c);
                    if(productTest.Unknwon_PDLM_Product_CTN__c != null)
                    {
                        component.set("v.productCTN", productTest.Unknwon_PDLM_Product_CTN_4__c);
                    }
                    else
                    {
                        component.set("v.productCTN", productTest.Product5__r.Name);   
                    }
                    console.log('CTN '+component.get("v.productCTN"));  
                    str1=str1+1;
                    console.log('CTN '+str1);  
           		   component.set("v.totalProduct",str1);
                }
        var productcount = component.get("v.noOfProducts");
        var productcount1 = component.get("v.totalProduct");
        if(productcount1 == productcount)
            component.set("v.islastProduct",true);
        //this.retrieveProductTest(component, event,helper);
        this.helperFile(component, event,helper);  
        // component.set('v.translateValue',"transform:translateX(0%);"); // To reset the inner Carousal
        // component.set('v.actIndiValue',0); // To reset the inner Carousal
    },
    parentNavigatLeftClick : function(component, event,helper){
        console.log("-----Left Click-----");
        var str = component.get("v.parentCarousalIndex");
        var str1=component.get("v.totalProduct");
        console.log('str'+str);
        if(str > 1)
        {
            str = str - 1;
        }
        var productTest = component.get("v.ProductTestRec");
        if(str == 4 && productTest.Product_Name_3__c == undefined)
			str=3;
        if(str == 3 && productTest.Product_Name_2__c == undefined)
            str=2;
        if(str == 2 && productTest.Product_Name_1__c == undefined)
            str=1;
        
       
        component.set("v.parentCarousalIndex",str);
        if(str == 1)
        {
            component.set("v.productName", productTest.Product_Name__c);
            component.set("v.productDetailURL", productTest.Product_Detail_Page__c);
            component.set("v.productDescription", productTest.Product_Description__c);
            if(productTest.Unknwon_PDLM_Product_CTN__c != null)
            {
                component.set("v.productCTN", productTest.Unknwon_PDLM_Product_CTN__c);
            }
            else
            {
                component.set("v.productCTN", productTest.Product__r.Name);   
            }
            console.log('CTN '+component.get("v.productCTN"));  
            str1=str1-1;
            component.set("v.totalProduct",str1);
        }
        else if(str == 2)
        {
            component.set("v.productName", productTest.Product_Name_1__c);
            component.set("v.productDetailURL", productTest.Product_Detail_Page_1__c);
            component.set("v.productDescription", productTest.Product_Description_1__c);
            if(productTest.Unknwon_PDLM_Product_CTN__c != null)
            {
                component.set("v.productCTN", productTest.Unknwon_PDLM_Product_CTN_1__c);
            }
            else
            {
                component.set("v.productCTN", productTest.Product2__r.Name);   
            }
            console.log('CTN '+component.get("v.productCTN"));  
            str1=str1-1;
            component.set("v.totalProduct",str1);
        }  
            else if(str == 3)
            {
                component.set("v.productName", productTest.Product_Name_2__c);
                component.set("v.productDetailURL", productTest.Product_Detail_Page_2__c);
                component.set("v.productDescription", productTest.Product_Description_2__c);
                if(productTest.Unknwon_PDLM_Product_CTN__c != null)
                {
                    component.set("v.productCTN", productTest.Unknwon_PDLM_Product_CTN_2__c);
                }
                else
                {
                    component.set("v.productCTN", productTest.Product3__r.Name);   
                }
                console.log('CTN '+component.get("v.productCTN"));  
                str1=str1-1;
            component.set("v.totalProduct",str1);
            }  
                else if(str == 4)
                {
                    component.set("v.productName", productTest.Product_Name_3__c);
                    component.set("v.productDetailURL", productTest.Product_Detail_Page_3__c);
                    component.set("v.productDescription", productTest.Product_Description_3__c);
                    if(productTest.Unknwon_PDLM_Product_CTN__c != null)
                    {
                        component.set("v.productCTN", productTest.Unknwon_PDLM_Product_CTN_3__c);
                    }
                    else
                    {
                        component.set("v.productCTN", productTest.Product4__r.Name);   
                    }
                    console.log('CTN '+component.get("v.productCTN"));  
                    str1=str1-1;
            component.set("v.totalProduct",str1);
                }  
        var productcount = component.get("v.noOfProducts");
        var productcount1 = component.get("v.totalProduct");
        if(productcount1 != productcount)
            component.set("v.islastProduct",false);
        //this.retrieveProductTest(component, event,helper);
        this.helperFile(component, event,helper);   //for inner caraousal
        
        // component.set('v.translateValue',"transform:translateX(0%);"); // To reset the inner Carousal
        // component.set('v.actIndiValue',0); // To reset the inner Carousal
        
    },
})