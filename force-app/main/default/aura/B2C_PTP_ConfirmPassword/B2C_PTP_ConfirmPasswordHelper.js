({
	    loadfunction : function(component, event, helper) {
        var janrain = window.janrain || {};
        janrain.ready = true;    
        janrain.settings.capture.flowName = 'signInGlobal';
        janrain.settings.capture.clientId = $A.get("$Label.c.B2C_PTP_Janrain_Client_Id"); 
        janrain.settings.capture.appId = $A.get("$Label.c.B2C_PTP_Janrain_App_Id");
        var locale1 = component.get("v.localeString");
        if(locale1 == 'ru_RU')
        {
            janrain.settings.capture.captureServer=$A.get("$Label.c.B2C_PTP_Janrain_Capture_Server_RU"); 
        }
        else
        {
        	janrain.settings.capture.captureServer=$A.get("$Label.c.B2C_PTP_Janrain_Capture_Server");
        }
        janrain.settings.capture.flowVersion = 'HEAD';
        var language = component.get("v.language");
        console.log('**Locale string :'+locale1);
        var communitybaseurl = $A.get("$Label.c.B2C_PTP_Dummy_Logout_URL");
        var communityurl = communitybaseurl+'?language='+language+'&locale='+locale1;
        janrain.settings.capture.redirectUri = communityurl;
        janrain.settings.capture.screenToRender = 'resetPasswordRequestCode';
		//janrain.settings.capture.stylesheets = ['styles/philips.css'];
		janrain.settings.capture.confirmModalClose = '';
		janrain.settings.capture.modalCloseHtml = '<span class="janrain-icon-16 janrain-icon-ex2"><\/span>';
		janrain.settings.capture.modalBorderColor = '#ffffff';
		janrain.settings.capture.noModalBorderInlineCss = true;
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
        var locale1 = component.get("v.localeString");
        var language = component.get("v.language");
        console.log('**Locale string :'+locale1);
		janrain.settings.language = getCookie('lang');
		if (!janrain.settings.language) {
            var localenew = component.get("v.locale");
            localenew = localenew.replace('_','-');
			janrain.settings.language = localenew;
		}
		
		window.janrainCaptureWidgetOnLoad = function () {
            
            janrain.events.onProviderLoginToken.addHandler(function(result){
				if (result && result.janrainWidgetParameters && result.janrainWidgetParameters.provider) {
					loggedInProvider = result.janrainWidgetParameters.provider;
				}
			});
			console.log('inside 162');
			/*janrain.events.onReturnExperienceFound.addHandler(function(result) {
				if (window.console && window.console.log) console.log('return experience', result);
			});*/

			janrain.events.onCaptureSessionFound.addHandler(function(result){
				if (window.console && window.console.log) console.log('onCaptureSessionFound')
			});
			janrain.events.onCaptureSessionNotFound.addHandler(function(result){
				if (window.console && window.console.log) console.log('onCaptureSessionNotFound');
			});
			janrain.events.onCaptureLoginSuccess.addHandler(function(result) {
				if (window.console && window.console.log) console.log('onCaptureLoginSuccess');
				janrain.capture.ui.modal.close();
				alert('You have successfully logged in');
			});
			/*janrain.events.onCaptureServerValidationFailed.addHandler(function(result) {
				if (window.console && window.console.log) console.log('onCaptureServerValidationFailed', result);
			})
			janrain.events.onCaptureError.addHandler(function(result) {
				if (window.console && window.console.log) console.log('onCatpureError', result);
			})*/
			janrain.events.onCaptureRegistrationSuccess.addHandler(function(result) {
				if (window.console && window.console.log) console.log('onCaptureRegistrationSuccess');
				janrain.capture.ui.modal.close();
			});
			/*janrain.events.onCaptureFederateLogin.addHandler(function(result) {
				if (window.console && window.console.log) console.log('onCaptureFederateLogin', result);
			});*/
			janrain.events.onCaptureEmailSent.addHandler(function() {
				janrain.capture.ui.endCaptureSession();
			});
			janrain.events.onCaptureRenderComplete.addHandler(function(result) {
				var passwordResetFunc = function(redirectURIField) {
                    var communitybaseurl = $A.get("$Label.c.B2C_PTP_Dummy_Logout_URL");
        			var communityurl = communitybaseurl+'?language='+language+'&locale='+locale1;
					redirectURIField.value = communityurl;
				};
				var emailVerifyFunc = function(redirectURIField) {
					var emailVerifyURL = '';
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
        
    }
})