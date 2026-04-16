({
	myAction : function(component, event, helper) {
		
	} ,
    changeNavigation: function(component, event, helper) {             
        console.log('In changeNavigation');     
        compId = 'c:B2C_PTP_LoginForm';
        var appEvent = $A.get("e.c:B2C_PTP_HowItWorksComponentEvent");
         appEvent.setParams({            
            "compid": compId
        });
        appEvent.fire();
        console.log('Event Fired'); 
    },
    handlelocale : function(component, event, helper){      
        
         //Omniture
        var appEvent = $A.get("e.c:B2C_PTP_OmnitureEvent");
        var PageName = component.get("v.PageName");
        appEvent.setParams({
            "pageName" : PageName});
        appEvent.fire();
        
        var params = { compId: "c:B2C_PTP_EmailVerified" },
            urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : '',
            page,id;
        component.set("v.locale", locale);
        
        
        var janrain = window.janrain || {};
        janrain.ready = true;
        janrain.settings.capture.clientId = 'gjbutsh4ncbj49ztg63992t8pq6s3fpr'; 
        janrain.settings.capture.appId = 'hffxcm638rna8wrxxggx2gykhc';
        janrain.settings.capture.captureServer='https://philips.janraincapture.com/';
        janrain.settings.capture.flowVersion = 'HEAD';
        // Capture custom settings
		janrain.settings.capture.flowName = 'signIn';
        janrain.settings.capture.screenToRender = 'verifyEmail';
        janrain.settings.capture.confirmModalClose = '';
        janrain.settings.capture.modalCloseHtml = '<span class="janrain-icon-16 janrain-icon-ex2"><\/span>';
        janrain.settings.capture.modalBorderColor = '#7AB433';
        janrain.settings.capture.noModalBorderInlineCss = true;

        
        janrain.settings.language = getCookie('lang');
		if (!janrain.settings.language) {
            locale = locale.replace('_','-');
            janrain.settings.language = locale;
		}
        
        window.janrainCaptureWidgetOnLoad = function () {
            janrain.events.onCaptureEmailVerificationSuccess.addHandler(function(result) {
                console.log("email verification complete");
                console.log(result);
                janrain.capture.ui.postCaptureForm("welcomeEmailForm");    
            });

            janrain.capture.ui.start();
        };
        janrainCaptureWidgetOnLoad();
             

   }
})