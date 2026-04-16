({
    udiSessionCheckFun : function(component) {
        //window.location.replace("https://stg.accounts.philips.com/c2a48310-9715-3beb-895e-000000000000/login/authorize?client_id=0def3d52-035d-4289-8509-cfa411174227&scope=openid profile email phone&response_type=code&prompt=none&redirect_uri=https://b2csit-philips1.cs105.force.com/producttesterprogram/s/backtoptp&state=xyzAB123&ui_locales=en-GB&claims="+$A.get("$Label.c.B2C_PTP_Claims1") + " " + $A.get("$Label.c.B2C_PTP_Claims2"));
        console.log('hello init');
        var action = component.get("c.getredirectURL");
        
        //  var localeparam = document.getElementsByTagName("html")[0].getAttribute("lang");
       // console.log("localeparam: " + localeparam);
      //  action.setParams({'locale':localeparam});
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('error',response.getError());
            console.log('state', state);
            if (state === "SUCCESS") {
                var authURL = response.getReturnValue();
                console.log("authURL: " + authURL);
                //alert("authURL: " + authURL);
                window.location.replace(authURL);
            }
            
        });
        $A.enqueueAction(action); 
        
    } 
})