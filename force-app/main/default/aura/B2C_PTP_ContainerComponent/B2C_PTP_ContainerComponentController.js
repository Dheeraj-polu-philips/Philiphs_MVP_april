({
    //this init method will be called when home page will be loaded
    handleLoadHomeComponent: function(component, event, helper) {
        helper.loadCss(component, event, helper);
        var calltimer= parseInt($A.get("$Label.c.B2C_PTP_CallTimer"));
        var urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : ''  ;
       //Code to check PTP enabled locale : US1208490
        console.log('***locale****',locale);
        var flag = 'true';
        if(locale != ''){
            var customLabelLocale = $A.get("$Label.c.B2C_PTP_Enabled_Locale");
            var splitLocale = customLabelLocale.split(',');
            for(var i = 0; i < splitLocale.length; i++) {
                if(splitLocale[i] == locale){
                    flag = 'false';
                    break;
                }    
            }
        }
        if(flag == 'true' && locale != ''){
			helper.redirectToBlockPage(component, event, helper);
        }
        //Code ends for redirect
        else{
        helper.getAuthURL(component, event, helper,locale);
        window.sessionStorage.setItem("locale",locale);
        var name = "username" + "=";
        var ca = document.cookie.split(';');
        for(var i = 0; i < ca.length; i++) {
            var c = ca[i];
            while (c.charAt(0) == ' ') {
                c = c.substring(1);
            }
            if (c.indexOf(name) == 0) {
                var user = c.substring(name.length, c.length);
                
                break;
                
            } else{
                var user = "";
                
                
            }        
        }
        
        
        if(sessionStorage.getItem("enlistLoginWrapObj")!=''&&sessionStorage.getItem("enlistLoginWrapObj")!=null)
        {  
            helper.decryptUDI(component,helper,sessionStorage.getItem("enlistLoginWrapObj"),locale);                          
            
            
            
        }
        else{
            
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
        
        }
        
        /* urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : '';
            component.set("v.locale",locale)*/
        //  console.log("nitesh"+ component.get("v.locale"));    
        // console.log("nitesh"+ locale);    
    },
    handleLogin:function(component, event, helper) { 
        var params = {};
        
        var urlEvent = $A.get("e.force:navigateToURL");       
        params.compId = event.target.getAttribute('data-compid');
        if(params.compId=='c:B2C_PTP_LoginForm')
        {
            var urlValue=component.get('v.url'); 
            
            philips.analytics.trackConversion ({
                name:"interaction",
                description:"link:login"
            });
            
        }
        if(params.compId=='c:B2C_PTP_UserRegistration')
        {
            var urlValue=component.get('v.Regurl'); 
            philips.analytics.trackConversion ({
                name:"interaction",
                description:"link:register"
            });
            
        }
        urlEvent.setParams({
            "url": urlValue,
            "isredirect":true
        });
        
        urlEvent.fire();
        
    },
    
    openHomeComponent : function(component, event, helper) {
        var userNameVar = event.getParam("userName");
        component.set("v.LoggedInUserName",userNameVar);
        // Changes done to have UUID of dummy user @ Rahul Sharma US276541
        var dummyUserUUID = event.getParam("UUID");
        component.set("v.dummyUserUUID",dummyUserUUID);
        var wrapObj = event.getParam("loginForEnlistWrapperObj");
        component.set("v.loginForEnlistWrapObj",wrapObj);
        var params = {
            compId: event.getParam("compid")
        }        
        helper.loadNewComponent(component, event, params);
        window.scrollTo(0, 0);
    },
    
    changeNavigation: function(component, event, helper) {
        var params = {};
        var loginEnlistWrap = component.get("v.loginForEnlistWrapObj");
        if (!$A.util.isUndefined(event.target))
            params.compId = event.target.getAttribute('data-compid');
         if (params.compId == "c:B2C_PTP_ContactSupport"){
             helper.retrieveUserDetails(component, event, helper);
         } else{
        console.log('changeNavigation------>');
        var params = {};
        var loginEnlistWrap = component.get("v.loginForEnlistWrapObj");
        if (!$A.util.isUndefined(event.target)) {
            params.compId = event.target.getAttribute('data-compid');
            if(params.compId == "c:B2C_PTP_UserRegistration")
            {	
                philips.analytics.trackConversion({name:"interaction",
                                                   description:"link:register"
                                                  });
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
        }}
        
    },
    toggleMenu: function(component, event) {
        var toggleMenu = component.find('mainMenu');
        $A.util.toggleClass(toggleMenu, 'menu-open');
    },
    toggleProfile: function(component, event) {
        var toggleProfileBox = component.find('profileBox');
        $A.util.toggleClass(toggleProfileBox, 'open');
    },
    closeProfile: function(component, event) {
        var toggleProfileBox = component.find('profileBox');
        $A.util.removeClass(toggleProfileBox, 'open');
    },
    openProfile: function(component, event) {
        var profileBox = component.find('profileBox');
        $A.util.addClass(profileBox, 'open');
    },
    openSubMenu: function(component, event) {
        var togglesubMenu = component.find('subMenu');
        $A.util.addClass(togglesubMenu, 'sub-menu__open');
    },
    closeSubMenu: function(component, event) {
        var togglesubMenu = component.find('subMenu');
        $A.util.removeClass(togglesubMenu, 'sub-menu__open');
    },
    handleTestDetailComponent: function(component, event, helper) {
        var isThankYouEnlist = event.getParam("compid");
        
        var wrap = component.get("v.loginForEnlistWrapObj");
        
        var params = {
            compId: event.getParam("compid"),
            testId: event.getParam("productTestId"),
            userObj: component.get("v.LoggedInUser"),
            loginForEnlistWrapper :component.get("v.loginForEnlistWrapObj"),
            ignoreEnlistTwice : event.getParam("ignoreTwice"),
            isRejected : event.getParam("rejectedEnlistment"),
            oldLogin:event.getParam("oldLogin")
        }        
        helper.loadNewComponent(component, event, params);
        window.scrollTo(0, 0);
    },
    handleClosedTestDetailComponent: function(component, event, helper) {
        
        var params = {
            compId: event.getParam("compid"),
            testId: event.getParam("productTestId"),
            BVJSName : event.getParam("BVResourceName"),
            ProdCTN : event.getParam("ProdCTN"),
            dummyUserName : component.get("v.LoggedInUserName"),
            userObj : component.get("v.LoggedInUser"),
            pageName : event.getParam("pageName")
        }
        helper.loadNewComponent(component, event, params);
        window.scrollTo(0, 0);
    },
    handleReviewStageComponent: function(component, event, helper) {
        var params = {
            compId: event.getParam("compid"),
            testId: event.getParam("productTestId"),
            testStatus : event.getParam("Status"),
            StatusProductTesting : event.getParam("StatusProductTesting"),
            StatusProductSent : event.getParam("StatusProductSent"),
            StatusReturnProduct : event.getParam("StatusReturnProduct"),
            StatusCompleted : event.getParam("StatusCompleted"),
        }
        helper.loadNewComponent(component, event, params);
        window.scrollTo(0, 0);
    },
    
    
    handleLoginForEnlistEvent : function(component, event, helper) {
        
        var params = {
            compId: event.getParam("compid"),
            testId: event.getParam("productTestId"),
            enlistOnly : event.getParam("enlistOnly"),
            language : component.get("v.lang"),
            locale : component.get("v.loc"),
            testName: event.getParam("productTestName"),
            oldLogin:event.getParam("oldLogin")
        }
        helper.loadNewComponent(component, event, params);  
        window.scrollTo(0, 0);
    },
    handleEnlistFromLoginEvent: function(component, event, helper) {
        
        var wrapObj = event.getParam("loginForEnlistWrapperObj");
        component.set("v.loginForEnlistWrapObj",wrapObj);
        if(wrapObj.strUserName != null ){
            component.set("v.LoggedInUserName",wrapObj.strUserName);
        }
        var params = {
            compId: event.getParam("compid"),
            testnumber: event.getParam("testnumber"),
            testId: event.getParam("productTestId"),
            loginForEnlistWrapper : wrapObj,
            userObj: component.get("v.LoggedInUser"),
            oldLogin:event.getParam("oldLogin")
        }
        helper.loadNewComponent(component, event, params);
        window.scrollTo(0, 0);        
    },
    logout : function(component, event, helper) {
        helper.sessionClear(component, event);
        var label = $A.get("$Label.c.B2C_PTP_Logout_URL");	
        window.location.replace(label); 
        //window.location.replace("https://b2cdev-product-tester-program-dev.cs20.force.com/Philips/secur/logout.jsp"); 
    },
    logoutDummy : function(component, event, helper) {
        helper.sessionClear(component, event);
        window.location.replace(component.get("v.LogoutSSUrl"));  
    },
    /*  pCloseCookieBar: function(component, event, helper) {
        helper.pCookieBar(component, event, helper, false);
        var Modal = component.find('disclaimerModal');
        $A.util.removeClass(Modal, 'hide-disclaimer');
        $A.util.addClass(Modal, 'disclaimer-ie-display-show');
    },*/
    
    /* closeCorss: function(component, event, helper) {
    	var Modal = component.find('disclaimerModal');
      	$A.util.addClass(Modal, 'hide-disclaimer');
	},*/
    updateUserInfo : function(component, event, helper) {
        component.set("v.loginForEnlistWrapObj.LastNameNull",event.getParam("LastNull"));
        component.set("v.loginForEnlistWrapObj.FirstNameNull",event.getParam("FirstNull"));
        component.set("v.loginForEnlistWrapObj.japanLocale",event.getParam("japanLocale"));
        component.set("v.loginForEnlistWrapObj.ogstrUserName",event.getParam("OGUserName"));
        component.set("v.LoggedInUser.LastName",event.getParam("LastName"));
        component.set("v.LoggedInUser.FirstName",event.getParam("FirstName"));
        component.set("v.LoggedInUserName",event.getParam("UserName"));
        component.set("v.loginForEnlistWrapObj.strUserName",event.getParam("UserName")); 
    },
    // 625111 starts
    omnitureTracking:function(component, event, helper) {
        if (!$A.util.isUndefined(event.target))
        {
            var idVal = event.target.id;
            if(idVal == "terms_of_use_Link"){
                philips.analytics.trackConversion ({
                    name:"interaction",
                    description:"footer:terms_of_use"
                });   
            }
            else if(idVal == "investor_Relations_Link"){
                philips.analytics.trackConversion ({
                    name:"interaction",
                    description:"footer:investor_relations"
                });  
            }
                else if(idVal == "cookie_policy_Link"){
                    philips.analytics.trackConversion ({
                        name:"interaction",
                        description:"footer:cookie_policy"
                    }); 
                }
                    else if(idVal == "privacy_Notice_Link"){
                        philips.analytics.trackConversion ({
                            name:"interaction",
                            description:"footer:privacy_notice"
                        }); 
                    }
                        else if(idVal == "about_Philips_Link"){
                            philips.analytics.trackConversion ({
                                name:"interaction",
                                description:"footer:about_philips"
                            }); 
                        }
        }
    }//US625111 ends
    
    
})