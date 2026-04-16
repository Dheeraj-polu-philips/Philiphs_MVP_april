({
	doInit : function(component, event, helper) {  
      var locale;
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
         if(sessionStorage.getItem("locale")!=null)
        {          locale=sessionStorage.getItem("locale");
                   sessionStorage.removeItem("locale");
        }
        if(locale=='ru_RU')
        {
            window.location.replace($A.get("$Label.c.B2C_PTP_UDI_LogoutUrlRussia")+'?client_id='+$A.get("$Label.c.B2C_PTP_UDI_ClientIDRussia")+'&post_logout_redirect_uri='+$A.get("$Label.c.B2B2C_Post_LogoutUrl"));
        }
        else{
                    window.location.replace($A.get("$Label.c.B2C_PTP_UDI_LogoutUrl")+'?client_id='+$A.get("$Label.c.B2C_PTP_UDI_ClientID")+'&post_logout_redirect_uri='+$A.get("$Label.c.B2B2C_Post_LogoutUrl"));
        }
	}
    


})