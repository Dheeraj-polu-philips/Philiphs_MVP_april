({
    init : function(component, event, helper) {        
        helper.FetchNewsList(component,event);
    },
    scrollFun : function(component, event, helper){
         helper.scrollFun(component, event, helper);
    },
    readMoreButtonClick : function(component, event, helper){
        console.log("hello");
        var B2BNewsList = component.get("v.B2BNewsList");
        console.log("B2BNEWS "+B2BNewsList);
        var newslist = component.get("v.B2BNews");
        var counter = newslist.length;
        var flag = false;
        var newArray = new Array();
        console.log("counter"+counter);
        if(counter+parseInt($A.get("$Label.c.B2B2C_NewsAnnouncementCounter")) < B2BNewsList.length){
            counter = counter+parseInt($A.get("$Label.c.B2B2C_NewsAnnouncementCounter"));
            console.log("Counter"+counter);
            //helper.scrollFun(component, event, helper);
        }
        else if(counter == B2BNewsList.length){
            counter = parseInt($A.get("$Label.c.B2B2C_NewsAnnouncementCounter"));
            flag=false;
            document.getElementById("scrollingSection").scrollTop = 0; 
        }
            else{
                counter = B2BNewsList.length;
                flag = true;
                //helper.scrollFun(component, event, helper);
            }
        console.log(counter);
        for(var i=0; i<counter;i++){
            newArray.push(B2BNewsList[i]);
        }
        console.log("newArray "+newArray);
        component.set("v.B2BNews", newArray); 
        component.set("v.counter",counter);
        if(flag){
            component.set("v.buttonLabel",$A.get("$Label.c.B2B2C_ReadLessButton"));
        }
        else{
            component.set("v.buttonLabel",$A.get("$Label.c.B2B2C_ReadMoreButton"));
        }
    }
    
})