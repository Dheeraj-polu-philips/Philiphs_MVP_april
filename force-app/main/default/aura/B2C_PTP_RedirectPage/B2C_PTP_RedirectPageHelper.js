({
    getUrlParameter : function(component, event, helper) {
               var sPageURL = decodeURIComponent(window.location.search.substring(1)),
            sURLVariables = sPageURL.split('&'),
            sParameterName,
            i;
   
       
        for (i = 0; i < sURLVariables.length; i++) 
		{   
            
            sParameterName = sURLVariables[i].split('='); 
            
            if (sParameterName[0] === 'ErrorCode') 
			{
                sParameterName[1] === undefined ? true : sParameterName[1];               
            }         
            if(sParameterName[0]=='ErrorDescription')
            { 
			  try 
			  {
				 var obj1 = JSON.parse(sParameterName[1]);
				 var obj = JSON.parse(sParameterName[1], function (key, value) 
				{								
				 if (key == "name") 
				    {
					 if(value="AuthRedirectFlow")
					   {
                           
						 component.set('v.unAuthFlow',true);
						 var reqVal,reqVal1;
						 reqVal1=obj1.data;
						 var action = component.get("c.decrypt");
						 action.setParams({ 'toDecrypt' :reqVal1.split("*").join('=')});
						 action.setCallback(this, function(response) 
						   {
							 var state = response.getState();
                               
							 if (state === "SUCCESS") 
							 {              

								reqVal= response.getReturnValue(); 
                                 
                                component.set("v.LoginDataWrapper",JSON.parse(reqVal));
							    reqVal=JSON.stringify(component.get("v.LoginDataWrapper")); 

						 if(reqVal!=''&& reqVal!=null)
						   {
							  var action = component.get("c.getUserWrapper");    
							  action.setParams({'WrapStr':reqVal});
							  action.setCallback(component, function(response) {
							  var state = response.getState();
                                 //alert('Inside'+state);
							  if (state === "SUCCESS") 
							  {
								var responseVal = response.getReturnValue(); 	
								if(responseVal.dummyUserLogin == true)
									{
                                        
										//window.sessionStorage.setItem("enlistLoginWrapObj", JSON.stringify(responseVal.enlistLoginWrapObj));
										//console.log('do dommy login');
										//console.log('UUID' + JSON.stringify(responseVal.enlistLoginWrapObj));
                                       //alert(sessionStorage.getItem("enlistLoginWrapObj"));
                                       
                                        helper.encrypt(component,JSON.stringify(responseVal.enlistLoginWrapObj));
                                        /*var calltimer= parseInt($A.get("$Label.c.B2C_PTP_CallTimer"));
										   window.setTimeout(
                                           $A.getCallback(function() {
                                        location.replace($A.get("$Label.c.B2C_PTP_Home_URL")+'?language='+component.get("v.LoginDataWrapper.strlang")+'&locale='+component.get("v.LoginDataWrapper.strlocale"));
							            }), calltimer
                                        );  */
									}
								else if(responseVal.enlistLoginWrapObj != null)
									{
										if(responseVal.enlistLoginWrapObj.strErrorMessage != null)
										{
										component.set("v.exceptionMessage",responseVal.enlistLoginWrapObj.strErrorMessage);
										}
									}
				                } 
							    else if (state === "INCOMPLETE") {  				
				                }
								else if (state === "ERROR") 
								{
									var errors = response.getError();
									if (errors) {
										if (errors[0] && errors[0].message) 
										{
										console.log("Error message: " +	errors[0].message);
										}
									} 
									else 
									{
									console.log("Unknown error");
									}
			                 	}
							   });
								$A.enqueueAction(action);
						   } 
                             }
							  else if (state === "INCOMPLETE") {
							  }
					          else if (state === "ERROR") 
							  {
								var errors = response.getError();
								if (errors) 
								{
									if (errors[0] && errors[0].message) 
									{
										console.log("Error message: " + errors[0].message);
									}
						        } 
							    else {
							      console.log("Unknown error");
						        }     
					           }
				            });
				            $A.enqueueAction(action);
                           
						
                        
						}
					}
						
				});
			}
			catch(e)
			{   
			  console.log(e);
			  window.location.replace('/error?'+sPageURL);						
			}           
        }       
        // console.log('Param name : '+sParameterName[0]);
        // console.log('Param value : '+sParameterName[1]);
    }
 },
     encrypt : function(component,strEnlistObj) {
        var action = component.get("c.encrypt");
        action.setParams({ toEncrypt :strEnlistObj  });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
              window.sessionStorage.setItem("enlistLoginWrapObj", response.getReturnValue());
              location.replace($A.get("$Label.c.B2C_PTP_Home_URL")+'?language='+component.get("v.LoginDataWrapper.strlang")+'&locale='+component.get("v.LoginDataWrapper.strlocale"));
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
   /* 
    getUrlParameter : function(component, event, helper) {
        var sPageURL = decodeURIComponent(window.location.search.substring(1)),
            sURLVariables = sPageURL.split('&'),
            sParameterName,
            i;
        
        for (i = 0; i < sURLVariables.length; i++) {
            sParameterName = sURLVariables[i].split('=');
            
            if (sParameterName[0] === 'ErrorCode') {
                sParameterName[1] === undefined ? true : sParameterName[1];
               
            }
            if(sParameterName[0]=='ErrorDescription')
            { 
                try {
                    var obj1 = JSON.parse(sParameterName[1]);
                    var obj = JSON.parse(sParameterName[1], function (key, value) {
                        if (key == "name") {
                            if(value="UnAuthRedirectFlow"){
                                
                                var responseVal=obj1.data;                   
                                if(responseVal!=''&& responseVal!=null)
                                {
                                    
                                    if(responseVal.dummyUserLogin == true){
                                        alert(JSON.stringify(obj1.data));
                                        console.log('do dommy login');
                                        console.log('UUID' + responseVal.enlistLoginWrapObj.strUUID);
                                        var appEvent = $A.get("e.c:B2C_PTP_HomeComponentEvent");
                        appEvent.setParams({            
                            "compid" : "c:B2C_PTP_HomeComponent",
                            "userName": responseVal.enlistLoginWrapObj.strUserName,
                            "UUID" : responseVal.enlistLoginWrapObj.strUUID,
                            "loginForEnlistWrapperObj": responseVal.enlistLoginWrapObj
                        }).fire();
                        var urlEvent = $A.get("e.force:navigateToURL");
                        urlEvent.setParams({
                            "url": 'https://b2cdev-philips1.cs83.force.com/producttesterprogram/s/?param='+JSON.stringify(responseVal.enlistLoginWrapObj)
                        });
                        urlEvent.fire();
                    }else if(responseVal.enlistLoginWrapObj != null){
                        if(responseVal.enlistLoginWrapObj.strErrorMessage != null){
                            component.set("v.exceptionMessage",responseVal.enlistLoginWrapObj.strErrorMessage);
                        }
                    }
                   }
                }
                
            }
                
            });
             }
            catch(e)
            {   
                console.log(e);
              
                window.location.replace('/error?'+sPageURL);
                
            }
            
        }
        
        // console.log('Param name : '+sParameterName[0]);
        // console.log('Param value : '+sParameterName[1]);
    }
        }
        */
})