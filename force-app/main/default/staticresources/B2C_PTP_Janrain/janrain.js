// Capture custom settings
	janrain.settings.capture.flowName = 'signIn';
	janrain.settings.capture.screenToRender = 'traditionalRegistrationBlank';
	janrain.settings.capture.stylesheets = ['styles/philips.css'];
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
		janrain.settings.language = 'it-IT';
	}

	function janrainCaptureWidgetOnLoad() {
		var langSelElem = document.getElementById('select_language');
		for (var i = 0; i < langSelElem.options.length; i++) {
			if (langSelElem.options[i].value == janrain.settings.language) {
				langSelElem.selectedIndex = i;
				continue;
			}
		}

		janrain.events.onCaptureSessionFound.addHandler(function(result){
			if (window.console && window.console.log) console.log('onCaptureSessionFound')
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
			alert('You have successfully logged in');
			janrain.capture.ui.modal.close();
		});
		janrain.events.onCaptureRenderComplete.addHandler(function(result) {
			var passwordResetFunc = function(redirectURIField) {
				redirectURIField.value = 'http://' + window.location.hostname + '/philips-dev/reset-password.html?foo=1&bar=baz';
			};
			var emailVerifyFunc = function(redirectURIField) {
				var emailVerifyURL = 'http://' + window.location.hostname + '/philips-dev/verify-email.html?foo=1&bar=baz';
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