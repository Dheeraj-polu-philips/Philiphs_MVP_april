({getQueryParams: function(component, event, url) {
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
    } , 
    fetchProductTests : function(component,event,userUUID) {
        //Added Below code till line 13 to get into if only for the first time.
        var newLimitValue = component.get("v.newLimitVar");
        var limitValue = component.get("v.limitVar");
        if(newLimitValue == null)
        {
        	var limitVarRecords = limitValue;
        }
        else
        {
       		 limitVarRecords = newLimitValue;
        }
        var LocaleID,strmode;
        var strUrl = location.search;
        var strUrlArray = strUrl.split('?');
        strUrl = strUrlArray[1];
        strUrlArray = strUrl.split('&');
        var LocaleID;
        for (var i = 0; i < strUrlArray.length; i++){            
            var newstrArray = strUrlArray[i].split('=');
            if(newstrArray[0] == "locale"){
                LocaleID = newstrArray[1];
            } 
            if(newstrArray[0] == "language"){
                if(newstrArray[1] == 'cy')
                {
                component.set("v.lang", 'en_US'); 
                }
                else
                {
                component.set("v.lang", newstrArray[1]); 
                }
               } 
            if(newstrArray[0] == "mode"){
                strmode = newstrArray[1];
                component.set("v.previewMode", strmode); 
            } 
        }        
        component.set("v.loc", LocaleID);
        var action = component.get("c.getProductTestsRecords");
        action.setParams({ defaultRecords : limitVarRecords,
                          strLocale : LocaleID,
                          userUUID : userUUID});
        action.setCallback(this, function(response) {
            var state = response.getState();
             if (state === "SUCCESS") {        
                component.set("v.ProductTests", response.getReturnValue());
                //Changing newLimitVar addition
              	var newLimitVar = limitVarRecords + limitValue;
                component.set("v.newLimitVar", newLimitVar);
                var loadedProducts = response.getReturnValue().length + 1;
                component.set("v.loadedProductTests", loadedProducts);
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
    
    fetchLatestProductTest : function(component,event,userEmail) {
        var action = component.get("c.getLatestProductTest");
        action.setParams({ strLocale : component.get("v.loc"),
                          userUUID : userEmail});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                
                var productTestJSON = response.getReturnValue();                
                component.set("v.latestProduct",productTestJSON[0]);
                component.set("v.totalProductTests",productTestJSON.length);
                var loadedProducts = component.get("v.loadedProductTests");
                var totalProducts = component.get("v.totalProductTests");
                if(loadedProducts >= totalProducts){
                    component.set("v.disabledLoadMore",true);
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
    } ,
  getAuthURL: function(component, event,helper,locale) {
    
        var action = component.get("c.getLoginOrRegisterURL");    
       action.setParams({'locale':locale});
        action.setCallback(component, function(response) {
         var state = response.getState();
            if (state === "SUCCESS") {
                var authURL = response.getReturnValue();                
            
             // component.set("v.url","https://b2csit-philips1.cs105.force.com/producttesterprogram/services/auth/sso/Akamai_IDP");
           if(authURL != null){
                component.set("v.Regurl",authURL.regUrl);
                component.set("v.url",authURL.loginUrl);
                component.set("v.oldLogin",authURL.oldLogin);  
                }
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
    },
  retrieveUserDetails: function(component, event, helper) {
        var action = component.get("c.getLoggedinUser");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var loggedUser = response.getReturnValue();
             //   component.set("v.LoggedInUser", response.getReturnValue()); 
                if(loggedUser!= null){
               //     component.set("v.isLoggedIn",true); 
                }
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
  decrypt : function(component,strEnlistObj) {
        var action = component.get("c.decrypt");
        action.setParams({ toDecrypt :strEnlistObj  });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                 var enlist=JSON.parse(response.getReturnValue());
                 component.set('v.loginForEnlistWrap',enlist);
              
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
})