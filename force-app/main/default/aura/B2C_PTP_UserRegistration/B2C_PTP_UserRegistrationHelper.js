({
	loadfunction : function(component, event, helper) {
        var janrain = window.janrain || {};
        janrain.ready = true;
        janrain.settings.capture.clientId = $A.get("$Label.c.B2C_PTP_Janrain_Client_Id"); 
        janrain.settings.capture.appId = $A.get("$Label.c.B2C_PTP_Janrain_App_Id");
        var locale1 = component.get("v.localeString");
        console.log('locale'+locale1);
        console.log('locale'+$A.get("$Label.c.B2C_PTP_Janrain_Capture_Server_RU"));
        if(locale1 == 'ru_RU')
        {
            console.log('ru : ' +$A.get("$Label.c.B2C_PTP_Janrain_Capture_Server_RU"));
            janrain.settings.capture.captureServer=$A.get("$Label.c.B2C_PTP_Janrain_Capture_Server_RU"); 
        }
        else
        {
        	janrain.settings.capture.captureServer=$A.get("$Label.c.B2C_PTP_Janrain_Capture_Server");
        }
        janrain.settings.capture.flowVersion = 'HEAD';
        var language = component.get("v.language");
        var communitybaseurl = $A.get("$Label.c.B2C_PTP_Dummy_Logout_URL");
        if(locale1 == 'en_SA')
        {
        var communityurl = communitybaseurl+'?language='+'cy'+'&locale='+locale1;
        }
        else if(locale1 == 'en_KE')
        {
        var communityurl = communitybaseurl+'?language='+'zu'+'&locale='+locale1;    
        } 
        else if(locale1 == 'en_EG')
        {
        var communityurl = communitybaseurl+'?language='+'xh'+'&locale='+locale1;    
        }  
        else
        {
        var communityurl = communitybaseurl+'?language='+language+'&locale='+locale1;
        }
        janrain.settings.capture.redirectUri = communityurl;
            // Capture custom settings
        janrain.settings.capture.recaptchaVersion = 2;
		janrain.settings.capture.flowName = 'signInGlobal';
		janrain.settings.capture.screenToRender = 'traditionalRegistrationBlank';
		janrain.settings.capture.confirmModalClose = '';
		janrain.settings.capture.modalCloseHtml = '<span class="janrain-icon-16 janrain-icon-ex2"><\/span>';
		janrain.settings.capture.modalBorderColor = '#7AB433';
		janrain.settings.capture.noModalBorderInlineCss = true;

	// Engage custom settings			
		//janrain.settings.providers = ['google','yahoo','hyves','blogger','flickr','livejournal','aol','openid'];
		//janrain.settings.providersPerPage = '4';
		janrain.settings.format = 'one row';
		janrain.settings.actionText = ' ';
		janrain.settings.showAttribution = true;
		janrain.settings.fontColor = '#965151';
		janrain.settings.fontFamily = 'lucida grande, Helvetica, Verdana, sans-serif';
		janrain.settings.backgroundColor = '#ffffff';
		janrain.settings.width = '162';
		janrain.settings.borderColor = '#ffffff';
		janrain.settings.borderRadius = '0';
		janrain.settings.buttonBorderColor = '#ffffff';
		janrain.settings.buttonBorderRadius = '0';
		janrain.settings.buttonBackgroundStyle = 'gradient';
		
        
		janrain.settings.language = getCookie('lang');
		if (!janrain.settings.language) {
            var locale = component.get("v.locale");
            janrain.settings.language = locale;
		}
        
        window.clicked = function(event) {
            var model = document.getElementById("info-modal-content");
            var modelBg = document.getElementById("info-modal-bg");
			model.classList.remove('slds-fade-in-close');
			modelBg.classList.remove('slds-fade-in-close');
            model.classList.add('slds-fade-in-open');
            modelBg.classList.add('slds-fade-in-open');

            event.preventDefault();
        };
        window.janrainCaptureWidgetOnLoad = function () {
            
            janrain.events.onCaptureRenderComplete.addHandler(function(result) {
                if(result.screen === 'traditionalRegistrationBlank') {
                    var info = document.getElementById('capture_traditionalRegistrationBlank_form_item_inner_informationOptIn');
                    console.log('test '+$A.get("$Label.c.B2C_PTP_OptInCheckbox"));
                    info.getElementsByTagName('label')[0].childNodes[1].nodeValue = $A.get("$Label.c.B2C_PTP_OptInCheckbox");
                    console.log('test 82 '+info.getElementsByTagName('label')[0].childNodes[1].nodeValue);
                    var mydiv = document.getElementById("myDiv");
                    var locale1 = component.get("v.localeString");
                    if(locale1 != 'uk_UA' && locale1 != 'ru_RU'){
                    var aTag = document.createElement('a');
                    aTag.setAttribute('href',"");
                    aTag.setAttribute('class',"footer__link");
                       
                    aTag.setAttribute('onclick',"clicked(event)");
                     
                    aTag.innerHTML = ' '+$A.get("$Label.c.B2C_PTP_WhatDoesitMeanTitle");
                       
                    info.appendChild(aTag);
                    }
                    var info1 = document.getElementById('capture_traditionalRegistrationBlank_form_collection_registration_salutation');
                    info1.getElementsByTagName('label')[0].childNodes[0].nodeValue = $A.get("$Label.c.B2C_PTP_Salutation");
                    var info2 = document.getElementById('capture_traditionalRegistrationBlank_form_item_registration_salutation_female_1');
                    info2.getElementsByTagName('label')[0].childNodes[1].nodeValue = $A.get("$Label.c.B2C_PTP_Ms");  
                    var info3 = document.getElementById('capture_traditionalRegistrationBlank_form_item_registration_salutation_male_0');
                    info3.getElementsByTagName('label')[0].childNodes[1].nodeValue = $A.get("$Label.c.B2C_PTP_Mr");
            	    console.log('test');
                   if(locale1 != 'uk_UA'){
                    var CaptureElement = document.getElementById('capture_traditionalRegistrationBlank_informationOptIn');
                    CaptureElement.nextSibling.data= $A.get("$Label.c.B2C_PTP_ConsentCheckbox");
                   }
                    document.getElementById("capture_traditionalRegistrationBlank_informationOptIn").onclick = function() {
                        philips.analytics.trackConversion ({
                        name:"interaction",
                        description:"service_promotion:checked"
                        });

                    }
                    if(locale1 != 'pl_PL'){
                        document.getElementById("invitationOptIn-check").onclick = function() {
                            philips.analytics.trackConversion ({
                                name:"interaction",
                                description:"special_invitation:checked"
                            });
                        }
                    }                    
                   document.getElementById("capture_traditionalRegistrationBlank_createAccountButton").onclick = function() {
                       philips.analytics.trackConversion ({
                            name:"interaction",
                            description:"user_registration"
                            });
                     if(document.getElementById("capture_traditionalRegistrationBlank_traditionalRegistration_emailAddressBlank").value == '')
                        {
                          console.log('email blank');
                            
                          component.set("v.Emailrequired",$A.get("$Label.c.B2C_PTP_EmailAddressValidation"));
                        }
                          else
                          {
                           console.log('email present');
                              document.getElementById("capture_traditionalRegistrationBlank_registration_emailAddressOrMobile").value = document.getElementById("capture_traditionalRegistrationBlank_traditionalRegistration_emailAddressBlank").value;
                          }
                      };
                }
            });
            
            janrain.events.onCaptureSessionFound.addHandler(function(result){
				if (window.console && window.console.log) console.log('onCaptureSessionFound');
			});
			janrain.events.onCaptureSessionNotFound.addHandler(function(result){
				if (window.console && window.console.log) console.log('onCaptureSessionNotFound');
			});
			janrain.events.onCaptureLoginSuccess.addHandler(function(result) {
				if (window.console && window.console.log) console.log('onCaptureLoginSuccess');
				alert('You have successfully logged in');
				janrain.capture.ui.modal.close();
			});
			janrain.events.onCaptureRegistrationSuccess.addHandler(function(result) {
                if (window.console && window.console.log) console.log('onCaptureRegistrationSuccess');				
                var strResult = JSON.stringify(result);
                console.log('strResult:'+strResult);
                helper.checkResponse(component, event, helper,strResult);
			janrain.capture.ui.modal.close();
			});
            janrain.events.onCaptureRegistrationSuccessNoLogin.addHandler(function(result) {
                if (window.console && window.console.log) console.log('in onCaptureRegistrationSuccessNoLogin');				
                var strResult = JSON.stringify(result);
                console.log('no login: 138'+strResult);
                helper.checkResponse(component, event, helper,strResult);
			janrain.capture.ui.modal.close();
			});
			janrain.events.onCaptureRenderComplete.addHandler(function(result) {
                
				var passwordResetFunc = function(redirectURIField) {
                    
					redirectURIField.value = communityurl;
				};
				var emailVerifyFunc = function(redirectURIField) {
					var emailVerifyURL = communityurl;
					redirectURIField.value = emailVerifyURL;
					janrain.settings.capture.redirectUri = emailVerifyURL;
				};
				var funcTable = {
					'emailAddressForm': emailVerifyFunc,
					'forgotPasswordForm': passwordResetFunc,
					'registrationForm': emailVerifyFunc,
					'registrationFormBlank': emailVerifyFunc,
					'resendVerificationForm': emailVerifyFunc,
					'resetPasswordForm': passwordResetFunc,
					'socialRegistrationForm': emailVerifyFunc,
					'socialRegistrationNoEmailFinishForm': emailVerifyFunc
				}
				for (var i in document.forms) {
					var form = document.forms[i];
					if (form.traditionalRegistration_passwordBlank) {
						form.traditionalRegistration_passwordBlank.onkeyup = updatePasswordRating;
					}
					if (form.newPassword) {
						form.newPassword.onkeyup = updatePasswordRating;
					}
					if (form.changePassword) {
						form.changePassword.onkeyup = updatePasswordRating;
					}
					if (funcTable[form.name] && form.redirect_uri) {
						funcTable[form.name](form.redirect_uri);
					}
				}
				if(result.screen === 'dataCollection'){
					janrain.capture.ui.modal.close();
				}
				updateLocale(result.screen);
			});
			janrain.capture.ui.registerFunction('passwordValidation', function(name, value) {
				return /([a-zA-Z].*[0-9._@$])|([0-9].*[a-zA-Z._@$])|([._@$].*[a-zA-Z0-9])/.test(value);
			});			
        	janrain.capture.ui.start();
		}
        janrainCaptureWidgetOnLoad();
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
    },
    
    checkResponse : function(component, event, helper,strResult){
      /*  philips.analytics.trackConversion ({
        name:"interaction",
        description:"user_registration"
        });*/

        console.log('no login: 207'+strResult);
        var strTypes = [];
        var inputElements = document.getElementsByClassName('productInterestsPTP');
        //Below changes done to include in new opt in US222864 @Rahul Sharma
        var locale1 = component.get("v.localeString");
        if(locale1 != 'pl_PL'){
         if(document.getElementById("invitationOptIn-check").checked == true){
            component.set("v.invitationOptIN",document.getElementById("invitationOptIn-check").value);
        }
        }
        console.log('no login: 214');
        //Change end here
        for(var i=0; inputElements[i]; i++){
            if(inputElements[i].checked){
                console.log(inputElements[i].value);
                strTypes.push(inputElements[i].value);
            }
        }
        var selectedType = component.get("v.selectedProductTypes");
        for(var i = 0; i < strTypes.length; i++){
            if(strTypes[i] != ""){
                if(i == 0){
                    selectedType = strTypes[i];
                }else{
                    selectedType +=';'+ strTypes[i];
                }
            }
        }
        console.log('selectedType :'+selectedType);
        //component.set("v.selectedProductTypes", selectedType);
        console.log('in checkResponse');    
        var locale = component.get("v.locale");
        var action = component.get("c.processWidgetResponse");
                action.setParams({
                    strResponse: strResult,
                    strLocale : locale,
                    selectedProductTypes : selectedType,
                    invitationOptIn: component.get("v.invitationOptIN")
                });
        		action.setCallback(this, function(response) {
            	var state = response.getState();
                    console.log('state:'+state);
                if (state === "SUCCESS") {
                    //for sending omniture registration successfull
                   // philips.analytics.trackConversion({name: "user_registration"});
                  // philips.analytics.trackConversion({name:"interaction",
					//									description:"link:register"
					//									});
                    var strResponseValue = response.getReturnValue();
                    console.log('strResponseValue:'+strResponseValue);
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
        	$A.getCallback();
    },
    retrivePrivacyNoticeLink : function(component, event, helper, localeObj) {        
        console.log('in retrivePrivacyNoticeLink:'+localeObj);
        var action = component.get("c.getPrivacyNoticeLink");
        action.setParams({
            "strLocale" : localeObj
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {    
                component.set("v.localeObj", response.getReturnValue());
                console.log('**:'+JSON.stringify(response.getReturnValue()));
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
    }
    
})