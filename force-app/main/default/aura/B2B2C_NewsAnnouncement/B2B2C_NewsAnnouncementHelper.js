({
    FetchNewsList : function(component,event) {
        var action = component.get("c.fetchNews");
        var counter = parseInt($A.get("$Label.c.B2B2C_NewsAnnouncementCounter"));
        console.log(counter);
        action.setCallback(this, function(response){
            console.log("newArray ");
            var state = response.getState();
            console.log(state);
            if (state === "SUCCESS"){   
                var newsResponseList = response.getReturnValue();
                console.log(JSON.stringify(newsResponseList));
                var newArray = new Array();
                component.set("v.B2BNewsList", newsResponseList)
                if(newsResponseList.length > counter){
                    component.set("v.showButton","true");
                }
                if(newsResponseList.length > '0'){
                    for(var i=0;i<counter;i++){
                        newArray.push(newsResponseList[i]);
                    }
                }
                console.log("newArray "+newArray);
                component.set("v.B2BNews", newArray);                   
            }
        });
        $A.enqueueAction(action);
    },
    
    scrollFun : function(component, event, helper){
        var scrollPosVal1=parseInt(document.getElementById("scrollingSection").scrollTop + document.getElementById("scrollingSection").offsetHeight-90);
        document.getElementById("scrollingSection").scrollTop=scrollPosVal1;
    }
})