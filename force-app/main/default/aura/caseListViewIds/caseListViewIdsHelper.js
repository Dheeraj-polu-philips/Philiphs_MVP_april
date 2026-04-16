({
    getURLParameter : function(param) {
        
        var result=decodeURIComponent
        ((new RegExp('[?|&]' + param + '=' + '([^&;]+?)(&|#|;|$)').
          exec(location.search)||[,""])[1].replace(/\+/g, '%20'))||null;
        console.log('Param ' + param + ' from URL = ' + result);
        return result;
    },
    callme : function(component)
    {
       
     var listViewId =   $A.get("$Label.c.caselistViewId"); 
        console.log('***ArrayLst***'+component.get("v.arrlis"));
        var action = component.get("c.updateCasesandActy");
      
        action.setParams({ 
            "caseIdList" : component.get("v.arrlis")
        });
        action.setCallback(this, function(response) {
            var state = response.getState(); 
            window.open("/lightning/o/Case/list?filterName="+listViewId,"_self");

        }); 
        
        $A.enqueueAction(action);
        
        
    },
    checkPermissionSpam: function(component,helper){
        var listViewId =   $A.get("$Label.c.caselistViewId"); 
        var isValid = true;
        var pname;	
        var caseidlist = component.get("v.caseIds");
        console.log('**CaseIds***'+caseidlist);
        var strPrf =   $A.get("$Label.c.B2C_Spam_Case_Restrict_Profiles");
        console.log('**Profiel***'+strPrf);
        var resPrf = strPrf.split(",");
        console.log('#######'+resPrf);
        var count = (strPrf.match(/,/g) || []).length;
        console.log('**Countn**'+count);
        for (var i = 0; i < count + 1; i++) {
            resPrf[i] = resPrf[i].trim();
        }
        
        // get user profile name from user object
        debugger;
        var action1 = component.get("c.getProfileName");
        debugger;
        
        action1.setCallback(this, function(response) { 
            var state = response.getState();
            console.log('^^^^^^'+state);
            pname = response.getReturnValue();
            console.log('**Profile name***'+pname);
          
            if(state == "SUCCESS")
            {
                debugger;
                for (var i = 0; i < count + 1; i++) {
                    if (pname == resPrf[i]) {
                        alert("You don't have enough permissions to perform this action. Please contact System Administrator ");
                        isValid = false;
                        window.open("/lightning/o/Case/list?filterName="+listViewId,"_self");
                    }
                }
                var res = caseidlist.split(",");
                console.log(res.length);
                var arr= [] ;
                for(var i=0;i<res.length;i++){
                    arr[i] = res[i];
                }
               
                console.log(arr);
                console.log(typeof arr);
                component.set("v.arrlis",arr);
                console.log('***ArrayLst***'+component.get("v.arrlis"));
                if (isValid == true) {
                    if (arr[0] == null || arr[0] == '') {
                        alert('Please select at least one case.');
                        window.open("/lightning/o/Case/list?filterName="+listViewId,"_self");
                    } else {
                        this.callme(component);
                    }
                } 
            }
        });
         $A.enqueueAction(action1);
         
        
    }     
    
})