({
    getTypePicklistVal: function(component, event) {
        var action = component.get("c.getPicklistSelectOptions");
        action.setParams({
            objectName: 'Case',
            fieldName: 'Type'
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var typeValues = response.getReturnValue();
                component.set("v.typeValues", typeValues);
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
    getProductTestVal: function(component, event) {
        var action = component.get("c.getProductTestPerCountry");
        action.setParams({ strLocale: component.get("v.locale") });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.productTestList", response.getReturnValue());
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
            }
        }
    },
    getSalutationPicklistVal: function(component, event) {
        var action = component.get("c.getPicklistSelectOptions");
        action.setParams({
            objectName: 'Case',
            fieldName: 'Salutation__c'
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var typeValues = response.getReturnValue();
                component.set("v.salutationValues", typeValues);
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
    validateInputs: function(component, event) {
        var qType = component.find("TypeList"),
            qTypeVal = qType.get("v.value"),
            lname = component.find("lastName"),
            lnameVal = lname.get("v.value"),
            fname = component.find("firstName"),
            fnameVal = fname.get("v.value"),
            email = component.find("email"),
            emailVal = email.get("v.value"),
            subject = component.find("subject"),
            subjectVal = subject.get("v.value"),
            comments = component.find("comments"),
            commentsVal = comments.get("v.value"),
            pattern = /^(([^<>()\[\]\\.,;:\s@"]+(\.[^<>()\[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/,
            cnfEmail = component.find("cnfemail"),
            cnfEmailVal = cnfEmail.get("v.value"),
            isValid = true;

        if (qTypeVal == '--None--') {
            isValid = false;
            qType.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_QuestionTypeValidation") }]);
        }
        if (subjectVal == '' || subjectVal == ' ' || subjectVal == undefined) {
            isValid = false;
            $A.util.addClass(subject, 'capture_error');
            subject.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_SubjectValidation") }]);
        }
        if (commentsVal == '' || commentsVal == ' ' || commentsVal == undefined) {
            isValid = false;
            $A.util.addClass(comments, 'capture_error');
            comments.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_CommentsValidation") }]);
        }
        if (lnameVal == '' || lnameVal == ' ' || lnameVal == undefined) {
            isValid = false;
            $A.util.addClass(lname, 'capture_error');
            lname.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_LastnameValidation") }]);
        }
		if (fnameVal == '' || fnameVal == ' ' || fnameVal == undefined) {
            isValid = false;
            $A.util.addClass(fname, 'capture_error');
            fname.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_FirstnameValidation") }]);
        }
        if (emailVal == '' || emailVal == ' ' || emailVal == undefined) {
            isValid = false;
            $A.util.addClass(email, 'capture_error');
            email.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_EmailAddressValidation") }]);
        } else if (emailVal.length < 3) {
            isValid = false;
            $A.util.addClass(email, 'capture_error');
            email.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_Email3CharactersValidation") }]);
        } else if (!emailVal.match(pattern)) {
            isValid = false;
            $A.util.addClass(email, 'capture_error');
            email.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_EmailFormatValidation") }]);
        }

        if (emailVal != cnfEmailVal) {
            isValid = false;
            $A.util.addClass(cnfEmail, 'capture_error');
            cnfEmail.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_EmailAddMatchValidation") }]);
        } else if (cnfEmailVal == '' || cnfEmailVal == ' ' || cnfEmailVal == undefined) {
            isValid = false;
            $A.util.addClass(cnfEmail, 'capture_error');
            cnfEmail.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_EmailAddressValidation") }]);
        }

        component.set("v.isCaseInputValid", isValid);
    },

    detectDevice: function(component, event){
   	 console.log("DETECT DEVICE");
        if(/iPad|iPhone|iPod/.test(navigator.userAgent) && !window.MSStream) {
           // alert(1);
            $A.util.addClass(component.find("contactSupport"),"iOSDevice");
            $A.util.removeClass(component.find("contactSupport"),"otherDevice");
        }else{
            //alert(2);
            $A.util.addClass(component.find("contactSupport"),"otherDevice");
            $A.util.removeClass(component.find("contactSupport"),"iOSDevice");
        }
	},
    //1302298 Start
    getPersonAccountDetails: function(component, event){
        var details = component.get("v.loginForEnlistWrapperNew");
        var strUUID = details.strUUID;
        var action = component.get("c.getAccountDetails");
        action.setParams({
            strUUID: strUUID
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var AccValues = response.getReturnValue();
                component.set("v.accountObj", AccValues);
                var userDetails = component.get("v.userObj");
                
                if(userDetails.UserType != 'CspLitePortal'){ 
                    if(AccValues.FirstName == '' || AccValues.FirstName == null || AccValues.FirstName == $A.get("$Label.c.B2C_PTP_FirstNameUnavailable")){
                        component.set("v.selectedFirstName","");
                        $A.util.removeClass(component.find("firstName"),"disabledCls");
                        component.find("firstName").set("v.disabled",false); 
                    }else{
                        component.set("v.selectedFirstName",AccValues.FirstName);
                        $A.util.addClass(component.find("firstName"),"disabledCls");
                        component.find("firstName").set("v.disabled",true); 
                    }
                    if(AccValues.LastName == '' || AccValues.LastName == null || AccValues.LastName == $A.get("$Label.c.B2C_PTP_LastNameUnavailable")){
                        component.set("v.selectedLastName","");
                        $A.util.removeClass(component.find("lastName"),"disabledCls");
                        component.find("lastName").set("v.disabled",false);
                    }else{
                        component.set("v.selectedLastName",AccValues.LastName);
                        $A.util.addClass(component.find("lastName"),"disabledCls");
                        component.find("lastName").set("v.disabled",true);
                    }
                    component.set("v.selectedEmail",AccValues.PersonEmail);
                    component.set("v.cnfEmailAddress",AccValues.PersonEmail);
                    component.find("email").set("v.disabled",true)
                    component.find("cnfemail").set("v.disabled",true);
                    $A.util.addClass(component.find("email"),"disabledCls");
                    $A.util.addClass(component.find("cnfemail"),"disabledCls");
                    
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
    //1302298 Start
})