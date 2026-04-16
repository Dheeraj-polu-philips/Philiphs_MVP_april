({
    doInit: function(component, event, helper){                                           
        var CurrentPath = document.URL;        
        var page = CurrentPath.split("/");        
        var pagenamevalue = page[page.length - 1];
        var pagevalue = page[page.length - 2];       
        if(pagenamevalue == $A.get("$Label.c.B2B2C_SubscriberListView")){
            var subscriberTab = component.find('subscriberid');
            $A.util.addClass(subscriberTab, 'active');
        }
        if(pagenamevalue == $A.get("$Label.c.B2B2C_MyProgramListView")){
            var myProgramTab =  component.find('myProgramid');
            $A.util.addClass(myProgramTab, 'active');            
        }
        if(pagevalue == 'Case'){
            var myCaseTab =  component.find('caseid');
            $A.util.addClass(myCaseTab, 'active');            
        }
        if(pagenamevalue == $A.get("$Label.c.B2B2C_CommunityPage_EnrollmentNavigation")){
            var myEnrollmentTab =  component.find('enrollmentid');
            $A.util.addClass(myEnrollmentTab, 'active');            
        }
        if(pagenamevalue == $A.get("$Label.c.B2B2C_OrderListView")){
          var myDeviceFulfillmentTab =  component.find('deviceFulfilmentid');
            $A.util.addClass(myDeviceFulfillmentTab, 'active');            
        }
        if(CurrentPath == $A.get("$Label.c.B2B2C_CommunityURL")){
            var homeTab = component.find('homeid');
            $A.util.addClass(homeTab, 'active');
        }    
        
        var staticCaseUrl = $A.get("$Label.c.B2B2C_CommunityURL") +$A.get("$Label.c.B2B2C_CommunityPage_CaseNavigation");
        var staticEnrollmentUrl = $A.get("$Label.c.B2B2C_CommunityURL") +$A.get("$Label.c.B2B2C_CommunityPage_EnrollmentNavigation");
        var staticSubscriberUrl = $A.get("$Label.c.B2B2C_CommunityURL")+$A.get("$Label.c.B2B2C_CommunityPage_AccountNavigation")+$A.get("$Label.c.B2B2C_SubscriberListView");
        var staticmyProgramUrl = $A.get("$Label.c.B2B2C_CommunityURL")+$A.get("$Label.c.B2B2C_CommunityPage_AccountNavigation")+$A.get("$Label.c.B2B2C_MyProgramListView");      
        var staticGlobalSearchUrl = $A.get("$Label.c.B2B2C_CommunityURL") +$A.get("$Label.c.B2B2C_CommunityPage_GlobalSearchNavigation");
        var orderUrl = $A.get("$Label.c.B2B2C_CommunityURL") +$A.get("$Label.c.B2B2C_CommunityPage_OrderNavigation")+$A.get("$Label.c.B2B2C_OrderListView");
        var staticQlikReportstUrl = $A.get("$Label.c.B2B2C_CommunityURL") +'qlik';
        var referralsUrl = $A.get("$Label.c.B2B2C_CommunityURL") +'referrals';
        component.set("v.reportUrl", staticQlikReportstUrl);
        component.set("v.referralUrl", referralsUrl);
        component.set("v.caseUrl", staticCaseUrl);
        component.set("v.enrollmentUrl", staticEnrollmentUrl);
        component.set("v.subscriberUrl", staticSubscriberUrl);
        component.set("v.myProgramUrl", staticmyProgramUrl);
        component.set("v.globalSearchUrl", staticGlobalSearchUrl);
        component.set("v.orderUrl", orderUrl);
        
        var action = component.get("c.loggedInUser");          
        action.setCallback(this, function(response) {
            var state = response.getState();            
            if (state === "SUCCESS") {
                var data = response.getReturnValue();
                var profiles = $A.get("$Label.c.B2B2C_NotificationProfiles").split(",");                
                component.set("v.adminUser", data);
                var staticMyProfileUrl = $A.get("$Label.c.B2B2C_CommunityURL")+'profile/'+ data.Id;
                component.set("v.myProfileUrl", staticMyProfileUrl);
                var staticMySettingsUrl = $A.get("$Label.c.B2B2C_CommunityURL")+'settings/'+ data.Id;
                component.set("v.mySettingsUrl", staticMySettingsUrl);                   
                if(data.Profile.Name == $A.get("$Label.c.B2B2C_Profiles_AllEnrollmentTabAccess")){             
                    component.set("v.standardUser", true);              
                }  
                if(data.Profile.Name == profiles[0] || data.Profile.Name == profiles[1]){	//US279806 - Added the condition for new admin profile                    
                    helper.fetchNotification(component,event,helper);   
                    component.set("v.adminUser", true);              
                }
                else{                    
                    component.set("v.adminUser", false); 
                }
            }
        });
        $A.enqueueAction(action);        
    },
    
    LogoutPortal : function(component, event) {
        var label = $A.get("$Label.c.B2B2C_LogoutUrl");	        
        sessionStorage.setItem("ReduceCount", ''); 
        // window.location.replace(label);
        document.location= label;      
    },
    
    searchOpen : function(component, event, helper) {
        var searchId = component.find("searchId");
        $A.util.addClass(searchId, 'searchOpen');
		
		var extLinkPopup = component.find("extLink");
        $A.util.removeClass(extLinkPopup, 'popup-show');
        window.scrollTo(0, 0);
        var headerId = component.find("headerId");
        $A.util.removeClass(headerId, 'open-ext-popup');
    },
    searchClose : function(component, event, helper) {
        var searchId = component.find("searchId");
        $A.util.removeClass(searchId, 'searchOpen');
    },
    navOpen : function(component, event, helper) {
        var navSectionId = component.find("navSectionId");
        var navLayOutId = component.find("navLayOutId");
        $A.util.addClass(navSectionId, 'NavOpenMob');
        $A.util.addClass(navLayOutId, 'showNavLayout');
    },
    navClose : function(component, event, helper) {
        var navSectionId = component.find("navSectionId");
        var navLayOutId = component.find("navLayOutId");
        $A.util.removeClass(navSectionId, 'NavOpenMob');
        $A.util.removeClass(navLayOutId, 'showNavLayout');
    },
    openGlobalSearch: function(component, event){
        var searchtext = component.find("search-text").get("v.value");
        if(searchtext =='' || searchtext ==null){
            searchtext='';
        }
        var searchInputText = encodeURIComponent(searchtext);
        var staticGlobalSearchUrl = $A.get("$Label.c.B2B2C_CommunityURL") +'customglobalsearch';
        var searchUrl = staticGlobalSearchUrl+'?searchText='+searchInputText;        
        component.set("v.globalSearchUrl", searchUrl); 
        if(event.getParams().keyCode == 13){
            location.href = searchUrl;
        }
    },
    refreshNotif:function(component,event,helper){        
        component.set("v.NotifyCount",'0');        
        sessionStorage.setItem("ReduceCount", '1');        
    },
	showPopup:function(component,event,helper){
        //console.log('in showPopup');
        var extLinkPopup = component.find("extLink");
        $A.util.addClass(extLinkPopup, 'popup-show');
        var headerId = component.find("headerId");
        $A.util.addClass(headerId, 'open-ext-popup');
    },  
    closePopup:function(component,event,helper){
        //console.log('in closePopup');
        var extLinkPopup = component.find("extLink");
        $A.util.removeClass(extLinkPopup, 'popup-show');
        window.scrollTo(0, 0);
        var headerId = component.find("headerId");
        $A.util.removeClass(headerId, 'open-ext-popup');

    }  	
})