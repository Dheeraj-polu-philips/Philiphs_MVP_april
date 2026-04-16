({
    initialize: function(component, event, helper) {
        //Added below to track login page
        /*var PageName = component.get("v.PageName");
      	document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
      	philips.analytics.trackAjax({
            pagename:PageName
        });*/
        var appEvent = $A.get("e.c:B2C_PTP_OmnitureEvent");
        var PageName = component.get("v.PageName");
        appEvent.setParams({
            "pageName" : PageName});
        console.log('PageName1301=='+component.get("v.PageName"));
 
        appEvent.fire();
        //ends here
        console.log('enlistonly' + component.get("v.enlistOnly") );
        var isEnlistOnly = component.get("v.enlistOnly");
        var ptId = component.get("v.testId");
        var ptName = component.get("v.testName");
        if(isEnlistOnly){
            console.log('enlist login');
            $A.createComponent(
                "c:B2C_PTP_BreadCrumbComponent",
                {
                    "pageName" : "LoginPage",
                    "productTestName" : ptName,
                    "productTestId" : ptId
                },
                function(breadCrumb){
                    if (component.isValid()) {
                        var myPage = component.find("breadCrumbDiv");
                        myPage.set("v.body", breadCrumb);
                    }
                }
            );
            
        }
        component.set('v.isUsernamePasswordEnabled', helper.getIsUsernamePasswordEnabled(component, event, helper));
        component.set("v.isSelfRegistrationEnabled", helper.getIsSelfRegistrationEnabled(component, event, helper));
        component.set("v.communityForgotPasswordUrl", helper.getCommunityForgotPasswordUrl(component, event, helper));
        component.set("v.communitySelfRegisterUrl", helper.getCommunitySelfRegisterUrl(component, event, helper));
        var emailAddress = component.find("emailAddress").get("v.value");
        var language = component.get("v.language");
        var locale = component.get("v.locale");
		
            console.log('15');
            var strUrl = location.search;
            var strUrlArray = strUrl.split('?');
            strUrl = strUrlArray[1];
            strUrlArray = strUrl.split('&');
            var Locale;
            var Language;
            for (var i = 0; i < strUrlArray.length; i++){            
                var newstrArray = strUrlArray[i].split('=');
                console.log('0:'+newstrArray[0]);
                console.log('1:'+newstrArray[1]);
                if(newstrArray[0] == "locale"){
                    Locale = newstrArray[1];
                    component.set("v.Imglocale", Locale);
                }
                if(newstrArray[0] == "testNumber"){
                     testnumber = newstrArray[1]; 
                     component.set("v.testnumber",testnumber);
                     component.set("v.enlistOnly",true);
                }
                if(newstrArray[0] == "language"){
                     Language = newstrArray[1];                
                } 
                if(newstrArray[0] == "cu"){
                     var cuID = newstrArray[1]; 
                   	 testnumber = cuID.substring(0, 8);
                     component.set("v.testnumber",testnumber);
                     component.set("v.enlistOnly",true);
                }
                if(newstrArray[0] == "page" && newstrArray[1] == 'reviewPage'){
                    console.log('page 70'+newstrArray[1]);
                    component.set("v.reviewOnly",true);
                    if(newstrArray[0] == "id"){
                        console.log('id 73'+newstrArray[1]);
                        component.set("v.testId",newstrArray[1]);
                    }
                }
            }
            if(locale == null || locale == 'undefined' || language == null || language == 'undefined'){
                component.set("v.locale",Locale);
                component.set("v.language",Language);
        	}
        //alert('in log int'+component.get("v.locale") );
    },
    
        handleLogin: function (component, event, helpler) {
          //  helpler.validateInputs(component, event);
        console.log('In handleLogin');
        philips.analytics.trackConversion ({
            name:"interaction",
            description:"user_login"
        }); 
        var enlistOnlyVal = component.get("v.enlistOnly");
        console.log('enlistOnlyVal:'+enlistOnlyVal);  
        var reviewOnlyVal = component.get("v.reviewOnly");
        console.log('reviewOnlyVal:'+reviewOnlyVal);
        var username = component.find("username").get("v.value");
        var password = component.find("password").get("v.value");
		var testId = component.get("v.testId"); 
        console.log('test id 96 '+testId);
        var locale = component.get("v.locale");
        //alert('in log handleLogin'+locale );
        var  testnumber = component.get("v.testnumber");  
         //   if(component.get("v.isInputValid") == false){
        var action = component.get("c.handleJanrainLogin");
        console.log('locale in handleLogin'+locale);
        action.setParams({username:username, 
                          password:password,
                          testId : testId,
                          testNumber : testnumber,
                          enlistOnly: enlistOnlyVal,
                          strLocale : locale,
                          reviewOnly :reviewOnlyVal});
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('**state:'+ state);
            if (state === "SUCCESS") {          
				var responseVal = response.getReturnValue();  
               // console.log('**responseVal:'+JSON.stringify(responseVal));
                if(responseVal != null){
                   // console.log('**responseVal:'+JSON.stringify(responseVal));                    
					if(responseVal.strAccessToken != 'undefined' && responseVal.strAccessToken != null){
                      //  console.log('***actual login::samlurl=='+$A.get("$Label.c.B2C_PTP_SAMLURL"));
                       // console.log('***actual login::responseVal.strAccessToken=='+responseVal.strAccessToken);
                       // console.log('***actual login::EntityId=='+$A.get("$Label.c.B2C_PTP_EntityID"));
                   helpler.getAssertion(component,event,responseVal.strAccessToken);
                    /* Old Code   
                     //  var SAMLURL = $A.get("$Label.c.B2C_PTP_SAMLURL");                       
                     //  var EntityId = $A.get("$Label.c.B2C_PTP_EntityID");
                     // window.location.replace(SAMLURL+responseVal.strAccessToken+'&loginMethod=traditional&entityID='+EntityId+'&returnurl=https://google.com');                   
                     //window.location.replace('https://www.google.com');
                     */
                    }else if(responseVal.dummyUserLogin == true){
                        console.log('do dommy login');
                     // alert('User' + JSON.stringify(responseVal.enlistLoginWrapObj));
                        var appEvent = $A.get("e.c:B2C_PTP_HomeComponentEvent");
                        appEvent.setParams({            
                            "compid" : "c:B2C_PTP_HomeComponent",
                            "userName": responseVal.enlistLoginWrapObj.strUserName,
                            "UUID" : responseVal.enlistLoginWrapObj.strUUID,
                            "loginForEnlistWrapperObj": responseVal.enlistLoginWrapObj
                        }).fire();
                    }else if(responseVal.enlistLoginWrapObj != null){
                        if(responseVal.enlistLoginWrapObj.strErrorMessage != null){
                            component.set("v.exceptionMessage",responseVal.enlistLoginWrapObj.strErrorMessage);
                        }
                        else if(responseVal.enlistLoginWrapObj.strErrorMessage == null || 
                                responseVal.enlistLoginWrapObj.strErrorMessage == 'undefined'){
                    		console.log('41');
                            //navigate to enlist component
                    		var appEvent = $A.get("e.c:B2C_PTP_EnlistFromLoginEvent");
                    		appEvent.setParams({            
                                "productTestId" : testId,
                                "testnumber":testnumber,
                                "compid": "c:B2C_PTP_EnlistComponent",
                                "loginForEnlistWrapperObj": responseVal.enlistLoginWrapObj,
                                "oldLogin":true
                            }).fire();
                    		window.scrollTo(0, 0);
                		}
                    }
                }
            }            
            else if (state === "INCOMPLETE") {
                // do something
            }            
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("error"+errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });        
        $A.enqueueAction(action);        
    },  
    
    /*setStartUrl: function (component, event, helpler) {
        var startUrl = event.getParam('startURL');
        if(startUrl) {
            component.set("v.startUrl", startUrl);
        }
    },
	*/
    onKeyUp: function(component, event, helpler){
        //checks for "enter" key
        if (event.getParam('keyCode')===13) {
            helpler.handleLogin(component, event, helpler);
        }
    },
    
    navigateToForgotPassword: function(cmp, event, helper) {
        var forgotPwdUrl = cmp.get("v.communityForgotPasswordUrl");
        if ($A.util.isUndefinedOrNull(forgotPwdUrl)) {
            forgotPwdUrl = cmp.get("v.forgotPasswordUrl");
        }
        var attributes = { url: forgotPwdUrl };
        $A.get("e.force:navigateToURL").setParams(attributes).fire();
    },
    
    navigateToSelfRegister: function(cmp, event, helper) {
        var selrRegUrl = cmp.get("v.communitySelfRegisterUrl");
        if (selrRegUrl == null) {
            selrRegUrl = cmp.get("v.selfRegisterUrl");
        }
        
        var attributes = { url: selrRegUrl };
        $A.get("e.force:navigateToURL").setParams(attributes).fire();
    },
    modelOpen : function(component, event, helper) {
        philips.analytics.trackConversion ({
            name:"interaction",
            description:"link:forgot_password"
            });

        /*component.set("v.exceptionMessageForgotPwd", null);
        var EmailAddressID = component.find("emailAddress");
        var emailAddress = component.find("emailAddress").get("v.value");
        var blankemailaddress = '';
        
        if(emailAddress != ''){
            EmailAddressID.set("v.value", '');            
        }*/
        
        /*var modalContent = component.find("forgotPassword"),
            modalBg = component.find("modalBg1");
        $A.util.removeClass(modalContent, "slds-fade-in-close");
        $A.util.addClass(modalContent, "slds-fade-in-open");
        $A.util.removeClass(modalBg, "slds-backdrop--close");
        $A.util.addClass(modalBg, "slds-backdrop--open");*/
    },
    modelClose : function(component, event, helper) {
        var modalContent = component.find("forgotPassword");
        var modalBg = component.find("modalBg1");
       // $A.util.removeClass(modalContent, "slds-fade-in-open");
       // $A.util.addClass(modalContent, "slds-fade-in-close");
      // $A.util.removeClass(modalBg, "slds-backdrop--open");
       // $A.util.addClass(modalBg, "slds-backdrop--close");
    }, 
    EmailmodelClose : function(component, event, helper) {
        var modalContent = component.find("emailModalContent");
        var modalBg = component.find("modalBg");
       // $A.util.removeClass(modalContent, "slds-fade-in-open");
       // $A.util.addClass(modalContent, "slds-fade-in-close");
       // $A.util.removeClass(modalBg, "slds-backdrop--open");
       // $A.util.addClass(modalBg, "slds-backdrop--close");
    }, 
    captureEmail : function(component, event, helpler) {
        helpler.captureInputEmail(component, event, helpler);
    },
    openRegistrationComponent : function(component, event, helper) { 
        philips.analytics.trackConversion ({
        name:"interaction",
        description:"link:create_profile"
        });

        var label = $A.get("$Label.c.B2C_PTP_Dummy_Logout_URL");	
        var regUrl = label+'?language='+component.get("v.language")+'&locale='+component.get("v.locale")+'&pagename=userRegistration';
        window.location.replace(regUrl);
     },
     scriptsLoaded: function(component, event, helper) {
        helper.loadfunction(component, event, helper);   
    },
    setlocale : function(component, event, helper)
    {
        console.log('in setlocale');
        var params = { compId: "c:B2C_PTP_LoginForm" },
            urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : '',
            localeObj = locale,
            locale = locale.replace('_','_');
            component.set("v.locale", locale);
            component.set("v.localeString", localeObj);
           component.set("v.language", language);        
            
    },
    janrainModelClose : function(component, event, helper) { 
    	var janrain = window.janrain || {};
        //janrain.capture.ui.modal.close();
    }
})