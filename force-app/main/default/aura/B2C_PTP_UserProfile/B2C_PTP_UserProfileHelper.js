({
    retrieveUserProfileInfo : function(component, event, helper) {
        var params = { compId: "c:B2C_PTP_UserProfile" },
            urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : '',
            localeObj = locale
        helper.retrivePrivacyNoticeLink(component, event, helper,localeObj);
        console.log('val is-->'+localeObj);
        // Changes done to get UUID of dummy user @ Rahul Sharma US276541
        var dummyUserUUID = component.get("v.dummyUserUUID");
     //   console.log("**12" + dummyUserUUID);
        var userObj = component.get("v.userObj");  
        var dummyLoggedInUser = component.get("v.loginForEnlistWrapper");
        //console.log("**12 dummy user " + JSON.stringify(dummyLoggedInUser));
        var userUUID;
        var strfle;
        if(userObj != null && userObj.UserType == 'CspLitePortal'){
            userUUID = userObj.FederationIdentifier;
            strfle=userObj.FirstName+userObj.LastName+userObj.Email;
			 /*console.log('userFLE '+strfle);
             console.log('userUUID'+userUUID);
           console.log('user '+JSON.stringify(userObj));*/
        }
        else if(dummyLoggedInUser != null){
            userUUID = dummyLoggedInUser.strUUID;
            
         if(!dummyLoggedInUser.japanLocale)
            {
           if(dummyLoggedInUser.LastNameNull&&dummyLoggedInUser.FirstNameNull)
            {
			  strfle=$A.get("$Label.c.B2C_PTP_FirstNameUnavailable")+$A.get("$Label.c.B2C_PTP_LastNameUnavailable")+dummyLoggedInUser.strEmailId;
            }
            else if(dummyLoggedInUser.LastNameNull&&!dummyLoggedInUser.FirstNameNull)
            {
               strfle=dummyLoggedInUser.strUserName.replace(/\s+/g, '')+$A.get("$Label.c.B2C_PTP_LastNameUnavailable")+dummyLoggedInUser.strEmailId;
            }
		    else if(!dummyLoggedInUser.LastNameNull&&dummyLoggedInUser.FirstNameNull)
            {
               strfle=$A.get("$Label.c.B2C_PTP_FirstNameUnavailable")+dummyLoggedInUser.strUserName.replace(/\s+/g, '')+dummyLoggedInUser.strEmailId;
            }
			else{
                
				strfle=dummyLoggedInUser.strUserName.replace(/\s+/g, '')+dummyLoggedInUser.strEmailId;				
			}
            }else
            {
                             if(dummyLoggedInUser.LastNameNull&&dummyLoggedInUser.FirstNameNull)
            {
                strfle=$A.get("$Label.c.B2C_PTP_FirstNameUnavailable")+$A.get("$Label.c.B2C_PTP_LastNameUnavailable")+dummyLoggedInUser.strEmailId;
            }
            else if(dummyLoggedInUser.LastNameNull&&!dummyLoggedInUser.FirstNameNull)
            {
                strfle=dummyLoggedInUser.strUserName.replace(/\s+/g, '')+$A.get("$Label.c.B2C_PTP_LastNameUnavailable")+dummyLoggedInUser.strEmailId;
            }
            else if(!dummyLoggedInUser.LastNameNull&&dummyLoggedInUser.FirstNameNull)
            {
                   strfle=$A.get("$Label.c.B2C_PTP_FirstNameUnavailable")+dummyLoggedInUser.strUserName.replace(/\s+/g, '')+dummyLoggedInUser.strEmailId;
            }
            else{
                        strfle=dummyLoggedInUser.ogstrUserName.replace(/\s+/g, '')+dummyLoggedInUser.strEmailId;				
             } 
            }
        /* console.log('DUMMY userUUID'+userUUID);
          console.log('DUMMY user FLE '+strfle);
            console.log('user '+JSON.stringify(userObj));
             console.log(' DUMMY user '+JSON.stringify(dummyLoggedInUser));*/
        }
        
        var action = component.get("c.fetchProfile_JanrainInfo");
        if(userObj.UserType == 'CspLitePortal')
        {    
        	action.setParams({ strUUID : userObj.FederationIdentifier,
                              strFLE:strfle
                             });
        }
        else 
        {
			action.setParams({ strUUID : userUUID,
                             strFLE:strfle});
        }
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") { 
                component.set("v.profileInfo", response.getReturnValue());
                var profileInfoObj = component.get("v.profileInfo");
                var countryCode = component.get("v.profileInfo.countryCode");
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
                if(profileInfoObj != null && profileInfoObj.salutation != null){
                    if(profileInfoObj.salutation == 'Female' || profileInfoObj.salutation == 'female'){
                        component.set("v.profileInfo.Female", true);
                        component.set("v.profileInfo.Male", false);                        
                    }else if(profileInfoObj.salutation == 'Male' || profileInfoObj.salutation == 'male'){
                        component.set("v.profileInfo.Male", true);
                        component.set("v.profileInfo.Female", false);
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
    fetchUserCountry : function(component, event, helper, accountObj) {
        var trilliumAddressWrap = component.get("v.trilliumAddressWrap");
        var action = component.get("c.getUserCountry");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") { 
                var responseVar = response.getReturnValue();
                var countryvalue = responseVar.ShippingCountryCode;
                var statevalue = responseVar.ShippingStateCode;
              
                trilliumAddressWrap.strCountry = countryvalue;
                trilliumAddressWrap.strState = statevalue;
                component.set("v.userCountry",countryvalue);
                component.set("v.trilliumAddressWrap", trilliumAddressWrap);
                //get the country-state dependency
                helper.getCountryStateDependency(component, event, helper, countryvalue);
            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        Console.log("Error message 30: " +
                                    errors[0].message);
                    }
                } else {
                    Console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    getCountryStateDependency : function(component, event,helper, selectedCountry){   
        var action = component.get("c.fetchCountryStateDependency");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") { 
                var responseVar = response.getReturnValue();
                component.set("v.countryStateDependency", responseVar);
                helper.onCountryChange(component, event,helper, selectedCountry, responseVar);
            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        Console.log("Error message 30: " +
                                    errors[0].message);
                    }
                } else {
                    Console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    setLocale: function(component, event) {
        var strUrl = location.search,
            strLocale,
            strUrlArray = strUrl.indexOf('?') !== -1 ? strUrl.split('?') : null;
        if (strUrlArray != null) {
            strUrl = strUrlArray[1];
            strUrlArray = strUrl.split('&');
            for (var i = 0; i < strUrlArray.length; i++) {

                var newstrArray = strUrlArray[i].split('=');
                if (newstrArray[0] == 'locale') {
                    component.set("v.locale", newstrArray[1]);
                }
                if (newstrArray[0] == 'language') {
                    if(newstrArray[1] == 'cy')
                    {
                    component.set("v.language", 'en_US');   
                    }
                    else
                    {
                    component.set("v.language", newstrArray[1]);
                	} 
                }
            }
        }
    },
    validateFormFields : function(component, event) {        
        var filedAuraId = event.getSource().getLocalId(),
            fieldId = component.find(filedAuraId),
            fieldValue,
            // pwdPattern = new RegExp("^(^(?=.*[A-Za-z])(?=.*[0-9])|^(?=.*[A-Za-z])(?=.*[@_.$])|^(?=.*[0-9])(?=.*[@_.$]))(?=.{8,})"),
            phonePattern = new RegExp("^[0-9]+$"),
            errorMessage = '',
            validateClass = '';
        if(filedAuraId == 'mobileCountry' && filedAuraId == 'mobileId'){
            fieldValue = fieldId.get("v.value");
        }
        
        switch (filedAuraId) {
            case "mobileCountry":
                if (!phonePattern.test(fieldValue)) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_PhoneNoValidation");
                    
                   
                }
                break;
            case "mobileId":
                if (!phonePattern.test(fieldValue)) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_PhoneNoValidation");
                }
                break;
            default:
                errorMessage = null;
        }
        if (filedAuraId == 'firstname' && filedAuraId == 'lastname'){
            fieldValue = fieldId.get("v.value");
        }
        switch (filedAuraId) {
            case "lastName":
                errorMessage = (!fieldValue) ? $A.get("$Label.c.B2C_PTP_LastnameValidation") : null;
                break;
            case "firstName":
                errorMessage = (!fieldValue) ? $A.get("$Label.c.B2C_PTP_FirstnameValidation") : null;
                break;
            
        
            default:
                errorMessage = null;
        }
        if (errorMessage) {
            fieldId.set("v.errors", [{message:errorMessage}]);
            $A.util.removeClass(fieldId, 'capture_validated');
            $A.util.addClass(fieldId, 'capture_error');            
            component.set("v.isInputValid", false);
        } else{
            fieldId.set("v.errors", null);
            $A.util.removeClass(fieldId, 'capture_error');
            $A.util.addClass(fieldId, 'capture_validated');
        }
    } ,
    updateProfileInfo : function(component, event, helper) {
        console.log('***updateProfileInfo');
        
        var mobileCountry    	 = component.find("mobileCountry"),
            mobileCountryVal     = mobileCountry.get("v.value"),
            mobileID        = component.find("mobileId"),
            mobileIdVal     = mobileID.get("v.value"),
            buttonId = event.getSource().getLocalId(),
            isValid      = true;
        
        //var countryCode = component.get("v.mobileCountry");
        //var mobileNumber = component.get("v.mobileNumber");        
        component.set("v.showSuccessMessage", false);
        /*if(mobileNumber != null && mobileNumber != 'undefined' && countryCode != null && countryCode != 'undefined'){
        var mobile = countryCode.concat(mobileNumber);
        component.set("v.profileInfo.mobile", mobile);
        component.set("v.profileInfo.phoneCode", countryCode);
        }*/
        var profileInfo = component.get("v.profileInfo");
        console.log('profileInfo 126:'+JSON.stringify(profileInfo));
        if(isValid == true){
            
            if(buttonId == 'AddressDetailUpdate' && component.get("v.selectedCountryError") == true ){
                 var CountrySelctr = component.find("countryPicklist");
                $A.util.removeClass(CountrySelctr, 'has_error');
                isValid = false;
            }
            if(buttonId == 'contactUpdate' ){
                if (isNaN(mobileCountryVal) || mobileCountryVal.includes("+")) {
                    isValid = false;
                    mobileCountry.set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_PhoneNoValidation")}]);
                    $A.util.addClass(mobileCountry, 'capture_error');
                }else{
                    console.log('134:'+mobileCountryVal);
                    component.set("v.profileInfo.phoneCode", mobileCountryVal);
                }
                if(typeof mobileIdVal === 'undefined'){
                  component.set("v.profileInfo.mobile", "");
                }else{
                    if (isNaN(mobileIdVal) || mobileIdVal.includes("+")) {
                        isValid = false;
                        mobileID.set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_PhoneNoValidation")}]);
                        $A.util.addClass(mobileID, 'capture_error');
                    }else{
                        console.log('143:'+mobileIdVal);
                        component.set("v.profileInfo.mobile", mobileIdVal);
                    } 
                }
        	}
            //email fields
            var email        = component.find("newEmail"),
            emailVal     = email.get("v.value"),
            cnfEmailAddress = component.find("cnfEmail"),
            cnfEmailAddressVal = cnfEmailAddress.get("v.value"),
            emailPattern = /^[_a-zA-Z0-9-]+(\.[_a-zA-Z0-9-]+)*@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)*(\.[a-zA-Z]{2,4})$/;
            
            if(buttonId == 'EmailUpdate' ){
                //check email fields
                if(!emailVal){
                    isValid = false;
                    email.set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_EmailAddressValidation")}]);
                }else if(emailVal.length < 3) {
                    isValid = false;
                    email.set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_Email3CharactersValidation")}]);
                } else if (!emailVal.match(emailPattern)) {
                    isValid = false;
                    email.set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_EmailFormatValidation")}]);
                }else{
                    console.log('165 emailVal:'+emailVal);
                    component.set("v.profileInfo.newEmail", emailVal);
                }
                
                if(!cnfEmailAddressVal){
                    isValid = false;
                    cnfEmailAddress.set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_EmailAddressValidation")}]);
                }else if (emailVal != cnfEmailAddressVal) {
                    isValid = false;
                    cnfEmailAddress.set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_EmailAddMatchValidation")}]);
                }               
            }
            //password fields
            if(buttonId == 'PasswordUpdate' ){
                var pwd          = component.find("pwd"),
                pwdVal       = pwd.get("v.value"),
                pwdPattern = new RegExp("^(^(?=.*[A-Za-z])(?=.*[0-9])|^(?=.*[A-Za-z])(?=.*[@_.$])|^(?=.*[0-9])(?=.*[@_.$]))(?=.{8,})"),
                pwdCnf       = component.find("cnfpwd"),
                pwdCnfVal    = pwdCnf.get("v.value"),
                newPwd = component.find("newpwd"),
                newPwdVal       = newPwd.get("v.value");
                    
                if (!pwdVal) { 
                    isValid = false;
                    pwd.set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_PasswordValidation")}]);
                } else if (!pwdPattern.test(pwdVal)) {
                    isValid = false;
                    pwd.set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_PasswordPattern")}]);
                }
                
                if (!newPwdVal) { 
                    isValid = false;
                    newPwd.set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_PasswordValidation")}]);
                } else if (!pwdPattern.test(newPwdVal)) {
                    isValid = false;
                    newPwd.set("v.errors", [{message:$A.get("$Label.c.B2C_PTP_PasswordPattern")}]);
                }
                
                if(!pwdCnfVal){
                    isValid = false;
                    pwdCnf.set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_PasswordValidation")}]);
                } else if (pwdCnfVal != newPwdVal) {
                    isValid = false;
                    pwdCnf.set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_PasswordMatchValidation")}]);
                }
            }
                if(buttonId == 'PersonalDetailUpdate' ){
               
                var fname = component.find("firstName").get("v.value");      
                 var   lname = component.find("lastName").get("v.value");
				//var rradio1 = component.find("radio1").get("v.value");
 				//var rradio2 = component.find("radio2").get("v.value");

             if (fname==''|| fname==null) {
                    isValid = false;
                    component.find("firstName").set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_FirstnameValidation")}]);
                    $A.util.addClass(fname, 'capture_error');
                }else{
                    console.log('134:'+fname);
                    component.set("v.profileInfo.firstName",fname);
                }
           
                if (lname==''|| lname==null) {
                    isValid = false;
                    component.find("lastName").set("v.errors", [{message: $A.get("$Label.c.B2C_PTP_LastnameValidation")}]);
                    $A.util.addClass(lname, 'capture_error');
                }else{
                    console.log('143:'+lname);
                    component.set("v.profileInfo.lastName", lname);
                } 
                /* if (rradio1==null || rradio2==null) {
                    isValid = false;
                    component.find("radio1").set("v.errors", [{message: "Required"}]);
                    $A.util.addClass(rradio1, 'capture_error');
                    component.find("radio2").set("v.errors", [{message:"Required"}]);                    
                    $A.util.addClass(rradio2, 'capture_error');
                }else{
                    console.log('135:'+rradio1);
                    component.set("v.profileInfo.radio1",rradio1);
                    console.log('136:'+rradio2);                    
                    component.set("v.profileInfo.radio1",rradio2);
                }
                
                
                } */
            }
            }
        
        if(isValid == true){
            console.log('valid');
            component.set("v.exceptionMessage", null);        
            var Info = component.get("v.profileInfo");
            var strProfileInfo = JSON.stringify(Info);
            var buttonId = event.getSource().getLocalId();
            // Changes done to check usertype of the user to decide whether to update sfuser or not @ Rahul Sharma US276541
            var userObj = component.get("v.userObj");
            //console.log('Usertype' + userObj.UserType);
            if(userObj.UserType == 'CspLitePortal')
            {    
                var isDummyUser = false;
            }
            else 
            {
                 var isDummyUser = true;
            } 
            var action = component.get("c.update_JanrainInfo");
            action.setParams({ userProfileInfo : strProfileInfo,
                              strLocale : component.get("v.locale"),
                              countrycode : component.get("v.trilliumAddressWrap.strCountry"),
                              statecode : component.get("v.trilliumAddressWrap.strState"),
                              updateSectionString : buttonId,
                              isDummyUser : isDummyUser }); 
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") { 
                    if(response.getReturnValue() != null){
                        component.set("v.exceptionMessage", response.getReturnValue());
                    }
                    if(response.getReturnValue() == null){
                        component.set("v.showSuccessMessage", true);
                         if(component.get("v.profileInfo.lastName")!=null &&component.get("v.profileInfo.lastName")!='' &&component.get("v.profileInfo.lastName")!=$A.get("$Label.c.B2C_PTP_LastNameUnavailable")&&
                          component.get("v.profileInfo.firstName")!=null &&component.get("v.profileInfo.firstName")!='' &&component.get("v.profileInfo.lastName")!=$A.get("$Label.c.B2C_PTP_FirstNameUnavailable"))
                     {
                      var compEvent = component.getEvent("B2C_PTP_UserSync");
                      
                       if(component.get("v.locale") == 'ja_JP')   
                         compEvent.setParams({"LastNull" : false,"LastName":component.get("v.profileInfo.lastName"),"FirstNull" : false,"FirstName":component.get("v.profileInfo.firstName"),"UserName":component.get("v.profileInfo.lastName")+' '+component.get("v.profileInfo.firstName"),"japanLocale":true,"OGUserName":component.get("v.profileInfo.firstName")+' '+component.get("v.profileInfo.lastName")});
                       else
                        compEvent.setParams({"LastNull" : false,"LastName":component.get("v.profileInfo.lastName"),"FirstNull" : false,"FirstName":component.get("v.profileInfo.firstName"),"UserName":component.get("v.profileInfo.firstName")+' '+component.get("v.profileInfo.lastName"),"japanLocale":false,"OGUserName":component.get("v.profileInfo.firstName")+' '+component.get("v.profileInfo.lastName")});
                         
                      compEvent.fire();
                  
                     }
                    }
                    if( buttonId == 'deactivateSFUser'){
                        var label = $A.get("$Label.c.B2C_PTP_Logout_URL");	
        				window.location.replace(label);
                        //window.location.replace("https://b2csit-product-tester-program.cs20.force.com/Philips/secur/logout.jsp");
                    }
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
        }},
    retrivePrivacyNoticeLink : function(component, event, helper, localeObj) {        
        //console.log('in retrivePrivacyNoticeLink:'+localeObj);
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
    onCountryChange : function(component, event,helper, selectedCountry, countryStateDependency){
        var CountrySelctr = component.find("countryPicklist");
        $A.util.removeClass(CountrySelctr, 'has_error');
        
        component.set("v.selectedCountryError" , false);
        var loc = component.get("v.locale");
        var locArray = loc.split("_");
        if(	(locArray[1] == "RW" || locArray[1] == "SA") && (selectedCountry != "AE" && selectedCountry != "QA" && selectedCountry != "KW" && selectedCountry != "BH" && selectedCountry != "OM" && selectedCountry != "LB" && selectedCountry != "JO" && selectedCountry != "IQ" && selectedCountry != "SA" )){
            component.set("v.selectedCountryError" , true);
            $A.util.addClass(CountrySelctr, 'has_error');
        }
        if(locArray[1] != "RW" && locArray[1] != "SA" && locArray[1] != selectedCountry ){
            component.set("v.selectedCountryError" , true);
            $A.util.addClass(CountrySelctr, 'has_error');
        }
        var dependentStates;
        for(var i=0; i< countryStateDependency.length; i++){            
            if(countryStateDependency[i].strCountryCode == selectedCountry){
                dependentStates = countryStateDependency[i].selectOptionsWrapperList;
            }     
        }
        var options = [];
        options.push({
            'label' : '--None--',
            'value' : ''
        });
        if(dependentStates != null && dependentStates.length > 0){
            for(var i=0; i< dependentStates.length; i++){
                options.push({
                    'label' : dependentStates[i].picklable,
                    'value' : dependentStates[i].pickVal
                });
            }        
        }
        var statePicklist = component.find('statePicklist');
        statePicklist.set('v.options', options);
        var countryCode = component.get("v.profileInfo.countryCode");         
        component.set("v.showSuccessMessage", false);
        var customStatePicklistsetting = component.get("v.profileInfo.listStateEnabled");
         for (var i = 0; i < customStatePicklistsetting.length; i++) {
        if (customStatePicklistsetting[i].Name == selectedCountry){         
            var stateEnabled = customStatePicklistsetting[i].IsStateEnabled__c; 
            
            component.set("v.showStatePicklist", stateEnabled);
            break;
        }
        else{
               component.set("v.showStatePicklist", false);  
             }
         }
    },
     /*getAccountEditURL: function(component, event,helper,locale) {
    
        var action = component.get("c.udiAccountEditPage");    
       action.setParams({'locale':locale});
        action.setCallback(component, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var accountEditURL = response.getReturnValue();  
                component.set("v.AccUrl",accountEditURL.pageUrl);
                component.set("v.oldLogin",accountEditURL.oldLogin);
              
               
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
    }*/
    detectDevice: function(component, event){
   	 console.log("DETECT DEVICE");
        if(/iPad|iPhone|iPod/.test(navigator.userAgent) && !window.MSStream) {
           // alert(1);
            $A.util.addClass(component.find("UserProfilePage"),"iOSDevice");
            $A.util.removeClass(component.find("UserProfilePage"),"otherDevice");
        }else{
            //alert(2);
            $A.util.addClass(component.find("UserProfilePage"),"otherDevice");
            $A.util.removeClass(component.find("UserProfilePage"),"iOSDevice");
        }
	},
})