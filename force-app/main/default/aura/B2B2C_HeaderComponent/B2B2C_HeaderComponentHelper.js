({
    fetchNotification : function(component, event, helper) {
        var NotifListLink = $A.get("$Label.c.B2B2C_CommunityURL") +'case/Case/Recent';
        var counter = '0';
        var action = component.get("c.getNotificationList");
        var profiles = $A.get("$Label.c.B2B2C_NotificationProfiles").split(",");                
        action.setCallback(this, function(response) {
            var state = response.getState();  
            console.log(response.getState());
            if(state==="SUCCESS"){
                var result = response.getReturnValue();
                //console.log(JSON.stringify(result));
                var newArray = new Array(); 
               if(result.UserType == profiles[0] || result.UserType == profiles[1]){	//US279806 - Added the condition for new admin profile                    
                    component.set("v.adminUser", true);              
                }
                else{                    
                    component.set("v.adminUser", false); 
                }
                if(result.NotificationList.length > '10'){
                    counter ='10';                    
                }
                else{
                    counter = result.NotificationList.length;
                }
               if(result.NotificationList.length > '0'){                    
                    for(var i=0;i<counter;i++){
                        newArray.push(result.NotificationList[i]);                        
                    }
                }                
                var link = $A.get("$Label.c.B2B2C_CommunityURL") +'case/'; 
               // alert('----newArray-----' + JSON.stringify(newArray))
                component.set("v.Top10Notification", newArray);  
                component.set("v.CaseRedirectLink",link);
                component.set("v.showAllLink",true);
                component.set("v.allNotifRedirect",NotifListLink);
                var checkSession = sessionStorage.getItem("ReduceCount");
                //alert('---------' + JSON.stringify(checkSession));                
                var checkNotif = component.get("v.notifCheck");
                                   // alert('uuuuuuuu' + JSON.stringify(result.newNotificationCount));
                if(checkSession == null || checkSession == ''){                    
                    component.set("v.NotifyCount",result.newNotificationCount);
                }
                else{                    
                    component.set("v.NotifyCount",'0');
                }       
            }
        });$A.enqueueAction(action);
    }  
})