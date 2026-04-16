({
    
    searchHybris :function(cmp,event,helper){
        cmp.set("v.ExcMessage","true"); 
        cmp.set("v.ClearList","true");
        cmp.set("v.ClearOrdData","true");
        cmp.set("v.CleardefaultData","false");
        cmp.set("v.showError","false");
        cmp.set("v.checkEmail","true");
        cmp.set("v.showNewOrder","true");
        
        var error = false;
        var emailEntered = cmp.get("v.valueEntered");
        var orderEntered = cmp.get("v.valueEntered1");
        if(emailEntered != null && orderEntered != null){
            if(emailEntered.length>0 && orderEntered.length>0){
                console.log('----true');
                cmp.set("v.showError","true"); 
                error = true;
            }
            else{
                console.log('----');
                cmp.set("v.showError","false");}
        }
        console.log('error----'+error);
        console.log('email ----'+emailEntered);
        console.log('order ----'+orderEntered);
        
        if(error != true){
            console.log('%%%emailEntered'+emailEntered);
            if(emailEntered != null && emailEntered!=''){
                if(emailEntered.length>0){
                    console.log('%%% in 1'+cmp.get("v.valueEntered"));
                    var action = cmp.get("c.checkEmail");
                    action.setParams({ 
                        emailCheck: cmp.get("v.valueEntered")    
                    });  
                    action.setCallback(this, function(response) {
                        var state = response.getState();
                        if(state == "SUCCESS"){
                            var valid = response.getReturnValue();
                            console.log('email check%%'+valid);
                            if(valid == true){
                                this.RenderOrderOverview(cmp,event,helper);   
                            }
                            else
                                cmp.set("v.checkEmail",false);
                        }
                    }); 
                    $A.enqueueAction(action);
                    
                }
            }
            else if(orderEntered != null){
                cmp.set("v.showError","false");
                if(orderEntered.length>0){
                    this.RenderOrderDetails(cmp,event,helper);
                }
            }
        }
    },
    
    RenderOrderOverview :function(cmp,event,helper){
        var caseid = cmp.find("v.recordId");
        var action = cmp.get("c.getOrderOverview");
        console.log('=value===='+cmp.get("v.valueEntered"));
        action.setParams({ 
            "enteredEmail" : cmp.get("v.valueEntered")    
        });  
        action.setCallback(this, function(response) {
            cmp.set("v.isEmail","True");
            cmp.set("v.isOrderNumber","false");
            var state = response.getState();
            console.log('====checking response'+response.getReturnValue());            
            if (state === "SUCCESS") {
                var typeValues = response.getReturnValue();
                cmp.set("v.isEmail","true");
                cmp.set("v.isOrderNumber","false");
                cmp.set("v.setTable","true");
                if(typeValues!=null){
                    cmp.set("v.listData", typeValues);
                    cmp.set("v.ClearList", false);
                }
                var abc = cmp.get("v.ClearList");
                console.log('clear list---'+cmp.get("v.ClearList"));
                console.log('error list---'+cmp.get("v.showError"));
                if(typeValues==null){
                    cmp.set("v.ExcMessage",false);  
                    
                }
                console.log('==typeValues=='+typeValues)
                var a = cmp.get("v.listData");
                console.log('a==='+JSON.stringify(a));
            } else if(state == "ERROR"){
                cmp.set("v.ExcMessage",false);
                cmp.set("v.ClearList",true);
                cmp.set("v.listData","");              
            }
        });
        $A.enqueueAction(action);
        
    },
    
    RenderOrderDetails :function(cmp,event,helper){
        cmp.set("v.ShowDetails","true");
        var enteredOrder =  cmp.get("v.valueEntered1");
        var orderDirect= cmp.get("v.caseOrder");
        var orderChange = cmp.get("v.showNewOrder");
        console.log('boolean change'+orderChange);
        console.log('in case oredr number'+orderDirect);
        console.log('in entered oredr'+enteredOrder);
        if((orderDirect != null || orderDirect != '') && orderChange == false)
        {
            var orderNumber = orderDirect;
            console.log('in if');
        }
        else{
            var orderNumber = enteredOrder;
            console.log('in else');
        }
        var action = cmp.get("c.getOrderNumberOverview");
        console.log('=value in detail method===='+orderNumber);
        action.setParams({ 
            "enteredOrder" : orderNumber   
        });  
        action.setCallback(this, function(response) {
            
            cmp.set("v.isEmail","true");
            cmp.set("v.isOrderNumber","false");
            var state = response.getState();
            console.log('====checking response for Order==='+response.getReturnValue());            
            if (state === "SUCCESS") {
                console.log('Order details ^^'+response.getReturnValue());
                var orderDetails = response.getReturnValue();
                cmp.set("v.ShowDetails","true");
                cmp.set("v.isEmail","true");
                cmp.set("v.isOrderNumber","false");
                cmp.set("v.setTable","true");
                cmp.set("v.OrderData", orderDetails);  
                console.log('%%% orderDetails of order %%%'+JSON.stringify(orderDetails));
                if(orderDetails!=null){
                    cmp.set("v.ClearOrdData",false);
                    cmp.set("v.CleardefaultData","false");
                    
                }
                if(orderDetails==null || orderDetails==''){
                    cmp.set("v.ClearOrdData",true); 
                    // cmp.set("v.CleardefaultData",true);
                    
                }
                
            } else if(state == "ERROR"){
                cmp.set("v.ShowDetails","false");
                // cmp.set("v.ClearOrdData",true);
                cmp.set("v.CleardefaultData",true);   
            }
        });
        $A.enqueueAction(action);
        
    },
    
    RenderOrderTable :function(cmp,event,helper){
        
        var orderNumber = event.currentTarget.dataset.id; 
        
        var action = cmp.get("c.getOrderNumberOverview");
        console.log('=value in detail method===='+cmp.get("v.valueEntered1"));
        action.setParams({ 
            "enteredOrder" : orderNumber  
        });  
        action.setCallback(this, function(response) {
            
            cmp.set("v.isEmail","true");
            cmp.set("v.isOrderNumber","false");
            var state = response.getState();
            console.log('====checking response for Order==='+response.getReturnValue());            
            if (state === "SUCCESS") {
                var orderDetails = response.getReturnValue();
                cmp.set("v.ShowDetails","true");
                cmp.set("v.isEmail","true");
                cmp.set("v.isOrderNumber","false");
                cmp.set("v.setTable","true");
                cmp.set("v.OrderData", orderDetails);  
                console.log('%%% orderDetails of order %%%'+JSON.stringify(orderDetails));
                if(orderDetails!=null){
                    cmp.set("v.ClearOrdData",false);
                    cmp.set("v.CleardefaultData",false);
                    
                }
                if(orderDetails==null || orderDetails==''){
                    cmp.set("v.ClearOrdData",true); 
                    cmp.set("v.CleardefaultData",true);
                    
                }
                
            } else if(state == "ERROR"){
                cmp.set("v.ShowDetails","False");
            }
        });
        $A.enqueueAction(action);
        
    },
    
    radioClicked:function(cmp,event,helper){
        var prodCode = event.currentTarget.dataset.id;
        console.log("Radio %%% = "+prodCode);
        cmp.set("v.selectedProdCode",prodCode);
        
    },
    
    SaveToCase:function(cmp,event,helper){
        var caseId= cmp.get("v.recordId");
        var pCode = cmp.get("v.selectedProdCode");
        var action = cmp.get("c.associateCase");  
        var orderInfo = cmp.get("v.OrderData");
        var jsonOrderInfo = JSON.stringify(orderInfo);
        if(caseId.includes('?')){
            caseId = caseId.split('?')[0];
            console.log('in if '+caseId);
        }
        console.log('order infor'+orderInfo);
        console.log(jsonOrderInfo);
        action.setParams({ 
            "caseId" : caseId ,  
            "jsonOrderInfo" : jsonOrderInfo,
            "prodCode" : pCode
        });
        console.log('in associate case'+caseId);
        console.log('in associate case order'+jsonOrderInfo);
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('Checking state'+state);
            if(state == 'SUCCESS'){
                var data = response.getReturnValue();  
                console.log('Case deatis'+data[0].exceptionMessage);
                console.log('case '+data[0].cs);
                if(data[0].exceptionMessage == null || data[0].exceptionMessage == '')
                {  this.RefreshTab(cmp,event, helper); }
                else{
                    cmp.set("v.ExcMessage1", data[0].exceptionMessage); 
                }
                // alert('Case Updated successfully !!');
            }
            else{
                console.log(response.getError());
                var errors = response.getError();
                if(errors[0] && errors[0].pageErrors)
                    cmp.set("v.ExcMessage1", errors[0].pageErrors[0].meExcMessage); 
                
            }
        });  
        
        $A.enqueueAction(action);
        
    },
    RefreshTab:function(cmp,event,helper){
        var workspaceAPI = cmp.find("workspace");
        //var caseId= cmp.get("v.caseId");
        //alert(caseId);
        workspaceAPI.getFocusedTabInfo().then(function(response) {
            var focusedTabId = response.tabId;
            workspaceAPI.refreshTab({
                      tabId: focusedTabId,
                      includeAllSubtabs: true
             });
        })
        .catch(function(error) {
            console.log(error);
        });
        //location.reload();
    },
    
    accEmailHelper:function(cmp,event,helper){
        var action = cmp.get("c.accEmailInSearch");
        action.setParams({
            'recId': cmp.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                cmp.set('v.valueEntered', response.getReturnValue()); 
            }
            else {
                alert('Error in getting data');
            }
        },'SUCCESS');
        
        $A.enqueueAction(action);
    }
})