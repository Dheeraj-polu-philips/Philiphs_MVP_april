({
    doInit: function (component, event, helper) {
        //component.set("v.isModalOpen", true);
        console.log('doinit');  
        var recordId = component.get("v.recordId");
        var action = component.get("c.getEscRec");
        action.setParams({
            "recordId": recordId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                if (response.getReturnValue() != null && response.getReturnValue() != "" && response.getReturnValue() != undefined) {
                    //component.set("v.email", response.getReturnValue().Customer_Email__c);             
                }
            }
        });
        $A.enqueueAction(action);
        helper.getEmailTemplateHelper(component, event);
        //helper.sendHeader(component, event);

    },


    sendMail: function (component, event, helper) {

        console.log('In Email Method');
        // when user click on Send button 
        // First we get all 3 fields values 	
       var getEmail = component.get("v.email");   
        var getCC = component.get("v.CC");             
        var msubject = component.get("v.subject");       
        var getbody = component.get("v.emailbody");      
        var recordId = component.get("v.recordId");

        console.log('msubject  ',msubject);
        console.log('getbody ',getbody);

        // check if Email field is Empty or not contains @ so display a alert message 
        // otherwise call call and pass the fields value to helper method 

        if ($A.util.isEmpty(getEmail) || !getEmail.includes("@")) {
            alert('Please Enter valid To Address');
            
        }
        else if ($A.util.isEmpty(getbody) || $A.util.isEmpty(msubject)) {
            alert('Please enter Subject and Email Body');
             
        }else {
           
        
        var action = component.get("c.sendEmailMethod");
        var templateId = component.get("v.templateIDs");
        action.setParams({
            'recordId': recordId,
            'ToAddress': getEmail,
            'ccAddress': getCC,
            'SubjectString': msubject,
            'bodystring': getbody,
            'templateId': templateId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            console.log(state);
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();  
                $A.get('e.force:refreshView').fire();
                    var toastEvent = $A.get("e.force:showToast");
               		toastEvent.setParams({
                    "title": "Success!",
                     "type" : "success",
                    "message": "The Email has been sent successfully"
                });
                toastEvent.fire();
                $A.enqueueAction(component.get('c.closeMessage'));
             
            }else
            {
            
                console.log('Error');
            }

        });
        $A.enqueueAction(action);
    }
    },

    onSelectEmailFolder: function (component, event, helper) {
        var folderId = event.target.value;
        component.set("v.folderId1", folderId);
        if (folderId != null && folderId != '' && folderId != 'undefined') {
            var emailfolderVSTemplateList = component.get("v.emailfolderVSTemplateList");
            var header=component.get("v.header");
            console.log('header');
            console.log(header);
            emailfolderVSTemplateList.forEach(function (element) {
                if (element.folderId == folderId) {
                    component.set("v.emailTemplateList", element.emailtemplatelist);
                }
            });
        } else {
            var temp = [];
            component.set("v.emailTemplateList", temp);
        }
    },

    onSelectEmailTemplate: function (component, event, helper) {
        var emailTempId = event.target.value;
        var emailbody = '';
        var emailSubject = '';
        component.set("v.templateIDs", emailTempId);
        if (emailTempId != null && emailTempId != '' && emailTempId != 'undefined') {
            var emailTemplateList = component.get("v.emailTemplateList");
            emailTemplateList.forEach(function (element) {
                if (element.emailTemplateId == emailTempId && element.emailbody != null) {
                   var str = element.emailbody.replaceAll(']]>', '');
                    emailbody = str;
                    emailSubject = element.emailSubject;
                    console.log(emailbody);
                }
            });
        }
        component.set("v.emailbody", emailbody);
        component.set("v.subject", emailSubject);

    },
    closeMessage: function (component, event, helper) {
        component.set("v.mailStatus", false);
        component.set("v.email", null);
        component.set("v.subject", null);
        component.set("v.emailbody", null);
        component.set("v.CC", null); 
        component.set("v.emailfolderVSTemplateList",[]);
        component.set("v.emailTemplateList",[]);
        $A.enqueueAction(component.get('c.doInit'));
     
    }


})