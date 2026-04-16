({
    checkedHealthConsent : function(component, event, helper){
            if(event.getSource().get('v.checked')){
                console.log('chekced===');
                component.set('v.acceptedHealthConsent', true);
            }
            else{
                console.log('unchekced===');
                component.set('v.acceptedHealthConsent', false);
            }
        },
    
    
    handleEnlistTestEvent : function(component, event, helper){
        if(sessionStorage.getItem("page")!=null && sessionStorage.getItem("prodTestId")!=null &&sessionStorage.getItem("page")=='EnlistPage')
        {
            sessionStorage.removeItem("page");
            sessionStorage.removeItem("prodTestId");
        }
        if(sessionStorage.getItem("page")!=null && sessionStorage.getItem("prodTestnumber")!=null &&sessionStorage.getItem("page")=='PrivateInvite')
        {
            sessionStorage.removeItem("page");
            sessionStorage.removeItem("prodTestnumber");
        }
        
        helper.detectDevice(component, event); // Added by Raju to detect iOS device
        var userUUID;
        var strFLE;
        var fNamelName;
        var FirstNameNull;
        var LastNameNull;
        var userEmail;
        var japanLocale;
        var oldLogin = event.getParam("oldLogin");
        var oldLogin = component.get("v.oldLogin");
        var urlParams = helper.getQueryParams(component, event, location.search);
        //console.log('urlParams>>>>>>>>>'+JSON.stringify(urlParams));
        var mode = (urlParams.mode) ? urlParams.mode : 'false';
        var locale = (urlParams.locale) ? urlParams.locale : '';
        //console.log('locale>>>>>>>>>'+locale);
        helper.fetchEnlistmentValidationStructure(component, event, helper, locale);
        if(mode == 'Preview'){
            component.set("v.notPrevMode", false);
        }
        var userObj = component.get("v.userObj");
        
        
        var appEvent = $A.get("e.c:B2C_PTP_OmnitureEvent");
        
        var PageName = component.get("v.PageName");
        appEvent.setParams({
            "pageName" : PageName});
        console.log('PageName1301=='+component.get("v.PageName"));
        
        appEvent.fire();
        
        
        //  var accountObj = component.get("v.accountObj");
        var trilliumAddressWrap = component.get("v.trilliumAddressWrap");
        
        trilliumAddressWrap = { 'strCountry': '','strPostalCode': '','strState': '','strCity': '','strHouseNumber' : '',
                               'strStreet': '','strCounty': '','strBorough': '','strFacility': ''};
        component.set("v.trilliumAddressWrap",trilliumAddressWrap);
        
        //helper.fetchUserCountry(component, event, helper, accountObj);
        var country = component.find("countryPicklist");
        var countryVal = country.get("v.fieldValue");
        //console.log('countryVal'+countryVal);
        //console.log('country'+country);
        var loggedInUser = component.get("v.userObj");
        console.log('loggedInUser>>>>>>>>>'+JSON.stringify(loggedInUser));
        var dummyLoggedInUser = component.get("v.loginForEnlistWrapper");
        console.log('dummyLoggedInUser=='+JSON.stringify(dummyLoggedInUser));
        if(dummyLoggedInUser!=''&& dummyLoggedInUser!=null){
            userEmail = dummyLoggedInUser.strEmailId;
            userUUID = dummyLoggedInUser.strUUID;
        }
        //console.log('oldLogin>>>>>>>>>>>'+oldLogin);
        if(oldLogin){
            console.log('Inside oldlogin'+oldLogin);
            if(loggedInUser != null && loggedInUser.UserType == 'CspLitePortal'){
                userUUID = loggedInUser.FederationIdentifier;
                strFLE=loggedInUser.FirstName+loggedInUser.LastName+loggedInUser.Email;
                helper.fetchUserCountry(component, event, helper);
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
                helper.fetchUsercountryInfo(component, event, helper);
                
            }
            helper.retrieveUserInfo(component, event);  
            helper.checkEnlistmentTwice(component, event,userUUID,strFLE);    
        }
        else{
            //Console.log('Else of oldlogin');
            if(loggedInUser != null && loggedInUser.UserType == 'CspLitePortal'){
                console.log('if loggdin user type is cspLitePortal');
                userUUID = loggedInUser.FederationIdentifier;
                strFLE=loggedInUser.FirstName+loggedInUser.LastName+loggedInUser.Email;
                userEmail = loggedInUser.Email;
                helper.fetchEnlistInfo(component, event, helper,userUUID,locale,strFLE,userEmail); 
                // helper.fetchUserCountry(component, event, helper, accountObj); 
            }
            else{
                 console.log('if loggdin user type is guest');
                if(!dummyLoggedInUser.japanLocale)
                {
                   console.log('dummyLoggedInUser---JapanLocale --'+dummyLoggedInUser.japanLocale);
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
                helper.fetchEnlistInfo(component, event, helper,userUUID,locale,strFLE,userEmail);
                
            }
            
            helper.checkEnlistmentTwiceUDI(component, event,userUUID,strFLE,userEmail);      
        }
        
        helper.setLocale(component,event);
        component.set("v.exceptionMessage", null);
        helper.retrieveProductTest(component, event);
        //helper.retrieveUserInfo(component, event);
    },
    submitEnlistmentAddressCheck : function(component, event, helper){
        
        var firsttrue=false;
        var lasttrue=false;
        var lastnameVal;
        var firstnameVal;
        var lname=component.find("lastNameId");
        var enableSave=component.get("v.enableSave");
        if(enableSave){
            component.set("v.enableSave",false); 
        }
        if(lname==undefined)
        {
            lasttrue=true;
            lastnameVal=undefined;
        }          
        else
            lastnameVal=lname.get("v.value");
        
        var fname=component.find("firstNameId");
        if(fname==undefined)
        {    firstnameVal=undefined;
         firsttrue=true;
        }           
        else
            firstnameVal=fname.get("v.value"); 
        var isValid = true;
        var showStatePicklist = component.get("v.showStatePicklist");
        var state = component.find("statePicklist"),
            stateVal = state.get("v.value"),
            country = component.find("countryPicklist"),
            countryVal = country.get("v.fieldValue");
//commented
            // mobcountry = component.find("mobileCountry"),
            // mobcountryVal = mobcountry.get("v.value"),
            // mob = component.find("mobileId"),
            // mobVal = mob.get("v.value");

        if(component.get('v.locale') == 'ja_JP'){
            mobcountry = component.find("mobileCountry"),
            mobcountryVal = mobcountry.get("v.value"),
            mob = component.find("mobileId"),
            mobVal = mob.get("v.value");
        }
        else{
            mobcountry = '',
            mobcountryVal = '',
            mob = '',
            mobVal = '';
        }
            
        var city,cityVal,zip,zipVal;
        if(component.get('v.locale') != 'ja_JP')
        {
            city = component.find("cityId");
            cityVal = Array.isArray(city)? city[0].get("v.value"):city.get("v.value");
            zip = component.find("zipId");
            zipVal = Array.isArray(zip)? zip[0].get("v.value"):zip.get("v.value");
        }
        else
        {
            city = component.find("cityjapanId");
            cityVal = Array.isArray(city)? city[0].get("v.value"):city.get("v.value");
            zip = component.find("zipjapanId");
            zipVal = Array.isArray(zip)? zip[0].get("v.value"):zip.get("v.value");
        } 
        
        if(component.get('v.locale') == 'en_US'){
            var houseNum = component.find("houseNumberLocale");
            var street = component.find("streetIdLocale");
            if(houseNum == undefined){
                var houseNumVal = "";
            }else{
                
                var houseNumVal = houseNum.get("v.value"); 
            }
            if(houseNumVal == ""){
                
                isValid = false;
                
                
                var street = component.find("streetIdLocale");
                streetVal = street.get("v.value"); 
                if(streetVal=='' || streetVal==null || streetVal=='undefined')
                {  
                    $A.util.addClass(street, 'capture_error');
                    street.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_HouseNumValidation").replace(".","") + " & " + $A.get("$Label.c.B2C_PTP_StreetName") + "." }]);
                }
                else{
                    var streetVal1 = streetVal.replace(/[, &]/gi,' ');
                    streetVal = streetVal1.replace(/  +/g,' ');
                }
                
                
            }else{
                var street = component.find("streetId"),
                    streetVal = street.get("v.value"); 
                
            }
            
        }else{
            var houseNum = component.find("houseNumberId"), 
                houseNumVal = houseNum.get("v.value") ;
            if (houseNumVal == '' || houseNumVal == null || houseNumVal == undefined ) {
                isValid = false;
                $A.util.addClass(houseNum, 'capture_error');
                houseNum.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_HouseNumValidation") }]);
            }
            var street = component.find("streetId"),
                streetVal = street.get("v.value");
            
            if (streetVal == '' || streetVal == null || streetVal == undefined ) {
                isValid = false;
                $A.util.addClass(street, 'capture_error');
                street.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_StreetNumValidation") }]);
            }
        }
        
        
        if(component.get('v.locale') == 'ja_JP'){
//commented
            mobcountryVal = '81';      
        }
        var dependentStates;
        var getStates;
        var dependentCountries;
        var getCountry;
        var strTestId;
        var countryStateDependency = component.get("v.countryStateDependency");
        var countryDependency = component.get("v.profileInfo.countryList");
        for(var i=0; i< countryStateDependency.length; i++){            
            if(countryStateDependency[i].strCountryCode == countryVal){
                dependentStates = countryStateDependency[i].selectOptionsWrapperList;
            }     
        }
        if(dependentStates != null && dependentStates.length > 0){
            for(var i=0; i< dependentStates.length; i++){
                if(dependentStates[i].pickVal == stateVal){
                    getStates = dependentStates[i].picklable;
                }
            }        
        }
        if(countryDependency != null && countryDependency.length > 0){
            for(var i=0; i< countryDependency.length; i++){
                if(countryDependency[i].pickVal == countryVal){
                    getCountry = countryDependency[i].picklable;
                }
            }        
        }
        var productTestId;
        
        if(component.get("v.testId") != null || component.get("v.testId") != '')
        {
            productTestId = component.get("v.testId");
        }
        else
        {
            productTestId = component.get("v.testnumber");    
        }
        if(getStates == undefined){
            getStates = "";
        }
        if(getCountry == undefined){
            getCountry = "";
        }
        console.log("getStates "+ getStates);
        console.log("getCountry "+ getCountry);
        
        if ((lastnameVal== '' || lastnameVal == null) && lasttrue==false) {
            isValid = false;
            $A.util.addClass(lname, 'capture_error');
            lname.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_LastnameValidation") }]);
        }
        
        if ((firstnameVal== '' || firstnameVal == null) && firsttrue==false) {
            isValid = false;
            $A.util.addClass(fname, 'capture_error');
            fname.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_FirstnameValidation") }]);
        }   
        if (zipVal == '' || zipVal == null || zipVal == undefined) {
            isValid = false;
            $A.util.addClass(zip, 'capture_error');
            zip.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_ZipValidation") }]);
        }
        if (showStatePicklist == true && (stateVal == '' || stateVal == null || stateVal == undefined || stateVal == '--None--')) {
            isValid = false;
            $A.util.addClass(state, 'capture_error');
            state.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_StateValidation") }]);
        }
        if (countryVal == '' || countryVal == null || countryVal == undefined || countryVal == '--None--') {
            component.find("countryPicklist").B2B2C_PicklistException(true,true);
        }
//commented
if(component.get('v.locale') == 'ja_JP'){
        if (mobcountryVal == '' || isNaN(mobcountryVal) || mobcountryVal == ' ' || mobcountryVal == undefined) {
            isValid = false;
            $A.util.addClass(mobcountry, 'capture_error');
            mobcountry.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_PhoneCodeValidation") }]);
        }
        //Phone number
        if (mobVal == '' || isNaN(mobVal) || mobVal == null || mobVal == undefined) {
            isValid = false;
            $A.util.addClass(mob, 'capture_error');
            mob.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_PhoneValidation") }]);
        }
}
        if (cityVal == '' || cityVal == ' ' || cityVal == undefined) {
            isValid = false;
            $A.util.addClass(city, 'capture_error');
            city.set("v.errors", [{ message: $A.get("$Label.c.B2C_PTP_CityValidation") }]);
        }
        if (isValid = true)
        {
            var action = component.get("c.checkAddressValid");      
            action.setParams({streetVal : streetVal,
                              strTestId: productTestId, 
                              houseNumVal:houseNumVal,
                              cityVal : cityVal,
                              stateValue :getStates,
                              zipVal : zipVal,
                              countryValue : getCountry,
    //commented
                             mobVal : mobVal});
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {				
                    if(response.getReturnValue() == 'true'){
                        component.set("v.exceptionMessage",$A.get("$Label.c.B2C_PTP_EnlistmentAddressCheck"));
                        component.set("v.isAddressValid",true);                   
                    }else{
                        component.set("v.isAddressValid",false);                         	
                    }
                    var isAddressValidCheck = component.get('c.submitEnlistmentRecord');
                    isAddressValidCheck.setParams({
                        
                    });
                    isAddressValidCheck.setCallback(this,function(res){
                        console.log('callback');
                    });
                    $A.enqueueAction(isAddressValidCheck);
                    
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
        } 
    },
    submitEnlistmentRecord : function(component, event, helper) {
        var urlParams = helper.getQueryParams(component, event, location.search);
        //1230671 
        var isValid = true;
        var mode = (urlParams.mode) ? urlParams.mode : 'false';
        if(mode != 'Preview'){
            var lastnameVal=null;
            var firstnameVal=null;
            var isError = false;        
            var isEnlistLogin = false;
            var wrapperObj = component.get("v.ProductTestWrapper");
            console.log(wrapperObj.Name);
            var profileInfo = component.get("v.profileInfo");
            var strprofileInfo = JSON.stringify(profileInfo);
            var strwrapperObj = JSON.stringify(wrapperObj);
            var showStatePicklist = component.get("v.showStatePicklist");
            if(profileInfo.lastName=='' || profileInfo.lastName==null || profileInfo.lastName=="LastNameUnavailable"){
                lastnameVal=component.find("lastNameId").get("v.value");
                /*component.set("v.lastNameNewInputUser", lastnameVal);*/
                // Userstory1230671 Start
                var lastNameUserInput = lastnameVal;
                //1230671 
                if(lastnameVal=='' || lastnameVal==null || lastnameVal=="LastNameUnavailable"){
                    isValid= false;
                }
            }
            if(profileInfo.firstName=='' || profileInfo.firstName==null || profileInfo.firstName=="FirstNameUnavailable"){
                firstnameVal=component.find("firstNameId").get("v.value");
                /* component.set("v.firstNameNewInputUser", firstnameVal);*/
                // Userstory1230671 Start
                var firstNameUserInput = firstnameVal;
                //1230671 
                if(firstnameVal=='' || firstnameVal==null || firstnameVal=="FirstNameUnavailable"){
                    isValid= false;  
                }
            }
            //var lastNameNewInputUser = component.get("v.lastNameNewInputUser");
            // var firstNameNewInputUser = component.get("v.firstNameNewInputUser");
            //   var street = component.find("streetId"),
            //      streetVal = street.get("v.value"),
            //  houseNum = component.find("houseNumberId"),          
            var state = component.find("statePicklist"),
                stateVal = state.get("v.value"),
                country = component.find("countryPicklist"),
                countryVal = country.get("v.fieldValue");
//commented
                // mobcountry = component.find("mobileCountry"),
                // mobcountryVal = mobcountry.get("v.value"),
                // mob = component.find("mobileId"),
                // mobVal = mob.get("v.value");
            
            if(component.get('v.locale') == 'ja_JP'){
                mobcountry = component.find("mobileCountry"),
                mobcountryVal = mobcountry.get("v.value"),
                mob = component.find("mobileId"),
                mobVal = mob.get("v.value");
            }
            else{
                mobcountry = '',
                mobcountryVal = '',
                mob = '',
                mobVal = '';
            }
               
            var city,cityVal,zip,zipVal;
            if(component.get('v.locale') != 'ja_JP')
            {
                city = component.find("cityId");
                cityVal = Array.isArray(city)? city[0].get("v.value"):city.get("v.value");
                zip = component.find("zipId");
                zipVal = Array.isArray(zip)? zip[0].get("v.value"):zip.get("v.value");
            }
            else
            {
                city = component.find("cityjapanId");
                cityVal = Array.isArray(city)? city[0].get("v.value"):city.get("v.value");
                zip = component.find("zipjapanId");
                zipVal = Array.isArray(zip)? zip[0].get("v.value"):zip.get("v.value");
            } 
            
            
            
            if(component.get('v.locale') == 'ja_JP'){
//commented
                mobcountryVal = '81';
                
            }
            
            if(component.get('v.locale') == 'en_US'){
                var houseNum = component.find("houseNumberLocale");
                var street = component.find("streetIdLocale");
                if(houseNum == undefined){
                    var houseNumVal = "";
                }else{
                    var houseNumVal = houseNum.get("v.value"); 
                    console.log("houseNumValIf1"+houseNumVal);
                }  if(houseNumVal == ""){
                    var street = component.find("streetIdLocale");
                    streetVal = street.get("v.value"); 
                    var streetVal1 = streetVal.replace(/[, &]/gi,' ');
                    streetVal = streetVal1.replace(/  +/g,' ');
                }else{
                    var street = component.find("streetId"),
                        streetVal = street.get("v.value");
                    console.log("streetValif2"+streetVal);
                }
            }
            else{
                var houseNum = component.find("houseNumberId"), 
                    houseNumVal = houseNum.get("v.value") ;
                var street = component.find("streetId"),
                    streetVal = street.get("v.value");
            }
            
            console.log('streetVal test'+streetVal);
            if(streetVal != '' && streetVal != null){
                streetVal = streetVal.trim();
                
            }
            if(houseNumVal != '' && houseNumVal != null){
                houseNumVal = houseNumVal.trim();
                
            }
            if(cityVal != '' && cityVal != null){
                cityVal = cityVal.trim();
            }
            if(stateVal != '' && stateVal != null){
                stateVal = stateVal.trim();
            }
            if(zipVal != '' && zipVal != null){
                zipVal = zipVal.trim();
            }
            if(countryVal != '' && countryVal != null){
                countryVal = countryVal.trim();
            }
//commented
        if(component.get('v.locale') == 'ja_JP'){
            if(mobcountryVal != '' && mobcountryVal != null){
                mobcountryVal = mobcountryVal.trim();
                
            }
            if(mobVal != '' && mobVal != null){
                mobVal = mobVal.trim();
            }
        }
            /*
        * Uncommented by Nishant 
        */ 
            if(streetVal == '' || streetVal == null ||((houseNumVal == '' || houseNumVal == null) && component.get('v.locale') != 'ja_JP' && component.get('v.locale') != 'en_US'  ) ||
               cityVal == '' || cityVal == null || (showStatePicklist == true && (stateVal == '' || stateVal == null)) ||
               zipVal == '' || zipVal == null || countryVal == '' || countryVal == null
               /*COMMENTED || mobcountryVal == null ||isNaN(mobcountryVal) || mobVal == '' || mobVal == null ||isNaN(mobVal)*/|| ((lastnameVal=='' || lastnameVal==null ) && profileInfo.lastName=='') || 
               ((firstnameVal=='' || firstnameVal==null ) && profileInfo.firstName=='')){
                console.log('Error occurred');
                isError = true;             
                
            }
            
            if(component.get('v.isAddressValid') == true){ 
                console.log(component.get('v.isAddressValid'));
                var errMsg = component.get("v.exceptionMessage");
                console.log('errMsg'+errMsg);
                isError = true;
                component.set("v.exceptionMessage", errMsg);
                //  window.scrollTo(0, 0);
            } 
            if(isError == false){
                var loc = component.get("v.locale");
                var locArray = loc.split("_");
                var errMsgCountry = component.get("v.ValidationMsgCountry");
    //commented
            if(component.get('v.locale') == 'ja_JP'){
                if (isNaN(mobcountryVal) || mobcountryVal.includes("+") ) {
                    isError = true;
                    component.set("v.exceptionMessage", ''); 
                    mobcountry.set("v.errors", [{message:$A.get("$Label.c.B2C_PTP_PhoneCodeValidation")}]);
                    $A.util.addClass(mobcountry, 'capture_error');
                }        
                if (isNaN(mobVal) || mobVal.includes("+")) {
                    isError = true;
                    component.set("v.exceptionMessage", '');
                    mob.set("v.errors", [{message:$A.get("$Label.c.B2C_PTP_PhoneValidation")}]);
                    $A.util.addClass(mob, 'capture_error');
                }
            }
                if(	(locArray[1] == "RW" || locArray[1] == "SA") && (countryVal != "AE" && countryVal != "QA" && countryVal != "KW" && countryVal != "BH" && countryVal != "OM" && countryVal != "LB" && countryVal != "JO" && countryVal != "IQ" && countryVal != "SA" )){
                    isError = true;             
                    component.find("countryPicklist").B2B2C_PicklistException(true,true);                        
                    
                    //  window.scrollTo(0, 0);
                    
                }
                else{
                    isError = false;    
                    component.set("v.exceptionMessage",'');
                    //component.find("countryPicklist").B2B2C_PicklistException(false,true);     
                    //console.log('***in handleCountryChange'+JSON.stringify(countryStateDependency));
                }
                if(locArray[1] != "RW" && locArray[1] != "SA" && locArray[1] != countryVal ){
                    
                    isError = true;             
                    component.find("countryPicklist").B2B2C_PicklistException(true,true);                        
                    
                    //  window.scrollTo(0, 0);
                    
                }
                else{
                    isError = false;    
                    component.set("v.exceptionMessage",'');
                    //component.find("countryPicklist").B2B2C_PicklistException(false,true);       
                    //                    console.log('***in handleCountryChange'+JSON.stringify(countryStateDependency));
                }
            }
            //check all answers are filled in 
            if(isError == false){
                if(wrapperObj != null && wrapperObj.enlistQWrapperList != null && 
                   wrapperObj.enlistQWrapperList.length > 0){
                    for (var i = 0; i < wrapperObj.enlistQWrapperList.length; i++) {
                        //open ended
                        if(wrapperObj.enlistQWrapperList[i].strTypeOfQuestion == 'Open-Ended'){ 
                            console.log('109');
                            var txtAnswerValue = wrapperObj.enlistQWrapperList[i].strTextVal;
                            if(wrapperObj.enlistQWrapperList[i].strTextVal != null &&
                               wrapperObj.enlistQWrapperList[i].strTextVal != 'undefined' &&
                               wrapperObj.enlistQWrapperList[i].strTextVal != ''){  
                                txtAnswerValue = wrapperObj.enlistQWrapperList[i].strTextVal.trim();
                            }
                            if(txtAnswerValue == null || txtAnswerValue == 'undefined' || txtAnswerValue == ''){
                                console.log('117');
                                isError = true;
                            }
                        }  
                        //multiple choice
                        if(wrapperObj.enlistQWrapperList[i].strTypeOfQuestion == 'Multiple Choice'){
                            if(wrapperObj.enlistQWrapperList[i].strTextVal == null ||
                               wrapperObj.enlistQWrapperList[i].strTextVal == 'undefined' ||
                               wrapperObj.enlistQWrapperList[i].strTextVal == $A.get("$Label.c.B2C_PTP_PleaseSelectOption")){
                                isError = true;
                            }                           
                        }
                        //multiple response
                        var isResponsed;
                        if(wrapperObj.enlistQWrapperList[i].strTypeOfQuestion == 'Multiple Response'){
                            isResponsed = false;
                            if(wrapperObj.enlistQWrapperList[i].listofOptions != null && wrapperObj.enlistQWrapperList[i].listofOptions.length > 0){
                                for(var index = 0; index < wrapperObj.enlistQWrapperList[i].listofOptions.length; index++){
                                    if(wrapperObj.enlistQWrapperList[i].listofOptions[index].optionVal == true){
                                        isResponsed = true;
                                        console.log('isResponsed:'+isResponsed);
                                        break;
                                    }
                                }
                            }
                        }                    
                    }
                    if(isResponsed == false){
                        isError = true;
                    }
                    if(isError == true){
                        var errMsg = component.get("v.ValidationMsg");
                        component.set("v.exceptionQuestion", $A.get('$Label.c.B2C_PTP_Answers_Validation'));
                        //   window.scrollTo(0, 0);
                    }
                }
            }
            if(isError == false){
                //Below changes done to include in new opt in US222864 @Rahul Sharma
                //316821 Removal of Checkbox for Private Mode test - Poland
                /*   if(component.get("v.profileInfo.invitationEmail") == false && component.get("v.locale") != 'pl_PL' && component.get("v.oldLogin"))
                {
                    if(document.getElementById("invitationOptIn-check").checked == true){
                        component.set("v.invitationOptIN",document.getElementById("invitationOptIn-check").value);
                    }
                }*/
                //Change end here
                console.log('strprofileInfo:'+strprofileInfo);
                console.log('strwrapperObj :'+strwrapperObj);
    //commented
                // console.log('mobVal :'+mobVal);
                //1230671 
                if(isValid){
                    var ptid = component.get("v.testId");
                    var waitingPanel = component.find("waitingPanel");
                    $A.util.removeClass(waitingPanel, 'slds-hide');
                    var oldLogin = component.get("v.oldLogin");
                    //lastNameUserInput = profileInfo.lastName
                    
                    if(oldLogin){
                        if(firstNameUserInput == null || firstNameUserInput == '' ||firstNameUserInput =='undefined')
                            firstNameUserInput = profileInfo.firstName;
                        if(lastNameUserInput == null || lastNameUserInput == '' ||lastNameUserInput =='undefined')
                            lastNameUserInput = profileInfo.lastName;
                        var action = component.get("c.submitEnlistment");
                        action.setParams({ strProductTestWrapperObj : strwrapperObj,
                                          productTestId : component.get("v.testId"),
                                          strLocale : component.get("v.locale"),
                                          strLanguage : component.get("v.language"),
                                          cuID : component.get("v.cuID"),
                                          isEnlistFromLogin : isEnlistLogin,
                                          strUserProfileInfo : strprofileInfo,
                                          streetValue : streetVal ,
                                          houseNumValue : houseNumVal,
                                          cityValue : cityVal,
                                          stateValue : stateVal,
                                          zipValue : zipVal,
                                          countryValue : countryVal,
                    //commented
                                          mobcountryValue : mobcountryVal,
                                          mobValue : mobVal,
                                          //  invitationOptIn: component.get("v.invitationOptIN"),
                                          Lastname:lastnameVal,
                                          Firstname:firstnameVal,
                                          firstNameUserInput :firstNameUserInput,
                                          lastNameUserInput :lastNameUserInput
                                         });
                        action.setCallback(this, function(response) {
                            var state = response.getState();
                            var strResponse = response.getReturnValue();
                            console.log('strResponse:'+strResponse);
                            console.log('state:'+response.getState());
                            console.log('Msg:'+$A.get("$Label.c.B2C_PTP_EnlistmentCreation"));
                            console.log('Msg1:'+$A.get("$Label.c.B2C_PTP_Unfortunately"));
                            if (state === "SUCCESS") {
                                //Added below to track enlist button
                                var testname = component.get("v.prdtTestName").replace(/ /g,"_");
                                var PageName = component.get("v.PageName");
                                //document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
                                document.querySelector("[name='PHILIPS.METRICS.PAGENAME']").remove(); 
                                var OmintureMetaPageName = document.createElement('meta');  
                                OmintureMetaPageName.name ="PHILIPS.METRICS.PAGENAME" ;
                                OmintureMetaPageName.content = PageName;
                                document.getElementsByTagName('head')[0].appendChild(OmintureMetaPageName);
                                /* philips.analytics.trackConversion({
                            name: "interaction",
                            description: "test_registration" + ":" + PageName + ":" + testname,
                            pagename: PageName
                        });*/
                                /* if(lastnameVal!=null && lastnameVal!='' && firstnameVal!=null && firstnameVal!='')
                        {
                            var compEvent = component.getEvent("B2C_PTP_UserSync");
                            if(component.get("v.locale")=='ja_JP')
                            {
                                compEvent.setParams({"LastNull" : false,"LastName":lastnameVal,"FirstNull" : false,"FirstName":firstnameVal,"UserName":lastnameVal+' '+firstnameVal,"japanLocale":true,"OGUserName":firstnameVal+' '+lastnameVal});
                            }
                            else{
                                compEvent.setParams({"LastNull" : false,"LastName":lastnameVal,"FirstNull" : false,"FirstName":firstnameVal,"UserName":firstnameVal+' '+lastnameVal,"japanLocale":false,"OGUserName":firstnameVal+' '+lastnameVal});
                            }
                            compEvent.fire();
                            lastnameVal=null;
                            firstnameVal=null;
                        }
                        if(lastnameVal!=null && lastnameVal!='' && (firstnameVal==null || firstnameVal==''))
                        {
                            var compEvent = component.getEvent("B2C_PTP_UserSync");
                            if(component.get("v.locale")=='ja_JP')
                            {
                                compEvent.setParams({"LastNull" : false,"FirstNull" : false,"LastName":lastnameVal,"FirstNull" : false,"FirstName":component.get("v.profileInfo.lastName"),"UserName":lastnameVal+' '+component.get("v.profileInfo.firstName"),"japanLocale":true,"OGUserName":component.get("v.profileInfo.firstName")+' '+lastnameVal});
                            }
                            else{
                                compEvent.setParams({"LastNull" : false,"FirstNull" : false,"LastName":lastnameVal,"FirstNull" : false,"FirstName":component.get("v.profileInfo.firstName"),"UserName":component.get("v.profileInfo.firstName")+' '+lastnameVal,"japanLocale":false,"OGUserName":component.get("v.profileInfo.firstName")+' '+lastnameVal});
                            }
                            compEvent.fire();
                            lastnameVal=null;
                            firstnameVal=null;
                        }
                        if((lastnameVal==null || lastnameVal=='') && firstnameVal!=null && firstnameVal!='')
                        {
                            var compEvent = component.getEvent("B2C_PTP_UserSync");
                            if(component.get("v.locale")=='ja_JP')
                            {
                                compEvent.setParams({"LastNull" : false,"FirstNull" : false,"LastName":component.get("v.profileInfo.firstName"),"FirstNull" : false,"FirstName":firstnameVal,"UserName":component.get("v.profileInfo.lastName")+' '+firstnameVal,"japanLocale":true,"OGUserName":firstnameVal+' '+component.get("v.profileInfo.lastName")});
                            }
                            else{
                                compEvent.setParams({"LastNull" : false,"FirstNull" : false,"LastName":component.get("v.profileInfo.lastName"),"FirstNull" : false,"FirstName":firstnameVal,"UserName":firstnameVal+' '+component.get("v.profileInfo.lastName"),"japanLocale":false,"OGUserName":firstnameVal+' '+component.get("v.profileInfo.lastName")});
                            }
                            
                            compEvent.fire();
                            lastnameVal=null;
                            firstnameVal=null;
                        }                  
                        */
                                //ends here Enlistment creation is successfull && Unfortunately you have not been selected for the test
                                if(strResponse == "Enlistment creation is successfull" || 
                                   strResponse == "Unfortunately you have not been selected for the test"){
                                    var isRejected;
                                    if(strResponse == "Unfortunately you have not been selected for the test"){
                                        isRejected = true;
                                    }
                                    $A.util.addClass(waitingPanel, 'slds-hide');
                                    var testid = component.get("v.testId");
                                    var appEvent = $A.get("e.c:B2C_PTP_EnlistTestEvent");
                                    appEvent.setParams({            
                                        "productTestId" : testid,
                                        "compid": "c:B2C_PTP_EnlistmentThankyouPage",
                                        "rejectedEnlistment" : isRejected 
                                    }).fire();
                                }
                                else{                    
                                    var toastEvent = $A.get("e.force:showToast");
                                    var response = response.getReturnValue();
                                    toastEvent.setParams({
                                        "message": response
                                    });                        
                                    $A.util.addClass(waitingPanel, 'slds-hide');
                                    toastEvent.fire();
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
                    }
                    else
                    {
                        /*var lastNameNewInputUser= component.get("v.lastNameNewInputUser");
                   var firstNameNewInputUser= component.get("v.firstNameNewInputUser");*/
                        // Userstory1230671 Start
                        var invitationOptIN= component.get("v.invitationOptIN");
                        if(firstNameUserInput == null || firstNameUserInput == '' ||firstNameUserInput =='undefined')
                            firstNameUserInput = profileInfo.firstName;
                        if(lastNameUserInput == null || lastNameUserInput == '' ||lastNameUserInput =='undefined')
                            lastNameUserInput = profileInfo.lastName;
                        console.log('Test number :' +component.get("v.testId"));
                        var action = component.get("c.submitEnlistmentUDI");
                        action.setParams({ strProductTestWrapperObj : strwrapperObj,
                                          productTestId : component.get("v.testId"),
                                          
                                          strLocale : component.get("v.locale"),
                                          strLanguage : component.get("v.language"),
                                          cuID : component.get("v.cuID"),
                                          isEnlistFromLogin : isEnlistLogin,
                                          strUserProfileInfo : strprofileInfo,
                                          streetValue : streetVal ,
                                          houseNumValue : houseNumVal,
                                          cityValue : cityVal,
                                          stateValue : stateVal,
                                          zipValue : zipVal,
                                          countryValue : countryVal,
                //commented
                                        mobcountryValue : mobcountryVal,
                                        mobValue : mobVal,
                                          invitationOptIn: invitationOptIN,
                                          Lastname:lastnameVal,
                                          Firstname:firstnameVal,
                                          firstNameUserInput :firstNameUserInput,
                                          lastNameUserInput :lastNameUserInput
                                         });
                        action.setCallback(this, function(response) {
                            var state = response.getState();
                            var strResponse = response.getReturnValue();
                            console.log('strResponse:'+strResponse);
                            console.log('state:'+response.getState());
                            console.log('Msg:'+$A.get("$Label.c.B2C_PTP_EnlistmentCreation"));
                            console.log('Msg1:'+$A.get("$Label.c.B2C_PTP_Unfortunately"));
                            if (state === "SUCCESS") {
                                //Added below to track enlist button
                                var testname = component.get("v.prdtTestName").replace(/ /g,"_");
                                var PageName = component.get("v.PageName");
                                
                                document.querySelector("[name='PHILIPS.METRICS.PAGENAME']").remove(); 
                                var OmintureMetaPageName = document.createElement('meta');  
                                OmintureMetaPageName.name ="PHILIPS.METRICS.PAGENAME" ;
                                OmintureMetaPageName.content = PageName;
                                document.getElementsByTagName('head')[0].appendChild(OmintureMetaPageName);
                                // Userstory1230671 Start
                                /*  if(lastnameVal!=null && lastnameVal!='' && firstnameVal!=null && firstnameVal!='')
                            {
                                var compEvent = component.getEvent("B2C_PTP_UserSync");
                                if(component.get("v.locale")=='ja_JP')
                                {
                                    compEvent.setParams({"LastNull" : false,"LastName":lastnameVal,"FirstNull" : false,"FirstName":firstnameVal,"UserName":lastnameVal+' '+firstnameVal,"japanLocale":true,"OGUserName":firstnameVal+' '+lastnameVal});
                                }
                                else{
                                    compEvent.setParams({"LastNull" : false,"LastName":lastnameVal,"FirstNull" : false,"FirstName":firstnameVal,"UserName":firstnameVal+' '+lastnameVal,"japanLocale":false,"OGUserName":firstnameVal+' '+lastnameVal});
                                }
                                compEvent.fire();
                                lastnameVal=null;
                                firstnameVal=null;
                            }
                            if(lastnameVal!=null && lastnameVal!='' && (firstnameVal==null || firstnameVal==''))
                            {
                                var compEvent = component.getEvent("B2C_PTP_UserSync");
                                if(component.get("v.locale")=='ja_JP')
                                {
                                    compEvent.setParams({"LastNull" : false,"FirstNull" : false,"LastName":lastnameVal,"FirstNull" : false,"FirstName":component.get("v.profileInfo.lastName"),"UserName":lastnameVal+' '+component.get("v.profileInfo.firstName"),"japanLocale":true,"OGUserName":component.get("v.profileInfo.firstName")+' '+lastnameVal});
                                }
                                else{
                                    compEvent.setParams({"LastNull" : false,"FirstNull" : false,"LastName":lastnameVal,"FirstNull" : false,"FirstName":component.get("v.profileInfo.firstName"),"UserName":component.get("v.profileInfo.firstName")+' '+lastnameVal,"japanLocale":false,"OGUserName":component.get("v.profileInfo.firstName")+' '+lastnameVal});
                                }
                                compEvent.fire();
                                lastnameVal=null;
                                firstnameVal=null;
                            }
                            if((lastnameVal==null || lastnameVal=='') && firstnameVal!=null && firstnameVal!='')
                            {
                                var compEvent = component.getEvent("B2C_PTP_UserSync");
                                if(component.get("v.locale")=='ja_JP')
                                {
                                    compEvent.setParams({"LastNull" : false,"FirstNull" : false,"LastName":component.get("v.profileInfo.firstName"),"FirstNull" : false,"FirstName":firstnameVal,"UserName":component.get("v.profileInfo.lastName")+' '+firstnameVal,"japanLocale":true,"OGUserName":firstnameVal+' '+component.get("v.profileInfo.lastName")});
                                }
                                else{
                                    compEvent.setParams({"LastNull" : false,"FirstNull" : false,"LastName":component.get("v.profileInfo.lastName"),"FirstNull" : false,"FirstName":firstnameVal,"UserName":firstnameVal+' '+component.get("v.profileInfo.lastName"),"japanLocale":false,"OGUserName":firstnameVal+' '+component.get("v.profileInfo.lastName")});
                                }
                                
                                compEvent.fire();
                                lastnameVal=null;
                                firstnameVal=null;
                            }                  
                            */
                                // Userstory1230671 END
                                //ends here Enlistment creation is successfull && Unfortunately you have not been selected for the test
                                if(strResponse == "Enlistment creation is successfull" || 
                                   strResponse == "Unfortunately you have not been selected for the test"){
                                    var isRejected;
                                    if(strResponse == "Unfortunately you have not been selected for the test"){
                                        isRejected = true;
                                    }
                                    $A.util.addClass(waitingPanel, 'slds-hide');
                                    var testid = component.get("v.testId");
                                    var appEvent = $A.get("e.c:B2C_PTP_EnlistTestEvent");
                                    appEvent.setParams({            
                                        "productTestId" : testid,
                                        "compid": "c:B2C_PTP_EnlistmentThankyouPage",
                                        "rejectedEnlistment" : isRejected 
                                    }).fire();
                                }
                                else{                    
                                    var toastEvent = $A.get("e.force:showToast");
                                    var response = response.getReturnValue();
                                    toastEvent.setParams({
                                        "message": response
                                    });                        
                                    $A.util.addClass(waitingPanel, 'slds-hide');
                                    toastEvent.fire();
                                    
                                    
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
                    }
                }
                
            }
            
        }
    }
    ,enableEnlistBtn : function(component, event, helper){
        var selected = event.getSource().get("v.text");
        if(selected =="Yes"){
            component.set("v.enableSave", true);
            component.set("v.disableSave", false);
        }
        if(selected =="No"){
            component.set("v.enableSave", false);
            component.set("v.disableSave", true);
        }
    },
    enableConfidentailEnlistBtn : function(component, event, helper){       
        var confidentialSelected = event.getSource().get("v.text");
        if(confidentialSelected =="Yes"){
            component.set("v.enableConfidentailSave", true);
            component.set("v.disableConfidentailSave", false);
        }
        if(confidentialSelected =="No"){
            component.set("v.enableConfidentailSave", false);
            component.set("v.disableConfidentailSave", true);
        }
    },
    openNewTestsComponent : function(component, event, helper) {
        var appEvent = $A.get("e.c:B2C_PTP_NewTestCompEvent");
        appEvent.setParams({
            "compid": "c:B2C_PTP_ProductOverview_Middle"
        }).fire();
    },
    onSelectChange : function(component, event, helper) {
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
    },
    handleCountryChange : function(component, event,helper) {        
        var selectedCountry = event.getParam("changedCountry");
        if (selectedCountry == '' || selectedCountry == null || selectedCountry == undefined || selectedCountry == '--None--') {
            
            component.find("countryPicklist").B2B2C_PicklistException(true,true);
        }
        else{
            
            
            var countryStateDependency = component.get("v.countryStateDependency");
            var country = component.find("countryPicklist");
            var countryVal = country.get("v.fieldValue");
            var loc = component.get("v.locale");
            var locArray = loc.split("_");
            var errMsgCountry = component.get("v.ValidationMsgCountry");
            
            if(	(locArray[1] == "RW" || locArray[1] == "SA") && (countryVal != "AE" && countryVal != "QA" && countryVal != "KW" && countryVal != "BH" && countryVal != "OM" && countryVal != "LB" && countryVal != "JO" && countryVal != "IQ" && countryVal != "SA" )){
                
                component.find("countryPicklist").B2B2C_PicklistException(true,true);         
                
                // window.scrollTo(0, 0);
                
            }
            else if(locArray[1] != "RW" && locArray[1] != "SA" && locArray[1] != countryVal ){
                
                component.find("countryPicklist").B2B2C_PicklistException(true,true);                        
                
                //  window.scrollTo(0, 0);
                
            }
                else{
                    component.set("v.exceptionMessage",'');
                    console.log('***in handleCountryChange'+JSON.stringify(countryStateDependency));
                    helper.onCountryChange(component, event,helper, selectedCountry, countryStateDependency);
                    component.find("countryPicklist").B2B2C_PicklistException(false,true);
                }
        }
    },
    
    clearErrorMessages : function(component, event) {
        var filedAuraId = event.getSource().getLocalId(),
            fieldId = component.find(filedAuraId);
        fieldId.set("v.errors", null);
        $A.util.removeClass(fieldId, 'capture_error');
    },
    validateFields : function(component,event) {
        //helper.splitSpecialCharactersString(component, event, helper);
        var filedAuraId = event.getSource().getLocalId(),
            fieldId = component.find(filedAuraId),
            errorMessage = '',
            validateClass = '',
            enlistmentValidationStructure = component.get("v.enlistmentValidationStructure"),
            fieldValue = Array.isArray(fieldId)? fieldId[0].get("v.value"):fieldId.get("v.value");
        //1044070 Start
        switch (filedAuraId) {
            case "statePicklist":
                errorMessage = (!fieldValue || fieldValue == null || fieldValue == '--None--') ? $A.get("$Label.c.B2C_PTP_StateValidation") : null;
                break;
            case "cityId":
                 if(!fieldValue || fieldValue == null || fieldValue == undefined){
                    errorMessage = $A.get("$Label.c.B2C_PTP_CityValidation") +'\n';
                }
                else{
                    errorMessage ='';
                }
                for(var i = 0; i < enlistmentValidationStructure.length; i=i+1){
                    if(enlistmentValidationStructure[i].Field_API_Name__c != null && enlistmentValidationStructure[i].Field_API_Name__c != undefined){
                        if(enlistmentValidationStructure[i].Field_API_Name__c == 'ShippingCity' && enlistmentValidationStructure[i].Active__c){
                            var specialCharacters = enlistmentValidationStructure[i].Allowed_Special_Characters__c;
                             specialCharacters = specialCharacters + ' ';
                            var minimumLength = enlistmentValidationStructure[i].minimumLength__c;
                            var maximumLength = enlistmentValidationStructure[i].maximumLength__c;
                            if(minimumLength != null && minimumLength != undefined){
                                if(fieldValue.length < minimumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                            if(maximumLength != null && maximumLength != undefined){
                                if(fieldValue.length > maximumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                            if(specialCharacters != null && specialCharacters != undefined){
                                for(var j = 0; j < fieldValue.length; j=j+1){ 
                                    var ignoreCaseSpecialCharacters = specialCharacters.toLowerCase();
                                    var ignoreCaseFieldValue = fieldValue[j].toLowerCase();
                                    if(!ignoreCaseSpecialCharacters.includes(ignoreCaseFieldValue)){
                                        if(enlistmentValidationStructure[i].Error_Message_Characters__c != null && enlistmentValidationStructure[i].Error_Message_Characters__c != undefined)
                                            errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Characters__c;
                                        break;
                                    }
                                }
                            }
                        }
                    }      
                }
                break;
            case "zipId":
                if(!fieldValue || fieldValue == null || fieldValue == undefined){
                    errorMessage = $A.get("$Label.c.B2C_PTP_ZipValidation") +'\n';
                }
                else{
                    errorMessage ='';
                }
                for(var i = 0; i < enlistmentValidationStructure.length; i=i+1){
                    if(enlistmentValidationStructure[i].Field_API_Name__c != null && enlistmentValidationStructure[i].Field_API_Name__c != undefined){
                        if(enlistmentValidationStructure[i].Field_API_Name__c == 'ShippingPostalCode' && enlistmentValidationStructure[i].Active__c){
                            var specialCharacters = enlistmentValidationStructure[i].Allowed_Special_Characters__c;
                            var minimumLength = enlistmentValidationStructure[i].minimumLength__c;
                            var maximumLength = enlistmentValidationStructure[i].maximumLength__c;
                            if(minimumLength != null && minimumLength != undefined){
                                if(fieldValue.length < minimumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                            if(maximumLength != null && maximumLength != undefined){
                                if(fieldValue.length > maximumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                            if(specialCharacters != null && specialCharacters != undefined){
                                for(var j = 0; j < fieldValue.length; j=j+1){ 
                                    var ignoreCaseSpecialCharacters = specialCharacters.toLowerCase();
                                    var ignoreCaseFieldValue = fieldValue[j].toLowerCase();
                                    if(!ignoreCaseSpecialCharacters.includes(ignoreCaseFieldValue)){
                                        if(enlistmentValidationStructure[i].Error_Message_Characters__c != null && enlistmentValidationStructure[i].Error_Message_Characters__c != undefined)
                                            errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Characters__c;
                                        break;
                                    }
                                }
                            }
                        }
                    }      
                }
                break;
//commented
           /* case "mobileCountry":
                if(!fieldValue || fieldValue == null || fieldValue == undefined){
                    errorMessage = $A.get("$Label.c.B2C_PTP_PhoneCodeValidation") +'\n';
                }
                else{
                    errorMessage ='';
                }
                for(var i = 0; i < enlistmentValidationStructure.length; i=i+1){
                    if(enlistmentValidationStructure[i].Field_API_Name__c != null && enlistmentValidationStructure[i].Field_API_Name__c != undefined){
                        if(enlistmentValidationStructure[i].Field_API_Name__c == 'Area Code' && enlistmentValidationStructure[i].Active__c){
                            var specialCharacters = enlistmentValidationStructure[i].Allowed_Special_Characters__c;
                           var minimumLength = enlistmentValidationStructure[i].minimumLength__c;
                            var maximumLength = enlistmentValidationStructure[i].maximumLength__c;
                            if(minimumLength != null && minimumLength != undefined){
                                if(fieldValue.length < minimumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                            if(maximumLength != null && maximumLength != undefined){
                                if(fieldValue.length > maximumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                            if(specialCharacters != null && specialCharacters != undefined){
                                for(var j = 0; j < fieldValue.length; j=j+1){ 
                                    var ignoreCaseSpecialCharacters = specialCharacters.toLowerCase();
                                    var ignoreCaseFieldValue = fieldValue[j].toLowerCase();
                                    if(!ignoreCaseSpecialCharacters.includes(ignoreCaseFieldValue)){
                                        if(enlistmentValidationStructure[i].Error_Message_Characters__c != null && enlistmentValidationStructure[i].Error_Message_Characters__c != undefined)
                                            errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Characters__c;
                                        break;
                                    }
                                }
                            }
                        }
                    }      
                }
                break; 
            case "mobileId":
                if(!fieldValue || fieldValue == null || fieldValue == undefined){
                    errorMessage = $A.get("$Label.c.B2C_PTP_PhoneValidation") +'\n';
                }
                else{
                    errorMessage ='';
                }
                for(var i = 0; i < enlistmentValidationStructure.length; i=i+1){
                    if(enlistmentValidationStructure[i].Field_API_Name__c != null && enlistmentValidationStructure[i].Field_API_Name__c != undefined){
                        if(enlistmentValidationStructure[i].Field_API_Name__c == 'MobileNumber' && enlistmentValidationStructure[i].Active__c){
                            var specialCharacters = enlistmentValidationStructure[i].Allowed_Special_Characters__c;
                            var minimumLength = enlistmentValidationStructure[i].minimumLength__c;
                            var maximumLength = enlistmentValidationStructure[i].maximumLength__c;
                            if(fieldValue ==undefined) fieldValue = "";
                            if(minimumLength != null && minimumLength != undefined){
                                if(fieldValue.length < minimumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                            if(maximumLength != null && maximumLength != undefined){
                                if(fieldValue.length > maximumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                           if(specialCharacters != null && specialCharacters != undefined){
                                for(var j = 0; j < fieldValue.length; j=j+1){ 
                                    var ignoreCaseSpecialCharacters = specialCharacters.toLowerCase();
                                    var ignoreCaseFieldValue = fieldValue[j].toLowerCase();
                                    if(!ignoreCaseSpecialCharacters.includes(ignoreCaseFieldValue)){
                                        if(enlistmentValidationStructure[i].Error_Message_Characters__c != null && enlistmentValidationStructure[i].Error_Message_Characters__c != undefined)
                                            errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Characters__c;
                                        break;
                                    }
                                }
                            }
                        }
                    }      
                }
                break; */
            case "houseNumberLocale":
                errorMessage = (!fieldValue || fieldValue == null || fieldValue == undefined) ? $A.get("$Label.c.B2C_PTP_HouseNumValidation") : null;
                break;
            case "streetId":
                if(!fieldValue || fieldValue == null || fieldValue == undefined){
                    errorMessage = $A.get("$Label.c.B2C_PTP_StreetNumValidation") +'\n';
                }
                else{
                    errorMessage ='';
                }
                for(var i = 0; i < enlistmentValidationStructure.length; i=i+1){
                    if(enlistmentValidationStructure[i].Field_API_Name__c != null && enlistmentValidationStructure[i].Field_API_Name__c != undefined){
                        if(enlistmentValidationStructure[i].Field_API_Name__c == 'ShippingStreet__c' && enlistmentValidationStructure[i].Active__c){
                            var specialCharacters = enlistmentValidationStructure[i].Allowed_Special_Characters__c;
                             specialCharacters = specialCharacters + ' ';
                            var minimumLength = enlistmentValidationStructure[i].minimumLength__c;
                            var maximumLength = enlistmentValidationStructure[i].maximumLength__c;
                            if(minimumLength != null && minimumLength != undefined){
                                if(fieldValue.length < minimumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                            if(maximumLength != null && maximumLength != undefined){
                                if(fieldValue.length > maximumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                            if(specialCharacters != null && specialCharacters != undefined){
                                for(var j = 0; j < fieldValue.length; j=j+1){ 
                                    var ignoreCaseSpecialCharacters = specialCharacters.toLowerCase();
                                    var ignoreCaseFieldValue = fieldValue[j].toLowerCase();
                                    if(!ignoreCaseSpecialCharacters.includes(ignoreCaseFieldValue)){
                                        if(enlistmentValidationStructure[i].Error_Message_Characters__c != null && enlistmentValidationStructure[i].Error_Message_Characters__c != undefined)
                                            errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Characters__c;
                                        break;
                                    }
                                }
                            }
                        }
                    }      
                }
                break;
            case "lastNameId":
                errorMessage = (!fieldValue || fieldValue == null)? $A.get("$Label.c.B2C_PTP_LastnameValidation") : null;
                break;
            case "firstNameId":
                errorMessage = (!fieldValue || fieldValue == null) ? $A.get("$Label.c.B2C_PTP_FirstnameValidation") : null;
                break;
            case "streetIdLocale":
                errorMessage = (!fieldValue || fieldValue == null || fieldValue == undefined) ? $A.get("$Label.c.B2C_PTP_HouseNumValidation").replace(".","") + " & " + $A.get("$Label.c.B2C_PTP_StreetName") + "." : null;
                break;
            case "houseNumberId":
                if(!fieldValue || fieldValue == null || fieldValue == undefined){
                    errorMessage = $A.get("$Label.c.B2C_PTP_HouseNumValidation") +'\n';
                }
                else{
                    errorMessage ='';
                }
                for(var i = 0; i < enlistmentValidationStructure.length; i=i+1){
                    if(enlistmentValidationStructure[i].Field_API_Name__c != null && enlistmentValidationStructure[i].Field_API_Name__c != undefined){
                        if(enlistmentValidationStructure[i].Field_API_Name__c == 'Shipping_House_Number__c' && enlistmentValidationStructure[i].Active__c){
                            var specialCharacters = enlistmentValidationStructure[i].Allowed_Special_Characters__c;
                            specialCharacters = specialCharacters + ' ';
                           // console.log('specialCharacters:>>>>'+specialCharacters);
                         var minimumLength = enlistmentValidationStructure[i].minimumLength__c;
                            var maximumLength = enlistmentValidationStructure[i].maximumLength__c;
                            if(minimumLength != null && minimumLength != undefined){
                                if(fieldValue.length < minimumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                            if(maximumLength != null && maximumLength != undefined){
                                if(fieldValue.length > maximumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                           if(specialCharacters != null && specialCharacters != undefined){
                                for(var j = 0; j < fieldValue.length; j=j+1){ 
                                    var ignoreCaseSpecialCharacters = specialCharacters.toLowerCase();
                                    var ignoreCaseFieldValue = fieldValue[j].toLowerCase();
                                    if(!ignoreCaseSpecialCharacters.includes(ignoreCaseFieldValue)){
                                        if(enlistmentValidationStructure[i].Error_Message_Characters__c != null && enlistmentValidationStructure[i].Error_Message_Characters__c != undefined)
                                            errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Characters__c;
                                        break;
                                    }
                                }
                            }
                        }
                    }      
                }
                break;
            case "cityjapanId":
                if(!fieldValue || fieldValue == null || fieldValue == undefined){
                    errorMessage = $A.get("$Label.c.B2C_PTP_CityValidation") +'\n';
                }
                else{
                    errorMessage ='';
                }
                for(var i = 0; i < enlistmentValidationStructure.length; i=i+1){
                    if(enlistmentValidationStructure[i].Field_API_Name__c != null && enlistmentValidationStructure[i].Field_API_Name__c != undefined){
                        if(enlistmentValidationStructure[i].Field_API_Name__c == 'ShippingCity' && enlistmentValidationStructure[i].Active__c){
                            var specialCharacters = enlistmentValidationStructure[i].Allowed_Special_Characters__c;
                             specialCharacters = specialCharacters + ' ';
                            var minimumLength = enlistmentValidationStructure[i].minimumLength__c;
                            var maximumLength = enlistmentValidationStructure[i].maximumLength__c;
                            if(minimumLength != null && minimumLength != undefined){
                                if(fieldValue.length < minimumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                            if(maximumLength != null && maximumLength != undefined){
                                if(fieldValue.length > maximumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                           if(specialCharacters != null && specialCharacters != undefined){
                                for(var j = 0; j < fieldValue.length; j=j+1){ 
                                    var ignoreCaseSpecialCharacters = specialCharacters.toLowerCase();
                                    var ignoreCaseFieldValue = fieldValue[j].toLowerCase();
                                    if(!ignoreCaseSpecialCharacters.includes(ignoreCaseFieldValue)){
                                        if(enlistmentValidationStructure[i].Error_Message_Characters__c != null && enlistmentValidationStructure[i].Error_Message_Characters__c != undefined)
                                            errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Characters__c;
                                        break;
                                    }
                                }
                            }
                        }
                    }      
                }
                break;
            case "zipjapanId":
                if(!fieldValue || fieldValue == null || fieldValue == undefined){
                    errorMessage = $A.get("$Label.c.B2C_PTP_ZipValidation") +'\n';
                }
                else{
                    errorMessage ='';
                }
                for(var i = 0; i < enlistmentValidationStructure.length; i=i+1){
                    if(enlistmentValidationStructure[i].Field_API_Name__c != null && enlistmentValidationStructure[i].Field_API_Name__c != undefined){
                        if(enlistmentValidationStructure[i].Field_API_Name__c == 'ShippingPostalCode' && enlistmentValidationStructure[i].Active__c){
                            var specialCharacters = enlistmentValidationStructure[i].Allowed_Special_Characters__c;
                            var minimumLength = enlistmentValidationStructure[i].minimumLength__c;
                            var maximumLength = enlistmentValidationStructure[i].maximumLength__c;
                            if(minimumLength != null && minimumLength != undefined){
                                if(fieldValue.length < minimumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                            if(maximumLength != null && maximumLength != undefined){
                                if(fieldValue.length > maximumLength){
                                    errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Length__c+'\n';
                                }
                            }
                           if(specialCharacters != null && specialCharacters != undefined){
                                for(var j = 0; j < fieldValue.length; j=j+1){ 
                                    var ignoreCaseSpecialCharacters = specialCharacters.toLowerCase();
                                    var ignoreCaseFieldValue = fieldValue[j].toLowerCase();
                                    if(!ignoreCaseSpecialCharacters.includes(ignoreCaseFieldValue)){
                                        if(enlistmentValidationStructure[i].Error_Message_Characters__c != null && enlistmentValidationStructure[i].Error_Message_Characters__c != undefined)
                                            errorMessage =  errorMessage +enlistmentValidationStructure[i].Error_Message_Characters__c;
                                        break;
                                    }
                                }
                            }
                        }
                    }      
                }
                break;
        }
        //1044070 end
        if (errorMessage) {
            fieldId.set("v.errors", [{message:errorMessage}]);
            component.set("v.isInputValid",false);
        } 
        else{
            fieldId.set("v.errors", null);
        }
    },
})