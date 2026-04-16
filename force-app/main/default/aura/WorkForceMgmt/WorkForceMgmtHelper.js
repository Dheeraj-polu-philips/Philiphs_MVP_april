/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   09-Jul-2018
* Description   :  Helper class for WorkForce Mgmt tab
* Modification Log:
*    
*   Developer           Date          Description
*    
*    Vishal Kumar         19-Jul-2018       Created  
*****************************************************************************************/


({
	showPopupHelper:function(component,componentId, className)
    {
        var modal = component.find(componentId);
        $A.util.removeClass(modal,className+'hide');
        $A.util.addClass(modal,className+'open');
        
    },
    hidePopupHelper:function(component,componentId, className)
    {
        debugger;
        var modal = component.find(searchModal);
      //  $A.util.removeClass(modal,'hideDiv');
        component.set("v.wrkfrce",true);
    },
    initialize:function(component)
    {
        	var searchComp = component.get('v.selectedRecord').Id;
        	console.log('**left initialize***'+searchComp);
        	var action = component.get("c.getAllQueues");
        	action.setParams({
             "userid":searchComp
        });
        	action.setCallback(this, function(e){
            if(e.getState()==='SUCCESS')
            {
                debugger;
                var leftOption = component.find('leftOptions');
               // alert('***'+JSON.stringify(e.getReturnValue()));
                leftOption.set("v.options",e.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    },
    initializeRight:function(component)
    {
        	var searchComp = component.get('v.selectedRecord').Id;
        console.log('*****'+searchComp);
        	var action = component.get("c.getAssignedQueues");
        	action.setParams({
             "userid":searchComp
        });
        	action.setCallback(this, function(e){
            if(e.getState()==='SUCCESS')
            {
                debugger;
                var rightOption = component.find('rightOptions');
                //alert('***'+JSON.stringify(e.getReturnValue()));
                rightOption.set("v.options",e.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    },
    getSearchChat:function(component)
    {
        	var action = component.get("c.getQueueswrap");
        var searchComp = component.get('v.selectedRecordQueue').Id;
        console.log('searchText***'+searchComp);
        action.setParams({
            "queueid":searchComp
        });
        action.setCallback(this, function(e){
            if(e.getState()==='SUCCESS')
            {
                debugger;
                var results = e.getReturnValue();
             
                component.set("v.chatRecords",results);
            }
        });
        $A.enqueueAction(action);
 
    },
})