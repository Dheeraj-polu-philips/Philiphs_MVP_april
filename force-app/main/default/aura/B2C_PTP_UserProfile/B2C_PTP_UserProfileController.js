({
   /* handleAccountEdit:function(component, event, helper) { 
             var urlEvent = $A.get("e.force:navigateToURL");                
             urlEvent.setParams({ "url": component.get('v.AccUrl')});
             urlEvent.fire();
    }, */  
	fetchUserProfile : function(component, event, helper) {
        helper.detectDevice(component, event); // Added by Raju to detect iOS device
        //Added below to track user profile page
        /*var PageName = component.get("v.PageName");
      	document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
      	philips.analytics.trackAjax({
            pagename:PageName
        });*/
        var appEvent = $A.get("e.c:B2C_PTP_OmnitureEvent");
        var PageName = component.get("v.PageName");
        appEvent.setParams({
            "pageName" : PageName});
       // console.log('PageName1301=='+component.get("v.PageName"));
 
        appEvent.fire();
        //ends here
        var accountObj = component.get("v.accountObj");
        helper.retrieveUserProfileInfo(component, event, helper);
        helper.setLocale(component,event, helper);
        var trilliumAddressWrap = component.get("v.trilliumAddressWrap");
        
        trilliumAddressWrap = { 'strCountry': '','strPostalCode': '','strState': '','strCity': '','strHouseNumber' : '',
                                'strStreet': '','strCounty': '','strBorough': '','strFacility': ''};
        component.set("v.trilliumAddressWrap",trilliumAddressWrap);
        helper.fetchUserCountry(component, event, helper, accountObj);
      // helper.getAccountEditURL(component, event, helper);

	},
    changeTab: function(component, event, helper) {
        component.set("v.profileTab", event.target.getAttribute('data-tab-id'));
        component.set("v.showSuccessMessage", false);
    },
    deactivePofile : function(component, event, helper) {
        var errMsg = component.get("v.removeMsg");
        if (window.confirm(errMsg)) { 
        	helper.updateProfileInfo(component, event,helper);
        }
    }, 
    modelOpen : function(component, event, helper) {
        console.log('isnidekdkskds');
        var model = document.getElementById("info-modal-content");
        var modelBg = document.getElementById("info-modal-bg");
        model.classList.remove('slds-fade-in-close');
        modelBg.classList.remove('slds-fade-in-close');
        model.classList.add('slds-fade-in-open');
        modelBg.classList.add('slds-fade-in-open');
		console.log('isnidekdkskds');
            event.preventDefault();
    },
    modelClose: function(component, event, helper) {
        var model = document.getElementById("info-modal-content");
        var modelBg = document.getElementById("info-modal-bg");
        model.classList.remove('slds-fade-in-open');
        modelBg.classList.remove('slds-fade-in-open');
        model.classList.add('slds-fade-in-close');
        modelBg.classList.add('slds-fade-in-close');
    },
    updateDetails : function(component, event, helper) {
        helper.updateProfileInfo(component, event,helper);
    },     
    onSelectChange : function(component, event, helper) {
        var countryCode = component.get("v.profileInfo.countryCode");         
        component.set("v.showSuccessMessage", false);
        var customStatePicklistsetting = component.get("v.profileInfo.listStateEnabled");
         for (var i = 0; i < customStatePicklistsetting.length; i++) {
        if (customStatePicklistsetting[i].Name == countryCode){         
            var stateEnabled = customStatePicklistsetting[i].IsStateEnabled__c; 
            
            component.set("v.showStatePicklist", stateEnabled);
            break;
        }
        else{
               component.set("v.showStatePicklist", false);  
             }
         }
        
    
	},
    validateFormFields : function(component, event, helper) {
        console.log("Deep 2020: " + component.get("v.profileInfo"));
        component.set("v.isInputValid",true);
            var filedAuraId = event.getSource().getLocalId(),
        	fieldId = component.find(filedAuraId),
            fieldValue = fieldId.get("v.value"),
            emailPattern = /^[_a-zA-Z0-9-]+(\.[_a-zA-Z0-9-]+)*@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)*(\.[a-zA-Z]{2,4})$/,
           // phonePattern = new RegExp("^[0-9]+$"),
           phonePattern = /^[0-9]/,
            pwdPattern = new RegExp("^(^(?=.*[A-Za-z])(?=.*[0-9])|^(?=.*[A-Za-z])(?=.*[@_.$])|^(?=.*[0-9])(?=.*[@_.$]))(?=.{8,})"),
            errorMessage = '',
            validateClass = '';
        //fieldValue = fieldId.get("v.value")
        //fieldValue = filedAuraId == "mobileCountry"? locale == "ja_JP"?"81":fieldId.get("v.value"),

        // Changes done to rerender custom label @ Rahul Sharma US276541
        switch (filedAuraId) {
            case "newEmail":
                if (!fieldValue) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_EmailAddressValidation");
                } else if(fieldValue.length < 3) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_Email3CharactersValidation");
                } else if (!fieldValue.match(emailPattern)) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_EmailFormatValidation");
                }
                break;
            case "cnfEmail":
                var newEmail = component.find("newEmail").get("v.value");
                if (!fieldValue) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_EmailAddressValidation");
                } else if(fieldValue.length < 3) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_Email3CharactersValidation");
                } else if (!fieldValue.match(emailPattern)) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_EmailFormatValidation");
                } else if (newEmail != fieldValue) {
                	errorMessage = $A.get("$Label.c.B2C_PTP_EmailAddMatchValidation");
                }
                break;
            case "pwd":
                if (fieldValue == '' || fieldValue == ' ' || typeof fieldValue === 'undefined') { 
                    errorMessage = $A.get("$Label.c.B2C_PTP_PasswordValidation");
                } else if (!pwdPattern.test(fieldValue)) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_PasswordPattern");
                }
                break;
            case "newpwd":
                if (fieldValue == '' || fieldValue == ' ' || typeof fieldValue === 'undefined') { 
                    errorMessage = $A.get("$Label.c.B2C_PTP_PasswordValidation");
                } else if (!pwdPattern.test(fieldValue)) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_PasswordPattern");
                }
                break;
            case "cnfpwd":
                var pwdValue = component.find("newpwd").get("v.value");
                if (fieldValue == '' || fieldValue == ' ' || typeof fieldValue === 'undefined') { 
                    errorMessage = $A.get("$Label.c.B2C_PTP_PasswordValidation");
                } else if (pwdValue != fieldValue) {
                	errorMessage = $A.get("$Label.c.B2C_PTP_PasswordMatchValidation");
                }
                break;
            case "mobileCountry":  
                console.log('mobileValue: '+ fieldValue);
                if (isNaN(fieldValue) || fieldValue.includes("+") || typeof fieldValue === 'undefined') {
                    errorMessage = $A.get("$Label.c.B2C_PTP_PhoneNoValidation");
                    
                }
                break;
            case "mobileId":
                console.log('mobileValue: '+ fieldValue);
                if(typeof fieldValue === 'undefined'){
               
                }else{
                    if (isNaN(fieldValue) || fieldValue.includes("+")) {
                        errorMessage = $A.get("$Label.c.B2C_PTP_PhoneNoValidation");
                    }
                }
                break;
            case "lastName":
                
                if (fieldValue == '' || fieldValue == ' ' || typeof fieldValue === 'undefined') {
                    errorMessage = $A.get("$Label.c.B2C_PTP_LastnameValidation");
                }
                break;
                case "firstName":
                                           
                if (fieldValue == '' || fieldValue == ' ' || typeof fieldValue === 'undefined') {
                    errorMessage = $A.get("$Label.c.B2C_PTP_FirstnameValidation");
                }
                break;
            default:
                errorMessage = null;
        }
        if (errorMessage) {
            console.log('fieldId'+fieldId);
            fieldId.set("v.errors", [{message:errorMessage}]);
            component.set("v.isInputValid",false);
        } else{
         	fieldId.set("v.errors", null);
        }
    },
    validateFields : function(component, event, helper) 
    {   
     //   helper.validateFormFields(component, event);        
    } ,
    clearErrorMessages : function(component, event) {
        var filedAuraId = event.getSource().getLocalId(),
        	fieldId = component.find(filedAuraId);
        fieldId.set("v.errors", null);
        $A.util.removeClass(fieldId, 'capture_error');
    },    
    checkRadio1 : function(component, event, helper) 
    {
        component.set("v.profileInfo.Female", false);
        component.set("v.profileInfo.Male", true);   
    },
    checkRadio2 : function(component, event, helper) 
    {
        component.set("v.profileInfo.Female", true);
        component.set("v.profileInfo.Male", false);   
    },
    removeAccount : function(component, event, helper) {
     
      return confirm(!$Label.c.B2C_PTP_RemoveMsg);  
    },
    
    handleCountryChange : function(component, event,helper) {        
        var selectedCountry = event.getParam("changedCountry"); 
        
        var countryStateDependency = component.get("v.countryStateDependency");
        console.log('***in handleCountryChange'+JSON.stringify(countryStateDependency));
        helper.onCountryChange(component, event,helper, selectedCountry, countryStateDependency);
    }

})