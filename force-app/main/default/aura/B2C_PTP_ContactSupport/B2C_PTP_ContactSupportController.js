({
    doInit : function(component,event,helper) {
        
        var facebookURL= $A.get("$Label.c.B2C_PTP_VF_Template_Case_Auto_Response_Facebook");
        component.set("v.socialURL1",facebookURL);
        var twitterURL= $A.get("$Label.c.B2C_PTP_VF_Template_Case_Auto_Response_Twitter");
        component.set("v.socialURL2",twitterURL);
        helper.detectDevice(component, event); // Added by Raju to detect iOS device
        helper.getTypePicklistVal(component,event);
        helper.setLocale(component,event);
        helper.getProductTestVal(component,event);
        helper.getSalutationPicklistVal(component,event);
        
        var details2=component.get("v.dummyUserName");
        var details=component.get("v.loginForEnlistWrapperNew");
       // var firstName01= details.firstName;
       
        var userDetails = component.get("v.userObj");
        //alert('userDetails>>>'+userDetails);

		// Commenting following code as EU7 business wants their Contact Form(Social Media) revert to Standard Contact Form
        /*
        var customLabelLocale = $A.get("$Label.c.B2C_PTP_ContactPage_Locale");
        var showContactActive = component.get("v.showContactActive");
        var locale = component.get("v.locale");
        var splitLocale = customLabelLocale.split(',');
        for(var i = 0; i < splitLocale.length; i++) {
            if(splitLocale[i] == locale){
                component.set("v.showContactActive",true);
                //showContactActive = 'True';
                break;
            }    
        }*/
        
        //alert(userDetails.UserType);
        if(userDetails != null)
        if(userDetails.UserType == 'CspLitePortal'){ //PTP approved loggedin user
            if(userDetails.FirstName == '' || userDetails.FirstName == null || userDetails.FirstName == $A.get("$Label.c.B2C_PTP_FirstNameUnavailable")){
                component.set("v.selectedFirstName","");
                $A.util.removeClass(component.find("firstName"),"disabledCls");
                component.find("firstName").set("v.disabled",false); 
            }else{
                component.set("v.selectedFirstName",userDetails.FirstName);
                $A.util.addClass(component.find("firstName"),"disabledCls");
                component.find("firstName").set("v.disabled",true); 
            }
            if(userDetails.LastName == '' || userDetails.LastName == null || userDetails.LastName == $A.get("$Label.c.B2C_PTP_LastNameUnavailable")){
                component.set("v.selectedLastName","");
                $A.util.removeClass(component.find("lastName"),"disabledCls");
                component.find("lastName").set("v.disabled",false);
            }else{
                component.set("v.selectedLastName",userDetails.LastName);
                $A.util.addClass(component.find("lastName"),"disabledCls");
                component.find("lastName").set("v.disabled",true);
            }
            component.set("v.selectedEmail",userDetails.Email);
            component.set("v.cnfEmailAddress",userDetails.Email);
            component.find("email").set("v.disabled",true)
            component.find("cnfemail").set("v.disabled",true);
            $A.util.addClass(component.find("email"),"disabledCls");
            $A.util.addClass(component.find("cnfemail"),"disabledCls");
            
            /*component.set("v.selectedEmail",userDetails.Email);
            component.set("v.selectedLastName",userDetails.LastName);
            component.set("v.selectedFirstName",userDetails.FirstName);
            component.set("v.cnfEmailAddress",userDetails.Email);
            
            component.find("firstName").set("v.disabled",true); 
            component.find("lastName").set("v.disabled",true);
            component.find("email").set("v.disabled",true)
            component.find("cnfemail").set("v.disabled",true);
            
            $A.util.addClass(component.find("firstName"),"disabledCls");
            $A.util.addClass(component.find("lastName"),"disabledCls");
            $A.util.addClass(component.find("email"),"disabledCls");
            $A.util.addClass(component.find("cnfemail"),"disabledCls");*/
        }//1302298 Start
        else if((userDetails.UserType == 'Standard' || userDetails.UserType == 'Guest') && (details == null || details == 'undefined' || details == '')){
                    component.find("firstName").set("v.disabled",false);
                    component.find("lastName").set("v.disabled",false); 
                    component.find("email").set("v.disabled",false); 
                    component.find("cnfemail").set("v.disabled",false); 
                    
                    $A.util.removeClass(component.find("firstName"),"disabledCls");
                    $A.util.removeClass(component.find("lastName"),"disabledCls");
                    $A.util.removeClass(component.find("email"),"disabledCls");
                    $A.util.removeClass(component.find("cnfemail"),"disabledCls");
                
                }
            else{
                helper.getPersonAccountDetails(component,event);
                //1302298 Start
        }
        
        //Added below to track contact page landing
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
    },
    createCaseRecord : function(component, event, helper) {
        philips.analytics.trackConversion ({
            name:"interaction",
            description:"button:contact_philips_submit"
        });
        var strUUID;
        helper.validateInputs(component, event);
        var loc = component.get("v.locale");
        if (loc == 'ar_RW')
        {
            loc = 'ar_SA';
        }        
        if(component.get("v.isCaseInputValid") == true){ 
            var waitingPanel = component.find("waitingPanel");
            $A.util.removeClass(waitingPanel, 'slds-hide');
            //1302298 Start
            var details = component.get("v.loginForEnlistWrapperNew");
            if(details != null && details != '')
            strUUID = details.strUUID;
            var action = component.get("c.saveCaseRecord");
            action.setParams({ strLocale : component.get("v.locale"),
                              selectedType : component.get("v.selectedType"),
                              selectedProductTest : component.get("v.selectedProductTest"),
                              selectedSubject : component.get("v.selectedSubject"),
                              selectedComment : component.get("v.selectedComment"),
                              selectedSalutation : component.get("v.selectedSalutation"),
                              selectedFirstName : component.get("v.selectedFirstName"),
                              selectedLastName : component.get("v.selectedLastName"),
                              strUUID : strUUID,
                              selectedEmail : component.get("v.selectedEmail")});
            //1302298 END
            action.setCallback(this, function(response) {
                var state = response.getState();
                var response = response.getReturnValue();
                if (response == "Thank you for your request. We have received your inquiry or your comment.") {
                    
                    $A.util.addClass(waitingPanel, 'slds-hide');
                    var appEvent = $A.get("e.c:B2C_PTP_RegistrationSuccessfulEvent");
                    appEvent.setParams({
                        "compid": "c:B2C_PTP_ContactUsSuccessfullyComponent"
                    });
                    appEvent.fire();
                }            
                
                else {
                    $A.util.addClass(waitingPanel, 'slds-hide');
                    component.set("v.Responsemessage", response);
                    console.log('response1:'+response);
                    var responseMsg = component.get("v.Responsemessage");
                    console.log('responseMsg:'+responseMsg);
                    $A.util.addClass(waitingPanel, 'slds-hide');
                    var modalContent = component.find("modalContent");
                    var modalBg = component.find("modalBg");
                    $A.util.removeClass(modalContent, "slds-fade-in-close");
                    $A.util.addClass(modalContent, "slds-fade-in-open");
                    $A.util.removeClass(modalBg, "slds-backdrop--close");
                    $A.util.addClass(modalBg, "slds-backdrop--open");
                }
            });        
            $A.enqueueAction(action);
        }
    },
    clearErrorMessages : function(component, event) {
        var filedAuraId = event.getSource().getLocalId(),
            fieldId = component.find(filedAuraId);
        fieldId.set("v.errors", null);
        $A.util.removeClass(fieldId, 'capture_error');
    },
    
    validateFields : function(component, event) {
        var filedAuraId = event.getSource().getLocalId(),
            fieldId = component.find(filedAuraId),
            emailPattern = /^(([^<>()\[\]\\.,;:\s@"]+(\.[^<>()\[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/,
            errorMessage = '',
            validateClass = '',
            fieldValue = fieldId.get("v.value");
        switch (filedAuraId) {
            case "TypeList":
                errorMessage = (!fieldValue || fieldValue == null || fieldValue == '--None--') ? $A.get("$Label.c.B2C_PTP_QuestionTypeValidation") : null;
                break;
            case "subject":
                errorMessage = (!fieldValue) ? $A.get("$Label.c.B2C_PTP_SubjectValidation") : null;               
                break;
            case "comments":
                errorMessage = (!fieldValue) ? $A.get("$Label.c.B2C_PTP_CommentsValidation") : null;
                break;
            case "lastName":
                errorMessage = (!fieldValue) ? $A.get("$Label.c.B2C_PTP_LastnameValidation") : null;
                break;
            case "firstName":
                errorMessage = (!fieldValue) ? $A.get("$Label.c.B2C_PTP_FirstnameValidation") : null;
                break; 
            case "email":
                if (!fieldValue) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_EmailAddressValidation");
                } else if(fieldValue.length < 3) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_Email3CharactersValidation");
                } else if (!fieldValue.match(emailPattern)) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_EmailFormatValidation");
                }
                break; 
            case "cnfemail":
                var emailValue = component.find("email").get("v.value");
                if (!fieldValue) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_EmailAddressValidation");
                }
                else if (emailValue != fieldValue) {
                    errorMessage = $A.get("$Label.c.B2C_PTP_EmailAddMatchValidation");
                }
        }
        if (errorMessage) {
            fieldId.set("v.errors", [{message:errorMessage}]);
            $A.util.removeClass(fieldId, 'capture_validated');
            $A.util.addClass(fieldId, 'capture_error');
        } else{
            fieldId.set("v.errors", null);
            $A.util.removeClass(fieldId, 'capture_error');
            $A.util.addClass(fieldId, 'capture_validated');
        }
    },
    onTypeChange : function(component, event) {
        component.set("v.warnings", null);
        var typeVal = component.find("TypeList").get("v.value");        
        typeVal = typeVal.trim();
        var warning = $A.get("$Label.c.B2C_PTP_NoOpenProductTests");
        var producTests = component.get("v.productTestList");
        if( typeVal == 'Current product test'){
            component.set("v.displayProductTest", true);
            if(producTests.length <= 0){
                component.set("v.displayProductTest", false);
                component.set("v.warnings", warning);
            }
        }else{
            component.set("v.displayProductTest", false);
        }
    },
    modelClose : function(component, event, helper) {
        var modalContent = component.find("modalContent"),
            modalBg = component.find("modalBg");
        $A.util.removeClass(modalContent, "slds-fade-in-open");
        $A.util.addClass(modalContent, "slds-fade-in-close");
        $A.util.removeClass(modalBg, "slds-backdrop--open");
        $A.util.addClass(modalBg, "slds-backdrop--close");
    },
})