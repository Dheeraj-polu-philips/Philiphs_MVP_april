({
    initFun : function(component, event, helper) {
        var logout = $A.get("$Label.c.B2C_PTP_UDI_BacktoApp_LogoutURL");
        var home = $A.get("$Label.c.B2C_PTP_Home_URL");
        var locationVal= location.search.split('?');
         // alert('locationVal>>>>>>>'+locationVal);
        var UDICode=locationVal.toString().search("code");
       //alert('UDICode>>>>>'+UDICode);
        if(UDICode>=0){
            //homepage
           // alert('UDICode>>>>>Home>>'+UDICode);
          window.location.replace(home);
             //window.location.replace("https://b2csit-philips1.cs105.force.com/producttesterprogram/s/");
        }
        else{
            //logout
            console.log('UDICode>>>>>logout>>'+UDICode);
            //alert('UDICode>>>>>logout>>'+UDICode);
            window.location.replace(logout);
            //window.location.replace("https://b2csit-philips1.cs105.force.com/producttesterprogram/s/logout");
        }
        
    }
})