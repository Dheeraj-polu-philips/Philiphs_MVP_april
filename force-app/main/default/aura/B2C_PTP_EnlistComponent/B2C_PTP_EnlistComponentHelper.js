({
    retrieveProductTest : function(component, event, helper) {
        var waitingPanel = component.find("waitingPanel");
        $A.util.removeClass(waitingPanel, 'slds-hide');
        var productTestId;                
       var testnumber = component.get("v.testnumber");
        var testId = component.get("v.testId");
        if(productTestId == null){
            if(testId != null)
            {	
                productTestId = testId;
            }
            else
            {
                productTestId = testnumber;    
            }
          }         
        var action = component.get("c.getSelectedPTEnlistRecord");
        action.setParams({ productTestRecId : productTestId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") { 
                component.set("v.ProductTestWrapper", response.getReturnValue());
                console.log('24'+JSON.stringify(response.getReturnValue()));
                var productTestObj = response.getReturnValue();
                var ptId = productTestObj.strId;
               //var ProductTestCountry = productTestObj.ProductTestCountry;
                var ptStatus = productTestObj.strStatus;
                var recType = productTestObj.redTypeName;
                component.set("v.ProductType", recType);
              
                //component.find("countryId1").set("v.value",ProductTestCountry);// US 1197569 
               
                if(ptStatus != 'Enlistment Open')
                {
                   	if(recType == 'Campaign Product')
                    {
                   		component.set("v.enlistClosed",false);
                    }
                    else
                    {
                         if(ptStatus != 'Draft')
                      component.set("v.enlistClosed",true);  
                    }
                }
                if(testnumber != null)
                {
                   component.set("v.testId",ptId); 
                }
                //added below for product test name
                var ptname = productTestObj.strName;
                component.set("v.prdtTestName",ptname);
                $A.createComponent(
                    "c:B2C_PTP_BreadCrumbComponent",
                    {
                        "pageName" : "EnlistPage",
                        "productTestName" : productTestObj.strName,
                        "productTestId" : productTestObj.strId
                    },
                    function(breadCrumb){
                        if (component.isValid()) {
                            var myPage = component.find("breadCrumbDiv");
                            myPage.set("v.body", breadCrumb);
                        }
                    }
                );
                $A.util.addClass(waitingPanel, 'slds-hide');
            }            
            else if (state === "INCOMPLETE") {
                // do something
            }            
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        console.log('error---'+error);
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
                if (newstrArray[0] == 'testNumber') {
                    component.set("v.testnumber", newstrArray[1]);
                }
                if (newstrArray[0] == 'cu') {
                    var cu = newstrArray[1];
                    if(cu!= undefined)
                    {
                        var cuID = cu.substring(9,24);
                        component.set("v.cuID", cuID);
                        console.log('cuID'+cuID);
                    }
                }
                if (newstrArray[0] == 'language') {
                    if(newstrArray[1] == 'cy')
                    {
                        component.set("v.language", 'en_US'); 
                    }  
                    else{
                        component.set("v.language", newstrArray[1]);
                    }
                    
                }
            }
        }
    },
    retrieveUserInfo : function(component, event, helper) {
        var loggedInUser = component.get("v.userObj");
        var dummyLoggedInUser = component.get("v.loginForEnlistWrapper");
        var userUUID;
        var strFLE;
        if(loggedInUser != null && loggedInUser.UserType == 'CspLitePortal'){
            userUUID = loggedInUser.FederationIdentifier;
            strFLE=loggedInUser.FirstName+loggedInUser.LastName+loggedInUser.Email;
			 /*console.log('userFLE '+strFLE);
             console.log('userUUID'+userUUID);
            console.log('user '+JSON.stringify(loggedInUser));*/
        }else if(dummyLoggedInUser != null){
            userUUID = dummyLoggedInUser.strUUID;
                      if(!dummyLoggedInUser.japanLocale)
            {
             if(dummyLoggedInUser.LastNameNull&&dummyLoggedInUser.FirstNameNull)
            {
                strFLE=$A.get("$Label.c.B2C_PTP_FirstNameUnavailable")+$A.get("$Label.c.B2C_PTP_LastNameUnavailable")+dummyLoggedInUser.strEmailId;
            }
            else if(dummyLoggedInUser.LastNameNull&&!dummyLoggedInUser.FirstNameNull)
            {
                strFLE=dummyLoggedInUser.strUserName.replace(/\s+/g, '')+$A.get("$Label.c.B2C_PTP_LastNameUnavailable")+dummyLoggedInUser.strEmailId;
            }
            else if(!dummyLoggedInUser.LastNameNull&&dummyLoggedInUser.FirstNameNull)
            {
                    strFLE=$A.get("$Label.c.B2C_PTP_FirstNameUnavailable")+dummyLoggedInUser.strUserName.replace(/\s+/g, '')+dummyLoggedInUser.strEmailId;
            }
            else{
                        strFLE=dummyLoggedInUser.strUserName.replace(/\s+/g, '')+dummyLoggedInUser.strEmailId;				
             }
            }
            else{
                            if(dummyLoggedInUser.LastNameNull&&dummyLoggedInUser.FirstNameNull)
            {
                strFLE=$A.get("$Label.c.B2C_PTP_FirstNameUnavailable")+$A.get("$Label.c.B2C_PTP_LastNameUnavailable")+dummyLoggedInUser.strEmailId;
            }
            else if(dummyLoggedInUser.LastNameNull&&!dummyLoggedInUser.FirstNameNull)
            {
                strFLE=dummyLoggedInUser.strUserName.replace(/\s+/g, '')+$A.get("$Label.c.B2C_PTP_LastNameUnavailable")+dummyLoggedInUser.strEmailId;
            }
            else if(!dummyLoggedInUser.LastNameNull&&dummyLoggedInUser.FirstNameNull)
            {
                    strFLE=$A.get("$Label.c.B2C_PTP_FirstNameUnavailable")+dummyLoggedInUser.strUserName.replace(/\s+/g, '')+dummyLoggedInUser.strEmailId;
            }
            else{
                        strFLE=dummyLoggedInUser.ogstrUserName.replace(/\s+/g, '')+dummyLoggedInUser.strEmailId;				
             } 
            }
          
           /* console.log('DUMMY userUUID'+userUUID);
            console.log('DUMMY user FLE '+strFLE);
            console.log('user '+JSON.stringify(loggedInUser));
            console.log(' DUMMY user '+JSON.stringify(dummyLoggedInUser));*/
        }
        var action = component.get("c.getJanrainUserInfo");   
      
        action.setParams({ strUUID : userUUID,
                          strfle:strFLE});
        action.setCallback(this, function(response) {
            var state = response.getState();
        
            if (state === "SUCCESS") {
                //var result = response.getReturnValue();
               // console.log('result---retriveUser--'+JSON.stringify(result));
                component.set("v.profileInfo", response.getReturnValue());
                  
                /*var profileInfoObj = component.get("v.profileInfo");
                var profileInfoFullMobile = component.get("v.profileInfo.mobile");
                var profileInfoPhoneCode = component.get("v.profileInfo.phoneCode");
                var phoneNoDisplay;
                if(profileInfoFullMobile != null && profileInfoFullMobile != 'undefined' &&
                  profileInfoPhoneCode != null && profileInfoPhoneCode != 'undefined'){
                	var phoneNoDisplayArray = profileInfoFullMobile.split(profileInfoPhoneCode);
                    if(phoneNoDisplayArray != null && phoneNoDisplayArray.length > 0){
                        phoneNoDisplay = profileInfoFullMobile.split(profileInfoPhoneCode)[1];
                    } 
                    else{
                        phoneNoDisplay = profileInfoFullMobile;
                    }
                } 
                else{
                        phoneNoDisplay = profileInfoFullMobile ;
                    }*/
                var countryCode = component.get("v.profileInfo.countryCode");
                
               
                var customStatePicklistsetting = component.get("v.profileInfo.listStateEnabled");
                //component.set("v.mobileCountry", profileInfoPhoneCode);
                //component.set("v.mobileNumber", phoneNoDisplay);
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
    
    fetchUsercountryInfo : function(component, event, helper) {
       
        var loggedInUser = component.get("v.userObj");
        var dummyLoggedInUser = component.get("v.loginForEnlistWrapper");
        var trilliumAddressWrap = component.get("v.trilliumAddressWrap");
        var userUUID;
        var strFLE;
        if(loggedInUser != null && loggedInUser.UserType == 'CspLitePortal'){
            userUUID = loggedInUser.FederationIdentifier;
            strFLE=loggedInUser.FirstName+loggedInUser.LastName+loggedInUser.Email;
			/* console.log('userFLE '+strFLE);
             console.log('userUUID'+userUUID);
            console.log('user '+JSON.stringify(loggedInUser));*/
        }else if(dummyLoggedInUser != null){
            userUUID = dummyLoggedInUser.strUUID;
                       if(!dummyLoggedInUser.japanLocale)
            {
             if(dummyLoggedInUser.LastNameNull&&dummyLoggedInUser.FirstNameNull)
            {
                strFLE=$A.get("$Label.c.B2C_PTP_FirstNameUnavailable")+$A.get("$Label.c.B2C_PTP_LastNameUnavailable")+dummyLoggedInUser.strEmailId;
            }
            else if(dummyLoggedInUser.LastNameNull&&!dummyLoggedInUser.FirstNameNull)
            {
                strFLE=dummyLoggedInUser.strUserName.replace(/\s+/g, '')+$A.get("$Label.c.B2C_PTP_LastNameUnavailable")+dummyLoggedInUser.strEmailId;
            }
            else if(!dummyLoggedInUser.LastNameNull&&dummyLoggedInUser.FirstNameNull)
            {
                    strFLE=$A.get("$Label.c.B2C_PTP_FirstNameUnavailable")+dummyLoggedInUser.strUserName.replace(/\s+/g, '')+dummyLoggedInUser.strEmailId;
            }
            else{
                        strFLE=dummyLoggedInUser.strUserName.replace(/\s+/g, '')+dummyLoggedInUser.strEmailId;				
             }
            }
            else{
                            if(dummyLoggedInUser.LastNameNull&&dummyLoggedInUser.FirstNameNull)
            {
                strFLE=$A.get("$Label.c.B2C_PTP_FirstNameUnavailable")+$A.get("$Label.c.B2C_PTP_LastNameUnavailable")+dummyLoggedInUser.strEmailId;
            }
            else if(dummyLoggedInUser.LastNameNull&&!dummyLoggedInUser.FirstNameNull)
            {
                strFLE=dummyLoggedInUser.strUserName.replace(/\s+/g, '')+$A.get("$Label.c.B2C_PTP_LastNameUnavailable")+dummyLoggedInUser.strEmailId;
            }
            else if(!dummyLoggedInUser.LastNameNull&&dummyLoggedInUser.FirstNameNull)
            {
                    strFLE=$A.get("$Label.c.B2C_PTP_FirstNameUnavailable")+dummyLoggedInUser.strUserName.replace(/\s+/g, '')+dummyLoggedInUser.strEmailId;
            }
            else{
                        strFLE=dummyLoggedInUser.ogstrUserName.replace(/\s+/g, '')+dummyLoggedInUser.strEmailId;				
             } 
            }
         // console.log('DUMMY userUUID'+userUUID);
           // console.log('DUMMY user FLE '+strFLE);
          //  console.log('user '+JSON.stringify(loggedInUser));
            //console.log(' DUMMY user '+JSON.stringify(dummyLoggedInUser));
        }
        var action = component.get("c.getJanrainUserInfo");    
       
        action.setParams({ strUUID : userUUID,
                          strfle:strFLE});
        action.setCallback(this, function(response) {
            var state = response.getState();
            
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                console.log('result>>>>'+JSON.stringify(result));
                component.set("v.profileInfo", response.getReturnValue());
                
                var countryCode = component.get("v.profileInfo.countryCode");
                var countryvalue = component.get("v.profileInfo.country");
                var statevalue =component.get("v.profileInfo.state");
              
                trilliumAddressWrap.strCountry = countryCode;
                trilliumAddressWrap.strState = statevalue;
                
                component.set("v.userCountry",countryCode);
                component.set("v.trilliumAddressWrap", trilliumAddressWrap);
           
                helper.getCountryStateDependency(component, event, helper, countryCode);
             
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
    
    fetchUserCountry : function(component, event, helper){ 
        
        var trilliumAddressWrap = component.get("v.trilliumAddressWrap");
      
        var action = component.get("c.getUserCountry");
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") { 
                var responseVar = response.getReturnValue();
               // console.log('responseVar>>>>>1'+JSON.Stringify(responseVar));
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
                console.log('responseVar>>>>>>2'+JSON.stringify(responseVar));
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
    onCountryChange : function(component, event,helper, selectedCountry, countryStateDependency){
       // console.log('Inside On Country Change');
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
    
    checkEnlistmentTwice : function(component, event,userUUID,strfle) {
        
        var productTestId;
        if(component.get("v.testId") != null || component.get("v.testId") != '')
        {
        productTestId = component.get("v.testId");
        }
        else
        {
        productTestId = component.get("v.testnumber");    
        }
        console.log('===checkEnlistmentTwice==');
        console.log('productTestId=='+productTestId);
        console.log('userUUID=='+userUUID);
        console.log('strfle=='+strfle);
        var action = component.get("c.checkEnlistTwice");
        action.setParams({ strUUID : userUUID,
                          strTestId: productTestId,
                          strFLE:strfle});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {				
                if(response.getReturnValue() == 'true'){
                    component.set("v.exceptionMessage1",'{!$Label.c.B2C_PTP_EnlistTwiceError}');
                    component.set("v.enlistTwice",true);
                    component.set("v.enlistTwice1",true);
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
    detectDevice: function(component, event){
        console.log("DETECT DEVICE");
        if(/iPad|iPhone|iPod/.test(navigator.userAgent) && !window.MSStream) {
            // alert(1);
            $A.util.addClass(component.find("enlistPage"),"iOSDevice");
            $A.util.removeClass(component.find("enlistPage"),"otherDevice");
        }else{
            //alert(2);
            $A.util.addClass(component.find("enlistPage"),"otherDevice");
            $A.util.removeClass(component.find("enlistPage"),"iOSDevice");
        }
    },
    fetchEnlistInfo:function(component, event, helper,userUUID,locale,strFLE,userEmail) {
       console.log('strFLE=='+strFLE);
       console.log('userEmail=='+userEmail); 
        console.log('userUUID=='+userUUID);
        console.log('locale=='+locale);
       var trilliumAddressWrap = component.get("v.trilliumAddressWrap"); 
       var action = component.get("c.getAccountInformationforEnlistment");    
       action.setParams({ strUUID:userUUID,
       					locale:locale,
                        strFLE:strFLE,
                        userEmail:userEmail
                        });
        action.setCallback(component, function(response) {
         var state = response.getState();
            if (state === "SUCCESS") {
               // var result = response.getReturnValue();
               //console.log('FetchEnlistInfo---getAccountInformationforEnlistment>>>'+JSON.Stringify(result));
                component.set("v.profileInfo", response.getReturnValue());
                
                var countryCode = component.get("v.profileInfo.countryCode");
                var countryvalue = component.get("v.profileInfo.country");
                var statevalue =component.get("v.profileInfo.state");
                var result = component.get("v.profileInfo");
                var accountObj = component.get("v.accountObj");
           	    //helper.fetchUserCountry(component, event, helper, accountObj);	
                console.log('Profile info='+JSON.stringify(result));
                trilliumAddressWrap.strCountry = countryCode;
                trilliumAddressWrap.strState = statevalue;
                console.log('trilliumAddressWrap.strCountry>>>>'+trilliumAddressWrap.strCountry);
                console.log('trilliumAddressWrap.strState>>>>'+trilliumAddressWrap.strState);
                component.set("v.userCountry",countryCode);
                console.log('v.userCountry----'+component.get("v.userCountry"));
                component.set("v.trilliumAddressWrap", trilliumAddressWrap);
                console.log('strState='+component.get("v.trilliumAddressWrap.strState"));
                helper.getCountryStateDependency(component, event, helper, countryCode); 
                var customStatePicklistsetting = component.get("v.profileInfo.listStateEnabled");
                console.log('customStatePicklistsetting----'+JSON.stringify(customStatePicklistsetting));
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
			 } else if (state === "INCOMPLETE") {
               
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
     checkEnlistmentTwiceUDI : function(component, event,userUUID,strFLE,userEmail) {
        
        var productTestId;
        if(component.get("v.testId") != null || component.get("v.testId") != '')
        {
        productTestId = component.get("v.testId");
        }
        else
        {
        productTestId = component.get("v.testnumber");    
        }
        var action = component.get("c.checkEnlistTwiceUDI");
        action.setParams({ strUUID : userUUID,
                          strTestId: productTestId,
                          strFLE:strFLE,
                          userEmail:userEmail});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {				
                if(response.getReturnValue() == 'true'){
                    component.set("v.exceptionMessage1",'{!$Label.c.B2C_PTP_EnlistTwiceError}');
                    component.set("v.enlistTwice",true);
                    component.set("v.enlistTwice1",true);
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
  decrypt : function(component,strEnlistObj) {
        var action = component.get("c.decrypt");
        action.setParams({ toDecrypt :strEnlistObj  });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                 var enlist=JSON.parse(response.getReturnValue());
                 component.set('v.loginForEnlistWrapper',enlist);
             
              
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        
                       this.sessionClear(component,event);
                        window.location.replace($A.get("$Label.c.B2C_PTP_Home_URL")+'error?ErrorDescription=You are Prohibited from further action');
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
     , 
   sessionClear: function(component, event)
    {
                     if(sessionStorage.getItem("enlistLoginWrapObj")!=''&&sessionStorage.getItem("enlistLoginWrapObj")!=null)
               {
                   sessionStorage.removeItem("enlistLoginWrapObj");
               }
        if(sessionStorage.getItem("prodTestId")!=''&&sessionStorage.getItem("prodTestId")!=null)
               {
                   sessionStorage.removeItem("prodTestId");
               }
      if(sessionStorage.getItem("prodTestnumber")!=null)
        {
						    sessionStorage.removeItem("prodTestnumber");
        }
       if(sessionStorage.getItem("page")!=null)
        {
            				sessionStorage.removeItem("page");
        }
       if(sessionStorage.getItem("id")!=null)
        {
            				sessionStorage.removeItem("id");
        } 
    },
    //1044070 Start
   fetchEnlistmentValidationStructure : function(component, event, helper,locale) {
        var action = component.get("c.getEnlistmentValidationStructure");
        action.setParams({locale : locale});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {	
                var result = response.getReturnValue();
                component.set('v.enlistmentValidationStructure',result);
                for(var i = 0; i < result.length; i=i+1){
                    if(result[i].Field_API_Name__c != null && result[i].Field_API_Name__c != undefined){
                        if(result[i].Field_API_Name__c == 'Shipping_House_Number__c' && result[i].Active__c){
                            if(result[i].Help_Text__c != null && result[i].Help_Text__c !=''){
                                component.set('v.showHouseNumberHelptext',true);
                                component.set('v.houseNumberHelptext',result[i].Help_Text__c);
                            }
                        }
                          if(result[i].Field_API_Name__c == 'ShippingCity' && result[i].Active__c){
                            if(result[i].Help_Text__c != null && result[i].Help_Text__c !=''){
                                component.set('v.showShippingCityHelptext',true);
                                component.set('v.shippingCityHelptext',result[i].Help_Text__c);
                            }
                        }
                          if(result[i].Field_API_Name__c == 'ShippingPostalCode' && result[i].Active__c){
                            if(result[i].Help_Text__c != null && result[i].Help_Text__c !=''){
                                component.set('v.showShippingPostalCodeHelptext',true);
                                component.set('v.shippingPostalCodeHelptext',result[i].Help_Text__c);
                            }
                        }
                          if(result[i].Field_API_Name__c == 'Area Code' && result[i].Active__c){
                            if(result[i].Help_Text__c != null && result[i].Help_Text__c !=''){
                                component.set('v.showAreaCodeHelptext',true);
                                component.set('v.areaCodeHelptext',result[i].Help_Text__c);
                            }
                        }
                          if(result[i].Field_API_Name__c == 'MobileNumber' && result[i].Active__c){
                            if(result[i].Help_Text__c != null && result[i].Help_Text__c !=''){
                                component.set('v.showMobileNumberHelptext',true);
                                component.set('v.mobileNumberHelptext',result[i].Help_Text__c);
                            }
                        }
                          if(result[i].Field_API_Name__c == 'ShippingStreet__c' && result[i].Active__c){
                            if(result[i].Help_Text__c != null && result[i].Help_Text__c !=''){
                                component.set('v.showShippingStreetHelptext',true);
                                component.set('v.shippingStreetHelptext',result[i].Help_Text__c);
                            }
                        }
                        if(result[i].Field_API_Name__c == 'Shipping_House_Number__c' && result[i].Active__c){
                            if(result[i].Help_Text__c != null && result[i].Help_Text__c !=''){
                                component.set('v.showShippingHouseNumberHelptext',true);
                                component.set('v.shippingHouseNumberHelptext',result[i].Help_Text__c);
                            }
                        }
                    }
                }
            }
            else if (state === "INCOMPLETE") {
            }
                else if(state === "ERROR"){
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
 //1044070 END
})