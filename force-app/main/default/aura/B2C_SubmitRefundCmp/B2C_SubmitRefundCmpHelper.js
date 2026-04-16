({
	getFieldsValues : function(component) {
		 debugger;
        var data;
        console.log('****'+component.get("v.recordId"));
         var action1 ;
		 var action = component.get("c.getFieldsval");
        action.setParams({ 
            "caseId" : component.get("v.recordId")
         });
       
      	action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('state'+state);
			
             data = response.getReturnValue();
             console.log('&&&&'+data[0].Workshop__c);
			  if(data.length > 0){
                  for(var i=0; i< data.length; i++){
                     console.log('****datas****'+data[0].AccountId);

                        var refundAmount = data[0].Refund_Amount__c;
                      		if(refundAmount == undefined)
                      		{
                          		refundAmount = '';	
					  		}
                        var accountId = data[0].AccountId;
                      	    if(accountId == undefined)
                      		{
                          		accountId = '';	
					  		}
                        var workshopId = data[0].Workshop__c;
                      		 if(workshopId == undefined)
                      		{
                          		workshopId = '';	
					  		}
                        var assetId = data[0].AssetId;
                      		if(assetId == undefined)
                      		{
                          		assetId = '';	
					  		}
                        var workorderType = data[0].Work_Order_Type__c;
                      		if(workorderType == undefined)
                      		{
                          		workorderType = '';	
					  		}                      
                        var orderStatus = data[0].Replacement_Order_Status__c;
                          if(orderStatus == undefined)
                          {
                                orderStatus = '';	
                          }
                        var exchangeModelId = data[0].Exchange_By_ModelId__c;
                      	  if(exchangeModelId == undefined)
                          {
                                exchangeModelId = '';	
                          }
                        var replacementOrderNumber = data[0].Replacement_Order_Number__c; 
                      		if(replacementOrderNumber == undefined)
                          	{
                                replacementOrderNumber = '';	
                          	}
                      
                      debugger;
                      
                      console.log('*&&*&*'+orderStatus);

                    if((orderStatus.substring(0,3) == 'R61' || orderStatus.substring(0,3) == '000' || orderStatus.substring(0,3) == '111' || orderStatus == '' ) && refundAmount == '' && refundAmount != '0'  && accountId != '' && workshopId != '' && workorderType != '')
					{
                    	alert('You cannot submit for refund without filling Refund Amount');
                    }
                    else if(accountId == '' || workshopId == '' || workorderType == '' || typeof(workshopId) == 'undefined' || typeof(workorderType) == 'undefined')
                    {
                    alert('Please create a Work Order before you submit for Refund');
                    }
                    else if(orderStatus != '' && orderStatus.substring(0,3) != 'R61' && orderStatus.substring(0,3) != '000' && orderStatus.substring(0,3) != '111' && accountId != '' && workshopId != '' && workorderType != '')
                    {
                     alert('You cannot perform a Refund for an open Replacement Order');
                    }
                    else
                    {
                        	
                        component.set("v.elspart",'yes');
                        console.log(component.get("v.elspart"));
                       	this.updateCaseStatus(component);
                    } //end of else part                 
                  
               }//end of for loop
                                  }//end of top most if condition
                                
	});
        	 
           $A.enqueueAction(action);
          
    },
    
    updateCaseStatus: function(component)
    {
        	debugger;
         if(component.get("v.elspart") == 'yes')
        {
            		debugger;
            		console.log('********'+component.get("v.recordId"));
            	    var action1 = component.get("c.submitRefundOrder");
                    action1.setParams({ 
                        "caseId" : component.get("v.recordId")
                     });
       
                    action1.setCallback(this, function(response) {
                        console.log(response);
                        debugger;
                    var state = response.getState();
                    console.log('state'+state);
					var data = response.getReturnValue();
        			});
           
            $A.enqueueAction(action1);
		}
    }
	
})