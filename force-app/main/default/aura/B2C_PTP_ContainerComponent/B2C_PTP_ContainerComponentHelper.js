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
    AccountEditUrl: function(component, event,strlocale)
    { console.log('Line-19'+strlocale);
     localStorage.setItem("setbacklocale",strlocale);
     if(strlocale=='ru_RU')
         /*  {  
          component.set("v.AccEditUrl",$A.get("$Label.c.B2C_PTP_AccountEditURLRussia")+'?client_id='+$A.get("$Label.c.B2C_PTP_UDI_ClientIDRussia")+'&redirect_uri='+$A.get("$Label.c.B2C_PTP_PostSession_LogoutUrl")+'&ui_locales='+strlocale.replace("_", "-"));  
          
                              } */
     {  
         component.set("v.AccEditUrl",$A.get("$Label.c.B2C_PTP_AccountEditURLRussia")+'?client_id='+$A.get("$Label.c.B2C_PTP_UDI_ClientIDRussia")+'&redirect_uri='+$A.get("$Label.c.B2C_PTP_PostSession_LogoutUrl")+'&ui_locales='+strlocale.replace("_", "-"));  
     } 
     else       
     {
         component.set("v.AccEditUrl",$A.get("$Label.c.B2C_PTP_AccountEditURL")+'?client_id='+$A.get("$Label.c.B2C_PTP_UDI_ClientID")+'&redirect_uri='+$A.get("$Label.c.B2C_PTP_PostSession_LogoutUrl")+'&ui_locales='+strlocale.replace("_", "-"));  
     }
    },
   LogoutUrl: function(component, event,strlocale)
    {   
        console.log('Locale tesr '+strlocale);
        if(strlocale=='ru_RU')
        {
            component.set("v.LogoutSSUrl",$A.get("$Label.c.B2C_PTP_UDI_LogoutUrlRussia")+'?client_id='+$A.get("$Label.c.B2C_PTP_UDI_ClientIDRussia")+'&post_logout_redirect_uri='+$A.get("$Label.c.B2B2C_Post_LogoutUrl"));  
            console.log('Log aut ru'+component.get("v.LogoutSSUrl"));
        }
        else
        {
            component.set("v.LogoutSSUrl",$A.get("$Label.c.B2C_PTP_UDI_LogoutUrl")+'?client_id='+$A.get("$Label.c.B2C_PTP_UDI_ClientID")+'&post_logout_redirect_uri='+$A.get("$Label.c.B2B2C_Post_LogoutUrl"));  
            console.log('Log aut'+component.get("v.LogoutSSUrl"));
        }
    },
    loadNewComponent: function(component, event, params ) {
        component.set("v.activeComp",params.compId);
        //added by Raju. this is for title update;
        //alert("paramsCompId: " + params.compId);
        var titleVal =$A.get("$Label.c.B2C_PTP_Philips_Product_Tester") + " - " ;
        switch (params.compId) {              
            case "c:B2C_PTP_HomeComponent":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_Home");
                break;
            case "c:B2C_PTP_HowItWorksComponent":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_Howitworks");
                break;
            case "c:B2C_PTP_ProductOverview_Middle":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_Tests");
                break;
            case "c:B2C_PTP_TestArchiveComponent":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_Full_tests_archive");
                break;
            case "c:B2C_PTP_MyTests_Component":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_MyTests");
                break;
            case "c:B2C_PTP_MyTestsMiddle_Component":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_MyTests");
                break;
            case "c:B2C_PTP_ContactSupport":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_Contact");
                break;
            case "c:B2C_PTP_FAQPage":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_FAQ");
                break;
            case "c:B2C_PTP_LoginForm":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_Login");
                break;
            case "c:B2C_PTP_UserRegistration":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_Register");
                break;
            case "c:B2C_PTP_TestDetail":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_Test_Detail");
                break;
            case "c:B2C_PTP_ProductReviewStage":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_MyTests");
                break;
            case "c:B2C_PTP_Status_Component":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_MyTests");
                break;
            case "c:B2C_PTP_ProductTestCompleteStage":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_MyTests");
                break;
            case "c:B2C_PTP_ProductTestReviews":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_Test_Archive");
                break;
            case "c:B2C_PTP_UserProfile":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_User_Profile");
                break;
            case "c:B2C_PTP_EnlistComponent":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_Enlistment");
                break;
            case "c:B2C_PTP_CountrySelector":
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_SelectCountry");
                break;
           default:
                document.title= titleVal + $A.get("$Label.c.B2C_PTP_Home");
        }
        
        params.dummyUserName = component.get("v.LoggedInUserName");
       
        //console.log('Params:'+JSON.stringify(params));
        $A.createComponent(
            params.compId,
            params,
            function(newCmp,status, errorMessage) {
                //Add the new button to the body array
                
                if (component.isValid()) {
                    //var waitingPanel = component.find("waitingPanel");
                    //$A.util.addClass(waitingPanel, "toggle1");                                      
                    var myPage = component.find("main1");
                    myPage.set("v.body", newCmp);
                    var toggleMenu = component.find("mainMenu");
                    $A.util.removeClass(toggleMenu, "menu-open");
                    
                    var toggleMenu1 = component.find("headerId");
                    $A.util.removeClass(toggleMenu1, "toggle");
                    
                    var toggleMenu2 = component.find("footerId");
                    $A.util.removeClass(toggleMenu2, "toggle");
                }
                // alert(errorMessage);
                //alert(status);
                
            }
        );
    }, 
    retrieveFooterURL: function(component, LocID, helper , callback) {
        component.set("v.locale",LocID);
        //    console.log("nitesh"+ component.get("v.locale"));
        var action = component.get("c.getLocaleGen");
        action.setParams({
            "LocID": LocID
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var Locale = response.getReturnValue();
                component.set("v.generalterms", Locale);
                var localevalue = component.get("v.generalterms.Cookie_Enabled__c");
                //console.log('locale val-->'+localevalue);
                //helper.pCookieBar(component, event, helper, localevalue); //US741577
            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    location: function(component, event, geoDetails) {
        var countryCode = geoDetails.countryCode.toUpperCase();
        var action = component.get("c.getLocaleWrapperInfo");
        action.setParams({ strCountryCode: countryCode });
        action.setCallback(component, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var productTestJSON = response.getReturnValue();
                
                if (productTestJSON.length > 0) {
                    window.location.replace(productTestJSON);
                }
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
        //work around: trigger locale callback
        $A.get('e.force:refreshView').fire();
    },
    setLocale: function(component, event, helper) {
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState === 4) {
                var geoDetails = JSON.parse(xhr.responseText);
                
                
                if (geoDetails.countryCode) {
                    helper.location(component, event, geoDetails);
                } else {
                    geoDetails['countryCode'] = 'us';
                    geoDetails['languageCode'] = 'en';
                    helper.location(component, event, geoDetails);
                }
            }
        };        
        xhr.open('GET', 'https://www.philips.com/location.json', true); 
        xhr.send(null);
    },
    
    retrieveUserDetails: function(component, event, helper) {
        var action = component.get("c.getLoggedinUser");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.LoggedInUser", response.getReturnValue()); 
                //console.log('Logged in User Nishant '+JSON.stringify(response.getReturnValue()));
                
                var loggedInUser=response.getReturnValue();
                if(loggedInUser != null && component.get("v.oldLogin")==false)
                    helper.getUDIUserInfo(component, event, helper);
                
                helper.handleLoad(component, event, helper);
                
                if (component.get("v.oldLogin")==true)
                    helper.accountEnrichment(component, event, helper); 
                helper.NewMethod(component, event, helper);
                
            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    accountEnrichment: function(component, event, helper) {                       
        var loggedInUser = component.get("v.LoggedInUser");
        var loggedInUserType = component.get("v.LoggedInUser.UserType"); 
        var locale = component.get("v.loc");                              
        var userUUID;                 
        if(loggedInUser != null && loggedInUserType == 'CspLitePortal'){
            userUUID = loggedInUser.FederationIdentifier;
        }
        if(userUUID != null && userUUID != '' && userUUID != 'undefined'){ 
            var action = component.get("c.getJanrainAccountDetails");
            action.setParams({ strUUID: userUUID ,
                              strLocale: locale });
            action.setCallback(component, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var response = response.getReturnValue();  
                    //console.log(JSON.stringify(response));           
                    //alert('locale accountEnrichment ');                 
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
        }               
    },
    
    handleLoad : function(component, event, helper) { 
        
        var params = { compId: "c:B2C_PTP_HomeComponent" },
            urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : '',
            mode = (urlParams.mode) ? urlParams.mode : '',
            cu = urlParams.cu,
            page,id;
        var loggedInUser = component.get("v.LoggedInUser");
        // console.log('language 25-->'+locale);
        // console.log('user 26-->'+JSON.stringify(loggedInUser));
        if((locale == '' || language== '') && loggedInUser.UserType != 'CspLitePortal')
        {
            // alert('Inside Locale');
            if(sessionStorage.getItem("enlistLoginWrapObj")==='' || sessionStorage.getItem("enlistLoginWrapObj")===null)
                window.location.replace('https://www.philips.com/producttester');
        }
        if(cu != undefined)
        {
            var testNumber = cu.substring(0,8);
        }
        if (urlParams.page) {
            page = urlParams.page;
        } else if (urlParams.testid) {
            page = 'detailPage';
        } else if(urlParams.verification_code) {
            page = "verificationPage";
        } else if(urlParams.OrgID && urlParams.mode && urlParams.testid) {
            page = "detailPageAgain";
        } else if(urlParams.OrgID && !(urlParams.mode) && urlParams.testid) {
            page = "invalidPage";
        } else if (urlParams.testid || urlParams.testNumber) {
            page = urlParams.pagename;
        } else if ((urlParams.id && urlParams.page == 'reviewPage')||(sessionStorage.getItem("page")!=null && sessionStorage.getItem("id")!=null&& sessionStorage.getItem("page")== 'reviewPage')) {
            page = 'reviewPage';
            }else if ((urlParams.id && urlParams.page == 'prdTestPage')||(sessionStorage.getItem("page")!=null && sessionStorage.getItem("id")!=null&& sessionStorage.getItem("page")== 'prdTestPage')) {
            page = 'prdTestPage';
        }else if (urlParams.Enlist) {
            page = 'enlistPage';
        }else if (urlParams.action) {
            page = 'invitationResponce';
        }else if (urlParams.pagename == 'howitworks') {
            page = urlParams.pagename;    
        }else if (urlParams.pagename == 'contact') {
            page = urlParams.pagename;    
        } else if (urlParams.pagename == 'userRegistration') {
            page = urlParams.pagename;    
        } else if (urlParams.pagename == 'testarchive') {
            page = urlParams.pagename;    
        }else if (urlParams.pagename == 'tests') {
            page = urlParams.pagename;    
        }else if (urlParams.pagename == 'faq') {
            page = urlParams.pagename;    
        }
            else if(sessionStorage.getItem("page")!=null && sessionStorage.getItem("prodTestId")!=null&& sessionStorage.getItem("page")=='EnlistPage')
            {
                page ="Enlistnew"
            }
                else if(sessionStorage.getItem("page")!=null && sessionStorage.getItem("prodTestnumber")!=null&& sessionStorage.getItem("page")=='PrivateInvite')
                {
                    page ="Enlistnew"
                }
                    else {
                        page= "home";
                    }
        
        //console.log('page 354'+page);
        if(language == 'cy')
        {
            //component.set("v.lang", 'cy');
            component.set("v.lang", 'en_US');
        }
        else
        {
            component.set("v.lang", language);        
        }        
        component.set("v.loc", locale);
        // console.log('page' + page);
        
        
        var loggedInUser = component.get("v.LoggedInUser");
        //alert('locale handleLoad loggedInUser '+loggedInUser.UserType);
        
        if (!locale || !language ) {
            //alert(loggedInUser.UserType);
            if(loggedInUser.UserType != 'CspLitePortal' && component.get("v.LoggedInUserName") === undefined){
                //alert('1');
                helper.setLocale(component, event, helper);
            }
            else if(loggedInUser.UserType != 'CspLitePortal' && component.get("v.LoggedInUserName") !== undefined){
                //alert('2');
                console.log('loginForEnlistWrapObj',component.get("v.loginForEnlistWrapObj"));
                var action = component.get("c.getUserAccountURL");
                var loggedinuseremail = component.get("v.loginForEnlistWrapObj.strEmailId");
                //var loggedinuseruuid = component.get("v.loginForEnlistWrapObj.strUUID");
                action.setParams({ "userEmailId": loggedinuseremail});
                action.setCallback(component, function(response) {
                    var state = response.getState();
                    //alert(response.getReturnValue());
                    if (state === "SUCCESS") {
                        var strLocale = response.getReturnValue(); 
                        helper.userCommunityGuestURL(component, event,strLocale);                      
                    }
                });
                $A.enqueueAction(action);
            }
                else{
                        //alert('3');
                        helper.userCommunityURL(component, event);
                }            
        } else {
            switch (page) {  
                    
                case "verificationPage":
                    params.compId = "c:B2C_PTP_EmailVerified";
                    break;
                case "tests":
                    params.compId="c:B2C_PTP_ProductOverview_Middle";
                    break;
                case "detailPage":
                    if(mode == 'Preview'){
                        params.compId = "c:"+urlParams.pageNameVF;
                    }
                    else{
                        params.compId = "c:B2C_PTP_TestDetail";
                    }
                    params.testId = urlParams.testid
                    break;    
                case "detailPageAgain":
                    if(mode == 'Preview'){
                        params.compId = "c:"+urlParams.pageNameVF;
                    }
                    else{
                        params.compId = "c:B2C_PTP_TestDetail";
                    }                   // params.compId = "c:"+urlParams.pageNameVF;
                    params.testId = urlParams.testid
                    params.testnumber = urlParams.testnumber
                    break;
                case "invitationResponce":
                    if(loggedInUser.UserType != 'CspLitePortal'){
                        if(component.get("v.oldLogin"))
                            params.compId = "c:B2C_PTP_LoginForm";
                        else{
                            sessionStorage.setItem("page","PrivateInvite");
                            sessionStorage.setItem("prodTestnumber", urlParams.cu.split("_")[0]);
                            window.location.replace(component.get("v.url")); 
                        }
                    }
                    else {
                        params.compId = "c:B2C_PTP_EnlistComponent";   
                        params.testnumber = testNumber
                    }
                    break;     
                case "invalidPage":
                    params.compId = "c:B2C_PTP_404PageNotFoundMiddle";                    
                    break;
                case "testdetail":
                    params.compId = "c:B2C_PTP_TestDetail";
                    params.testId = urlParams.testid 
                    params.testnumber = urlParams.testnumber
                    break;
                case "howitworks":
                    params.compId = "c:B2C_PTP_HowItWorksComponent";
                    break; 
                case "contact":
                    params.compId = "c:B2C_PTP_ContactSupport";                    
                    break;
                case "faq":
                    params.compId = "c:B2C_PTP_FAQPage";                    
                    break;    
                case "testarchive":
                    params.compId = "c:B2C_PTP_ProductTestReviews";
                    params.testnumber = urlParams.testnumber
                    params.BVJSName = 'BVJS_'+locale;
                    params.ProdCTN =  urlParams.testCTN   
                    break;    
                case "userRegistration":
                    if(component.get("v.oldLogin"))
                        params.compId = "c:B2C_PTP_UserRegistration";   
                    else
                        window.location.replace(component.get("v.Regurl"));
                    break;   
                case "forgotPwdPage":
                    params.compId="c:B2C_PTP_ConfirmPassword";
                    break;
                case "Enlist":
                    params.compId = "c:B2C_PTP_EnlistComponent";
                    params.testId = urlParams.id;
                    params.userObj= component.get("v.LoggedInUser")
                    break;
                case "Enlistnew":
                    
                    if(sessionStorage.getItem("enlistLoginWrapObj")!=''&&sessionStorage.getItem("enlistLoginWrapObj")!=null)
                    {  
                        //helper.decrypt(component,sessionStorage.getItem("enlistLoginWrapObj"));
                        // alert(component.get('v.loginForEnlistWrapObj'));
                        params.loginForEnlistWrapper=component.get('v.loginForEnlistWrapObj');
                        /* var enlist=JSON.parse(sessionStorage.getItem("enlistLoginWrapObj"));
                           component.set('v.loginForEnlistWrapObj',enlist);
                           component.set("v.LoggedInUserName",enlist.strUserName)
                           component.set("v.dummyUserUUID",enlist.strUUID);*/
                    }
                    if(sessionStorage.getItem("prodTestId")!=null && sessionStorage.getItem("prodTestId")!='')
                        params.testId = sessionStorage.getItem("prodTestId");
                    if(sessionStorage.getItem("prodTestnumber")!=null && sessionStorage.getItem("prodTestnumber")!='')
                        params.testnumber = sessionStorage.getItem("prodTestnumber");
                    params.userObj= component.get("v.LoggedInUser")
                    
                    params.compId = "c:B2C_PTP_EnlistComponent";
                    break;
                case "reviewPage":
                    if(sessionStorage.getItem("page")!='' && sessionStorage.getItem("id")!=''  && sessionStorage.getItem("id")!=null)
                    {
                        params.testId=sessionStorage.getItem("id");
                    }                                               
                    else
                        params.testId = urlParams.id;
                    
                    
                    if(loggedInUser.UserType != 'CspLitePortal'){
                        
                        if(component.get("v.oldLogin"))
                            params.compId = "c:B2C_PTP_LoginForm";
                        else
                        { 
                            sessionStorage.setItem("page","reviewPage");
                            sessionStorage.setItem("id",params.testId);
                            location.replace(component.get("v.url"));                           
                        }
                    }
                    else {
                        if(sessionStorage.getItem("page")!='' || sessionStorage.getItem("id")!='' || sessionStorage.getItem("id")!=null)
                        {
                            sessionStorage.removeItem("page");
                            sessionStorage.removeItem("id");
                        }
                        params.compId = "c:B2C_PTP_ProductReviewStage";   
                    }
                    break;
                    case "prdTestPage":
                    if(sessionStorage.getItem("page")!='' && sessionStorage.getItem("id")!=''  && sessionStorage.getItem("id")!=null)
                    {
                        params.testId=sessionStorage.getItem("id");
                    }			         
                    else
                        params.testId = urlParams.id;
                    
                    
                    if(loggedInUser.UserType != 'CspLitePortal'){
                        
                        if(component.get("v.oldLogin"))
                            params.compId = "c:B2C_PTP_LoginForm";
                        else
                        { 
                            sessionStorage.setItem("page","prdTestPage");
                            sessionStorage.setItem("id",params.testId);
                            location.replace(component.get("v.url"));                           
                        }
                    }
                    else {
                        if(sessionStorage.getItem("page")!='' || sessionStorage.getItem("id")!='' || sessionStorage.getItem("id")!=null)
                        {
                            sessionStorage.removeItem("page");
                            sessionStorage.removeItem("id");
                        }
                        params.compId = "c:B2C_PTP_Status_Component";   
                    }
                    break;
                default:
                    var LoggedNewUser=component.get("v.LoggedInUser");
                    
                    if(sessionStorage.getItem("enlistLoginWrapObj")!=''&&sessionStorage.getItem("enlistLoginWrapObj")!=null)
                    { 
                        // helper.decrypt(component,sessionStorage.getItem("enlistLoginWrapObj"));
                        
                        /*var enlist=JSON.parse(sessionStorage.getItem("enlistLoginWrapObj"));
                           component.set('v.loginForEnlistWrapObj',enlist);
                           component.set("v.LoggedInUserName",enlist.strUserName)
                           component.set("v.dummyUserUUID",enlist.strUUID);*/
                        params.compId="c:B2C_PTP_ProductOverview_Middle";
                    }
                    else if(LoggedNewUser.UserType=='CspLitePortal' && component.get("v.oldLogin")==false)
                    {
                        params.compId="c:B2C_PTP_ProductOverview_Middle";                        
                    }
                        else
                            params.compId = "c:B2C_PTP_HomeComponent";
                    break;
            } 
            // console.log('OK  498'+params.compId);
            params.userObj = component.get("v.LoggedInUser");
            //alert(component.get("v.LoggedInUser"));
            //params.dummyUser = component.get("v.LoggedInUserName");
            helper.loadNewComponent(component, event, params);
            window.scrollTo(0, 0);
            helper.retrieveFooterURL(component, locale, helper);
        }    
    },
    userCommunityURL: function(component, event) {
        var userLocale = component.get("v.LoggedInUser.LocaleSidKey");
        //console.log('@@@@',component.get("v.LoggedInUser"));
        //alert('v.LoggedInUser.LocaleSidKey'+userLocale);
        //   alert('v.LoggedInUser.id'+component.get("v.LoggedInUser.Id"));
        var action = component.get("c.getUserCommunityURL");
        action.setParams({ strLocale: userLocale });
        action.setCallback(component, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var productTestJSON = response.getReturnValue();  
                
                if (productTestJSON.length > 0) {
                    //alert(productTestJSON);
                    window.location.replace(productTestJSON);
                }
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
    
    userCommunityGuestURL: function(component, event, userLocale) {
        var action = component.get("c.getUserCommunityURL");
        action.setParams({ strLocale: userLocale });
        action.setCallback(component, function(response) {
            var state = response.getState();
            //alert(response.getReturnValue());
            if (state === "SUCCESS") {
                var productTestJSON = response.getReturnValue();  
                if (productTestJSON.length > 0) {
                    window.location.replace(productTestJSON);
                }
            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    /*  ,
    getCookie: function(cname) {
        var name = cname + "=";
        var ca = document.cookie.split(';');
        for (var i = 0; i < ca.length; i++) {
            var c = ca[i];
            while (c.charAt(0) == ' ') c = c.substring(1);
            if (c.indexOf(name) == 0) return c.substring(name.length, c.length);
        }
        return false;
    }*/
    /* setCookie: function(cname, cvalue, exdays) {
        var d = new Date();
        d.setTime(d.getTime() + (exdays * 24 * 60 * 60 * 1000));
        var expires = "expires=" + d.toUTCString();
        document.cookie = cname + "=" + cvalue + ";" + expires + ";path=/";
    },
    pCookieBar: function(component, event, helper, show) {
        
        if (show && (helper.getCookie('cookie-msg') !== false)){
            return false;}
        else{
            
        }
        var cookiebar = component.find('p-cookiebar'); 
        var disclaimer = component.find('disclaimerModal');
        if (show){
            $A.util.removeClass(cookiebar, 'slds-hide');
            $A.util.addClass(cookiebar, 'slds-show');
            $A.util.removeClass(disclaimer, 'disclaimer-ie-display');
            $A.util.addClass(disclaimer, 'hide-disclaimer');
            
        } else {
            $A.util.removeClass(cookiebar, 'slds-show');
            $A.util.addClass(cookiebar, 'slds-hide');
           // helper.setCookie('cookie-msg', true, 180);
        }
    } */
    getAuthURL: function(component, event,helper,locale) {
        
        var action = component.get("c.getLoginOrRegisterURL");    
        action.setParams({'locale':locale});
        action.setCallback(component, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var authURL = response.getReturnValue();                
                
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
    }
    ,
    getUDIUserInfo: function(component, event,helper,locale) {
        var params = { compId: "c:B2C_PTP_HomeComponent" },
            urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : '',
            mode = (urlParams.mode) ? urlParams.mode : '',
            cu = urlParams.cu,
            page,id;
        var loggedinuseruuid = component.get("v.loginForEnlistWrapObj.strUUID");
        
        var action = component.get("c.authUDIUserAccountsync"); 
        action.setParams({"loc":locale ,"UUID":loggedinuseruuid});            
        action.setCallback(component, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.LoggedInUser", response.getReturnValue()); 
                //console.log(response.getReturnValue());        
                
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
    }  , 
    sessionClear: function(component, event)
    {
        if(sessionStorage.getItem("enlistLoginWrapObj")!=''&&sessionStorage.getItem("enlistLoginWrapObj")!=null)
        {
            sessionStorage.removeItem("enlistLoginWrapObj");
        }
        if(sessionStorage.getItem("prodTestId")!=''&&sessionStorage.getItem("prodTestId")!=null)
        {
            sessionStorage.removeItem("prodTestId");
        }
        if(sessionStorage.getItem("prodTestnumber")!=null)
        {
            sessionStorage.removeItem("prodTestnumber");
        }
        if(sessionStorage.getItem("page")!=null)
        {
            sessionStorage.removeItem("page");
        }
        if(sessionStorage.getItem("id")!=null)
        {
            sessionStorage.removeItem("id");
        } 
    },
    decrypt : function(component,strEnlistObj) {
        var action = component.get("c.decrypt");
        action.setParams({ toDecrypt :strEnlistObj  });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var enlist=JSON.parse(response.getReturnValue());
                component.set('v.loginForEnlistWrapObj',enlist);
                component.set("v.LoggedInUserName",enlist.strUserName)
                component.set("v.dummyUserUUID",enlist.strUUID);
                // console.log("enlistLoginWrapObj1 "+ response.getReturnValue());
                // alert(component.get('v.loginForEnlistWrapObj'));
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            
                            this.sessionClear(component,event);
                            window.location.replace($A.get("$Label.c.B2C_PTP_Home_URL")+'error?ErrorDescription=You are Prohibited from further action');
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
    decryptUDI : function(component,helper,strEnlistObj,locale) {
        
        var action = component.get("c.decrypt");
        action.setParams({ toDecrypt :strEnlistObj  });
        action.setCallback(this, function(response) {
            var state = response.getState();
            
            if (state === "SUCCESS") {
                var enlist=JSON.parse(response.getReturnValue());
                component.set('v.loginForEnlistWrapObj',enlist);
                component.set("v.LoggedInUserName",enlist.strUserName)
                component.set("v.dummyUserUUID",enlist.strUUID);
                
                helper.retrieveUserDetails(component, event, helper); 
                
                var loggedInUser = component.get("v.LoggedInUser");
                var d = new Date();
                var n = d.getFullYear();
                component.set("v.currentYear",n);
                var headerText = $A.get("$Label.c.B2C_PTP_Product_Tester");
                if(headerText.length > 13) {
                    var headerTexts = component.find("headerText");
                    $A.util.removeClass(headerTexts,"header__pay-off--medium");
                    $A.util.addClass(headerTexts,"header__pay-off--long");
                }
                
                helper.AccountEditUrl(component, event,locale);
                helper.LogoutUrl(component, event,locale);
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            
                            this.sessionClear(component,event);
                            window.location.replace($A.get("$Label.c.B2C_PTP_Home_URL")+'error?ErrorDescription=You are Prohibited from further action');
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
    ,
    loadCss : function(component, event, helper){
        var urlParams = this.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : ''  ;
        
        var head  = document.getElementsByTagName('head')[0];
        var awesomeCss  = document.createElement('link');
        awesomeCss.rel  = 'stylesheet';
        awesomeCss.type = 'text/css';
        awesomeCss.href = 'https://maxcdn.bootstrapcdn.com/font-awesome/4.4.0/css/font-awesome.min.css';
        head.appendChild(awesomeCss);
        
        var commonCss  = document.createElement('link');
        commonCss.rel  = 'stylesheet';
        commonCss.type = 'text/css';
        commonCss.href = '../resource/B2C_PTP/StyleCSSFile.css?commonCss';
        head.appendChild(commonCss);
        
        var localCss  = document.createElement('link');
        localCss.rel  = 'stylesheet';
        localCss.type = 'text/css';
        localCss.href = '../resource/B2C_PTP_' + locale + '/StyleCSSFile.css?localCss';
        head.appendChild(localCss);
    },
    //US1136193
    redirectToBlockPage : function (component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": "/redirecttoerrorpage"
        });
        urlEvent.fire();
    },
  /*   checkCookie:function (helpstring) {
  var state = this.getCookie("state");
  if (state != "") {
      console.log('Already set '+helpstring);
  } else {       
      this.setCookie("state",helpstring, 365);
    
  }}
  
        <!-- .cmp UDI to add 117 remove from 177 to 122

                             <aura:If isTrue="{!v.locale == 'ru_RU' || v.oldLogin}">
                                <li class="main-menu__item">
                                    <a class="{!v.activeComp == 'c:B2C_PTP_LoginForm' ? 'main-menu__link main-menu__link--active' : 'main-menu__link'}" href="" onclick="{!c.changeNavigation}" data-compid="c:B2C_PTP_LoginForm">{!$Label.c.B2C_PTP_Login}</a>
                                </li>
                                <li class="main-menu__item">
                                    <a class="{!v.activeComp == 'c:B2C_PTP_UserRegistration' ? 'main-menu__link main-menu__link--active' : 'main-menu__link'}" href="" onclick="{!c.changeNavigation}" data-compid="c:B2C_PTP_UserRegistration">{!$Label.c.B2C_PTP_Register}</a>
                                </li>
                              <aura:set attribute="else">                                 
                                  <li class="main-menu__item">
                                   <a class="{!v.activeComp == 'c:B2C_PTP_LoginForm' ? 'main-menu__link main-menu__link--active' : 'main-menu__link'}" target="_self"  onclick="{!c.handleLogin}"  data-compid="c:B2C_PTP_LoginForm">{!$Label.c.B2C_PTP_Login}</a> 

                                </li>
                                <li class="main-menu__item">
                                    <a class="{!v.activeComp == 'c:B2C_PTP_UserRegistration' ? 'main-menu__link main-menu__link--active' : 'main-menu__link'}" target="_blank" href="" onclick="{!c.handleLogin}"  data-compid="c:B2C_PTP_UserRegistration">{!$Label.c.B2C_PTP_Register}</a>

                                </li>
   
                                     </aura:set>                            
                                      </aura:If>
                            -->  
  */
    /*getUrlParameter : function(component, event, helper) {
        var sPageURL = decodeURIComponent(window.location.search.substring(1)),
            sURLVariables = sPageURL.split('&'),
            sParameterName,
            i;
      
        for (i = 0; i < sURLVariables.length; i++) {
            sParameterName = sURLVariables[i].split('=');
           
            
            if (sParameterName[0] === 'ErrorCode') {
                sParameterName[1] === undefined ? true : sParameterName[1];
               
            }
           
            if(sParameterName[0]=='ErrorDescription')
            { 
                try {
                    var obj1 = JSON.parse(sParameterName[1]);
                    var obj = JSON.parse(sParameterName[1], function (key, value) {
                        if (key == "name") {
                          
                            if(value="UnAuthRedirectFlow"){
                                //component.set('v.unAuthFlow',true);
                                
                              
                                var reqVal=obj1.data;  
                                 
                                if(reqVal!=''&& reqVal!=null)
                                {
                                    
                                    
                                    component.set("v.LoginDataWrapper",reqVal)
                                                           var action = component.get("c.getUserWrapper");    
                              action.setParams({'WrapStr':JSON.stringify(reqVal)});
                              action.setCallback(component, function(response) {
                              var state = response.getState();
                              if (state === "SUCCESS") {
                              var responseVal = response.getReturnValue();    
            
                              if(responseVal.dummyUserLogin == true){
                              sessionStorage.setItem("enlistLoginWrapObj", JSON.stringify(responseVal.enlistLoginWrapObj));
                              console.log('do dommy login');
                              console.log('UUID' + JSON.stringify(responseVal.enlistLoginWrapObj));
            //alert('https://b2csit-philips1.cs105.force.com/producttesterprogram/s?language='+reqVal.strlang+'&locale='+reqVal.strlocale);
                              location.replace('https://b2csit-philips1.cs105.force.com/producttesterprogram/s?language='+reqVal.strlang+'&locale='+reqVal.strlocale);

                              }else if(responseVal.enlistLoginWrapObj != null){
                              if(responseVal.enlistLoginWrapObj.strErrorMessage != null){
                     component.set("v.exceptionMessage",responseVal.enlistLoginWrapObj.strErrorMessage);
                              }
                              }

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

                   }
                }
                
            }
                
            });
             }
            catch(e)
            {   
                console.log(e);
              
                window.location.replace('/error?'+sPageURL);
                
            }
            
        }
        
        // console.log('Param name : '+sParameterName[0]);
        // console.log('Param value : '+sParameterName[1]);
    }
        },*/
    NewMethod : function(component,event,helper){
        console.log('changeNavigation------>');
        var params = {};
        var loginEnlistWrap = component.get("v.loginForEnlistWrapObj");
        // console.log('Enlissssssss '+JSON.stringify(loginEnlistWrap));
        // console.log('@@'+component.get("v.dummyUserUUID"));
        // console.log('@@$$$$$$$$$$$ '+component.get("v.loginForEnlistWrapObj"));
        if (!$A.util.isUndefined(event.target)) {
            params.compId = event.target.getAttribute('data-compid');
            if(params.compId == "c:B2C_PTP_UserRegistration")
            {   //US625111 starts
                philips.analytics.trackConversion({name:"interaction",
                                                   description:"link:register"
                                                  });
                //US625111 ends
                var label = $A.get("$Label.c.B2C_PTP_Dummy_Logout_URL");  
                var regUrl = label+'?language='+component.get("v.lang")+'&locale='+component.get("v.loc")+'&pagename=userRegistration';
                window.location.replace(regUrl);
            }
            // Changes done to have UUID of dummy user to pass it to userprofile component @ Rahul Sharma US276541
            if (params.compId == "c:B2C_PTP_UserProfile"){
                params.dummyUserUUID = component.get("v.dummyUserUUID");
                params.loginForEnlistWrapper=component.get("v.loginForEnlistWrapObj");
            }
            //Sending locale object to B2C_PTP_ProductOverview_Middle component
            if (params.compId == "c:B2C_PTP_ProductOverview_Middle"){
                params.locObj = component.get("v.generalterms");
            }
            //US625111 starts
            if (params.compId == "c:B2C_PTP_LoginForm"){
                
                philips.analytics.trackConversion ({
                    name:"interaction",
                    description:"link:login"
                });
            }
            if (params.compId == "c:B2C_PTP_CountrySelector"){
                
                philips.analytics.trackConversion ({
                    name:"interaction",
                    description:"footer:select_country"
                });
            }
            //US625111 ends
            params.userObj = component.get("v.LoggedInUser");
            params.loginForEnlistWrapperNew = component.get("v.loginForEnlistWrapObj");//1302298
            if(loginEnlistWrap != null && loginEnlistWrap != 'undefined'){
                
                params.loginForEnlistWrap = loginEnlistWrap;
            }         
        } else if (!$A.util.isUndefined(event.getParam("compid"))) {
            params.compId = event.getParam("compid");
            params.userObj = component.get("v.LoggedInUser");
            if(loginEnlistWrap != null && loginEnlistWrap != 'undefined'){
                params.loginForEnlistWrap = loginEnlistWrap;
            }
        }
        if(params.compId != "c:B2C_PTP_UserRegistration")
        { 
            helper.loadNewComponent(component, event, params);        
            window.scrollTo(0, 0);
        }
        
    }
})