({	
    handleTestDetailClickEvent : function(component, event, helper){      
        console.log(component.get("v.testId"));
        /*var PageName = component.get("v.PageName");
        document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
        philips.analytics.trackAjax({
            pagename:PageName
        });*/
        //document.title = "Test Detail";
        var params = { compId: "c:B2C_PTP_TestDetail" },
            urlParams = helper.getQueryParams(component, event, location.search),
            language = (urlParams.language) ? urlParams.language : '',
            locale = (urlParams.locale) ? urlParams.locale : '',
            testNumber = (urlParams.testNumber) ? urlParams.testNumber : '',
            page,id;
        
        component.set("v.locale", locale);
        component.set("v.testnumber", testNumber);
        helper.retrieveProductTest(component, event);
        var dummyUser = component.get("v.dummyUserName");
        //console.log("dummyUser :"+dummyUser);
        window.scrollTo(0, 0);
        var userVar = component.get("v.userObj");
        console.log('userVar-->'+userVar);
        var dummyUserVar = component.get("v.dummyUserName");
        if((userVar != 'undefined' && userVar != null && userVar.UserType == 'CspLitePortal') ||(dummyUserVar != 'undefined' && dummyUserVar != null) ){
            component.set("v.isLoggedIn",true);
        }
        helper.getAuthURL(component, event, helper,locale); 
        //alert(component.get("v.staticRecordId"));
        helper.helperFile(component, event, helper);
        
        var appEvent = $A.get("e.c:B2C_PTP_OmnitureEvent");
        var PageName = component.get("v.PageName");
        appEvent.setParams({
            "pageName" : PageName});
        console.log('PageName1301=='+component.get("v.PageName"));
 
        appEvent.fire();
    },
    scrollToFindOut: function(component, event, helper){
        var scrollStep = document.getElementsByClassName("column--profile")[0].offsetTop;
        window.scrollTo( 0, (scrollStep - 30) );
    },
    openTestEnlistComponent : function(component, event, helper) {
        //Added below to track enlist button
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
            description: "button:enlist" + ":" + PageName + ":" + testname,
            pagename: PageName
        });
        //ends here
        var testid = event.target.getAttribute('data-testid');
        if(testid == null)
        {
            testid = component.get("v.testnumber");
        }
        var appEvent = $A.get("e.c:B2C_PTP_EnlistTestEvent");
        appEvent.setParams({            
            "productTestId" : testid,
            "compid": "c:B2C_PTP_EnlistComponent"
        }).fire();
    },
    openLoginComponent: function(component, event, helper) {
        //compId = 'c:B2C_PTP_LoginForm';
        var appEvent = $A.get("e.c:B2C_PTP_HowItWorksComponentEvent");
        appEvent.setParams({            
            "compid": "c:B2C_PTP_LoginForm"
        });
        appEvent.fire();
    },
    indicatorClick : function(component, event,helper){
        helper.indicatorClick(component, event,helper);
    },
    
    navigatRightClick : function(component, event,helper){
        helper.navigatRightClick(component, event,helper);
    },
    navigatLeftClick : function(component, event,helper){
        helper.navigatLeftClick(component, event,helper);   
    },
    parentNavigatRightClick : function(component, event,helper){
        helper.parentNavigatRightClick(component, event,helper);
    },
    parentNavigatLeftClick : function(component, event,helper){
        helper.parentNavigatLeftClick(component, event,helper);
    },
     handleLogin:function(component, event, helper) { 
        var params = {};
        var testid;
         if(event.target.getAttribute('data-testid')!=null && event.target.getAttribute('data-testid')!=undefined)
          testid = event.target.getAttribute('data-testid');
         else
          testid=component.get('v.testnumber');
        sessionStorage.setItem("page","EnlistPage");
        sessionStorage.setItem("prodTestId",testid);
		   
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
  
       
   }
    
})