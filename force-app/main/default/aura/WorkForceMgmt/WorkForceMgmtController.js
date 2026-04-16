/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   09-Jul-2018
* Description   :  Client side controller to populate data in available queue and 	Selected Queue etc.
* Modification Log:
*    
*   Developer           Date          Description
*    
*    Vishal Kumar         19-Jul-2018       Created  
*****************************************************************************************/


({
    moveLeft:function(component,event,helper) {
        debugger;
        var leftComp = component.find('leftOptions');
        var rightComp = component.find('rightOptions');
        var rightOptions = rightComp.get('v.options');
        var rightValue = rightComp.get('v.value');
        console.log('rightValue'+rightValue);
        component.set("v.grptobeupdated",rightValue);
        component.set("v.leftopt","true");
        component.set("v.rightopt","false");
        if(!rightValue)return;
        var leftOptions = leftComp.get('v.options');
        if(!leftOptions)
            leftOptions=[];        
        
        var values = rightValue.split(';');
        for(var i=0;i<values.length;i++) {
            for(var j=0;j<rightOptions.length;j++) {
                if(values[i]===rightOptions[j].value) {
                    leftOptions.push({'label':rightOptions[j].label,
                                      'value':rightOptions[j].value});
                    rightOptions.splice(j,1);
                    break;
                }
            }
        } 
        rightComp.set('v.options',rightOptions);
        if (leftOptions.length>0) {
            leftComp.set('v.options',leftOptions);
        } 
    },
    moveRight:function(component,event, helper) {
        debugger;
        var leftComp = component.find('leftOptions');
        var rightComp = component.find('rightOptions');
        var leftOptions = leftComp.get('v.options');
        var leftValue = leftComp.get('v.value');
        console.log('LeftVallue'+leftValue);
        component.set("v.grptobeupdated",leftValue);
        component.set("v.rightopt","true");
        component.set("v.leftopt","false");
        if(!leftValue)
            return;
        var rightOptions = rightComp.get('v.options');
        if(!rightOptions)
            rightOptions = [];
        if(leftValue!='undefined'&& leftValue!='') {
            var values = leftValue.split(';');
            for(var i=0;i<values.length;i++) {
                for(var j=0;j<leftOptions.length;j++) {
                    if(values[i]===leftOptions[j].value) {
                        rightOptions.push({'label':leftOptions[j].label,
                                           'value':leftOptions[j].value});
                        leftOptions.splice(j,1);
                        break;
                    }
                }
            } 
            leftComp.set('v.options',leftOptions);
        }
        if(rightOptions.length>0) {
            rightComp.set('v.options',rightOptions);
        }
        console.log('left Comp'+leftComp.get('v.options'));
        console.log('right Comp'+rightComp.get('v.options'));  
    },
    searchqueue:function(component,event,helper) {
        helper.initialize(component);
        helper.initializeRight(component);
    },
    searchChat:function(component,event,helper) {
        component.set("v.showtable",true);
        helper.getSearchChat(component);
        window.setInterval(
            $A.getCallback(function() {
                helper.getSearchChat(component);
                
            }), 5000);       
    },
    save:function(component, event, helper) {       
        var grpid = component.get('v.grptobeupdated');
        var usrid = component.get('v.selectedRecord').Id;
        var searchComp = component.get('v.selectedRecord').Id;
        var insertop = component.get('v.rightopt');
        var delop = component.get('v.leftopt');
        
        var grpIdJson = JSON.stringify(grpid);
        console.log('stringify>>'+grpIdJson);
        var action = component.get("c.saveme");
        action.setParams({
            "userid":usrid,
            "groupid": grpIdJson,
            "insertop":insertop,
            "delop":delop
        });
        action.setCallback(this, function(e){
            if(e.getState()==='SUCCESS') {
                console.log(e.getState());
                location.reload();  
            }
            else if (e.getState() === "ERROR") {
                var errors = e.getError(); 
                component.set("v.wrkfrce",false);
                component.set("v.message", true);
                console.log("error"+e.getError());
                component.set("v.message1", 'Some Exception Occurs PLease Try Again!!!'); 
            }
        });
        $A.enqueueAction(action);
        
    },
    showModal : function(component, event, helper) {        
        //helper.hidePopupHelper(component, 'searchModal', 'slds-fade-in-');
    },
    closeModal:function(component, event, helper) {
        //helper.hidePopupHelper(component, 'searchModal', 'slds-fade-in-');
        //helper.hidePopupHelper(component,'backdrop','slds-backdrop--'); 
        component.set("v.wrkfrce",false);
    },
    handleComponentEvent:function(component, event, helper) {
        debugger;
        var selectedUserGetFromEvent = event.getParam("accountByEvent");
        console.log('*******'+selectedUserGetFromEvent);
        component.set("v.selectedRecord" , selectedUserGetFromEvent); 
        
        var selectedqueueGetFromEvent = event.getParam("queueByEvent");
        console.log('*******'+selectedqueueGetFromEvent);
        component.set("v.selectedRecordQueue" , selectedqueueGetFromEvent);
        
    },
    toggle : function(component, event, helper) {       
        component.set("v.message",false);
        component.set("v.wrkfrce",true);
        component.set("v.chatqueue",false);
    },
    toggle1:function(component, event, helper) {
        component.set("v.chatqueue",true);
        component.set("v.wrkfrce",false);
        component.set("v.showtable",false);
    }
})