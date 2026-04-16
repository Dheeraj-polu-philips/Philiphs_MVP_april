({
    handleRefreshListEvent : function(component,event,helper) {
        var calltimer= parseInt($A.get("$Label.c.B2C_PTP_CallTimer"));
        var urlParams = helper.getQueryParams(component, event, location.search);
        var waitingPanel = component.find("waitingPanel");
        $A.util.removeClass(waitingPanel, 'slds-hide');
        //isLoggedIn
        var userVar = component.get("v.userObj");
        var loginEnlistUserVar = component.get('v.loginForEnlistWrap');
        var userUUID;
        component.set("v.isLoggedIn",false);
       // console.log('eNLSIST '+JSON.stringify(loginEnlistUserVar) );
       // console.log('userVar '+JSON.stringify(userVar) );
        if(sessionStorage.getItem("enlistLoginWrapObj")!=''&&sessionStorage.getItem("enlistLoginWrapObj")!=null)
        {   //var enlist=JSON.parse(sessionStorage.getItem("enlistLoginWrapObj"));
            helper.decrypt(component,sessionStorage.getItem("enlistLoginWrapObj"));          
        }
       
  window.setTimeout(
   $A.getCallback(function() {
        loginEnlistUserVar = component.get('v.loginForEnlistWrap');            
        if(userVar != null && userVar.UserType == 'CspLitePortal'){
            userUUID = userVar.FederationIdentifier;
            component.set("v.isLoggedIn",true);
        }else if(loginEnlistUserVar != null){
            userUUID = loginEnlistUserVar.strUUID;
            component.set("v.isLoggedIn",true);
        }
        if((userVar != 'undefined' && userVar != null && userVar.UserType == 'CspLitePortal') ){
            component.set("v.isLoggedIn",true);
        }
       
        component.set("v.userUUID",userUUID);
        helper.retrieveUserDetails(component, event, helper); 
        helper.fetchProductTests(component,event,userUUID);
        helper.fetchLatestProductTest(component,event,userUUID);
        helper.getAuthURL(component, event, helper,urlParams.locale); 
        $A.util.addClass(waitingPanel, 'slds-hide');   
         }), calltimer
        );
    },
   handleLogin:function(component, event, helper) { 
        var params = {};
        var ptestid = event.target.getAttribute('data-testid');
        //console.log('Test id=='+ptestid);
        sessionStorage.setItem("page","EnlistPage");
        sessionStorage.setItem("prodTestId",ptestid);
		//var urlEvent = $A.get("e.force:navigateToURL");       
        params.compId = event.target.getAttribute('data-compid');
        if(params.compId=='c:B2C_PTP_LoginForm')
        {
           var urlValue=component.get('v.url'); 
            window.open(urlValue,'_top')
		  philips.analytics.trackConversion ({
                name:"interaction",
                description:"button:login_or_register"
            });
            
        }
       
      /* urlEvent.setParams({
           "url": urlValue,
           "isredirect":true
       });*/
       
      // urlEvent.fire();
       
   },
    loadMoreRecords : function(component,event,helper){  
        //Added below to tarck load more button click
        var PageName = component.get("v.PageName");
        philips.analytics.trackConversion({
            name: "interaction",
            description: "link:load_more",
            pagename: PageName
        });		
        // ends here
        var cmpEvent = component.getEvent("productTestEvt");
        cmpEvent.fire();
    },    
    openTestDetailComponent : function(component, event, helper) {
        
        var testid = event.target.getAttribute('data-testid');
        //Added below to track see more button per test
        var testname = event.target.getAttribute('data-testname').replace(/ /g,"_");
        console.log(testname);
        var PageName = component.get("v.PageName");
        //document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
        document.querySelector("[name='PHILIPS.METRICS.PAGENAME']").remove(); 
        var OmintureMetaPageName = document.createElement('meta');  
        OmintureMetaPageName.name ="PHILIPS.METRICS.PAGENAME" ;
        OmintureMetaPageName.content = PageName;
        document.getElementsByTagName('head')[0].appendChild(OmintureMetaPageName);
        
        philips.analytics.trackConversion({
            name: "interaction",
            description: "button:see_more" + ":" + PageName + ":" + testname,
            pagename: PageName
        });
        //ends here
        var appEvent = $A.get("e.c:B2C_PTP_TestDetailClickEvent");
        appEvent.setParams({            
            "productTestId" : testid,
            "compid": "c:B2C_PTP_TestDetail"
        }).fire();
    },
    openTestEnlistComponent : function(component, event, helper) {
        //Added below to track enlist button
        var testname = event.target.getAttribute('data-testname').replace(/ /g,"_");
        console.log("55 in prodt test record: "+ testname);
        var PageName = component.get("v.PageName");
        //document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
        document.querySelector("[name='PHILIPS.METRICS.PAGENAME']").remove(); 
        var OmintureMetaPageName = document.createElement('meta');  
        OmintureMetaPageName.name ="PHILIPS.METRICS.PAGENAME" ;
        OmintureMetaPageName.content = PageName;
        document.getElementsByTagName('head')[0].appendChild(OmintureMetaPageName);
        philips.analytics.trackConversion({
            name: "interaction",
            description: "button:enlist" + ":" + PageName + ":" + testname,
            pagename: PageName
        });
        //ends here
        var enlistWrapperVar = component.get("v.loginForEnlistWrap");
        var oldLogin = component.get("v.oldLogin");
        var ignoreTwiceVar;        
        var testid = event.target.getAttribute('data-testid');
        var appEvent = $A.get("e.c:B2C_PTP_EnlistTestEvent");
        appEvent.setParams({            
            "productTestId" : testid,
            "compid": "c:B2C_PTP_EnlistComponent",
            "enlistWrapper" : enlistWrapperVar,
            "ignoreTwice" : true,
            "oldLogin":false
           
        }).fire();
    },
    openLoginForEnlistComponent : function(component, event, helper){
        var pttestid = event.target.getAttribute('data-testid');
        var oldlogin = component.get("v.oldLogin");
        console.log('oldLogin='+oldlogin);
        if(oldlogin){
            var appEvent = $A.get("e.c:B2C_PTP_LoginForEnlistEvent");
            appEvent.setParams({            
                "productTestId" : pttestid,
                "compid": "c:B2C_PTP_LoginForm",
                "enlistOnly" : true,
                 "oldLogin":false
            }).fire();
        }
        
    }
})