({
	getFieldsValues : function(cmp) {
		 debugger;
        var action = cmp.get("c.getFieldsval");
        action.setParams({ 
            "caseId" : cmp.get("v.recordId"),
         });
       console.log('****'+cmp.get("v.recordId"));
      	action.setCallback(this, function(response) {
            console.log(response);
            var state = response.getState();
            console.log('state'+state);
			
            var data = response.getReturnValue();
            
			  if(data.length > 0){
                  for(var i=0; i< data.length; i++){
                     console.log('****datas****'+data[0].AccountId);

                        var refundAmountCheck = data[0].Refund_Amount_Check__c;
                      	var externalWorkOrderNumber = data[0].External_Work_Order_Number__c;
                        var workOrderStatus = data[0].Work_Order_Status__c;
                        var accountId = data[0].AccountId;
                        var workshopId = data[0].WorkshopId__c;
                        var assetId = data[0].AssetId;
                        var workorderType = data[0].Work_Order_Type__c;
                        var replacementOrderStatus = data[0].Replacement_Order_Status__c;
                        var exchangeModelId = data[0].Exchange_By_ModelId__c;
                        var caseShipToConsumer = data[0].Ship_To_Consumer__c;
                        var caseCountryCode = data[0].Country__c;
                        var exchangeModelName = data[0].Exchange_By_Model__c;
                        var caseWOWarranty = data[0].Work_Order_Warranty__c;
                        var caseSrvcScenario = data[0].Service_Scenario__c;
                        var accRetType = data[0].RecordType; 
                      
                      var caseErrDescrip = data[0].Error_Description__c;                        
                      var accShippStreet = data[0].Account.ShippingStreet;
                      var accBillStreet = data[0].Account.BillingStreet;
                      var accPersonStreet = data[0].Account.PersonOtherStreet;
                                            
                      var accShippPCode = data[0].Account.ShippingPostalCode;
                      var accBillPCode = data[0].Account.BillingPostalCode;
                      var accPersonPCode = data[0].Account.PersonOtherPostalCode;
                      var accShippCity = data[0].Account.ShippingCity;
                      var accBillCity = data[0].Account.BillingCity;
                      var accPersonCity = data[0].Account.PersonOtherCity;
                      var accBusinessPhone = data[0].Account.Phone;
                      var accPersonPhone = data[0].Account.PersonHomePhone;
                      var accBusinessEmail = data[0].Account.Other_Email__c;
                      var accPersonEmail = data[0].Account.PersonEmail;
                      debugger;
                      
                      if( 
                          (caseShipToConsumer == 1
                           &&
                           ((caseCountryCode == '' || exchangeModelName == '' || caseWOWarranty == '' || caseSrvcScenario == '' || caseErrDescrip == '' || accShippStreet == '' || accShippPCode == '' || accShippCity == '') 
                            || 
                            ((accRetType == 'Business Account' && (accBillStreet == '' || accBillPCode == '' || accBillCity == '')) 
                             || 
                             (accRetType == 'Person Account' && (accPersonStreet == '' || accPersonPCode == '' || accPersonCity == ''))))) 
                          || 
                          (caseShipToConsumer == 0 
                           && 
                           (caseCountryCode == '' || exchangeModelName == '' || caseWOWarranty == '' || caseSrvcScenario == '' || caseErrDescrip == '')) 
                      )
                      {
                          alert('You cannot submit for replacement without filling the required fields.');
                      }
                    else if((accountId == '' || assetId == '' || workshopId == '' || workorderType == '') && externalWorkOrderNumber == '')
                    {
                        alert('You cannot submit for replacement without creating a successful work order on the case.'); 
                    }
                    else if(workOrderStatus != '' && externalWorkOrderNumber != '' && (replacementOrderStatus != '000 - Order Created' && replacementOrderStatus != 'R61 - Order Cancelled' && replacementOrderStatus != 'I12 – General System Error'))
                        {
                        alert ("You cannot submit a Replacement Order because:\n\n - Another Replacement Order Already Submitted for this case.\n OR\n - No authorization request for Replacement Order is approved.");                            
                        }
                     else if(workOrderStatus != '' && externalWorkOrderNumber != '' && refundAmountCheck == 1)
                            {
                        alert('You cannot submit a replacement order for already refunded work order.'); 
                            }
                     else if(workOrderStatus!='' && (replacementOrderStatus == '000 - Order Created' || replacementOrderStatus == 'R61 - Order Cancelled' || replacementOrderStatus == 'I12 – General System Error') && exchangeModelId != '')
                                {                                    
                        alert("Sending replacement Order: In Progress."+"\nPlease click OK and Wait.");
                         this.callsubmitReplacementOrderMethod(cmp);
                         this.callsendReplacementOrderRequestMethod(cmp);
                   
                    } //end of else part                 
                  
               }//end of for loop
                                  }//end of top most if condition
                                
	});
        $A.enqueueAction(action);   
        
           
	},
    callsubmitReplacementOrderMethod:function(cmp)
    {
                   var action = cmp.get("c.submitReplacementOrder");
                    action.setParams({ 
                        "caseid" : cmp.get("v.recordId")
                     });
       
                    action.setCallback(this, function(response) {
                        console.log(response);
                    var state = response.getState();
                    console.log('state'+state);
					var data = response.getReturnValue();
        			});  
        			window.location.reload();
      			    $A.enqueueAction(action);
        
    },
    callsendReplacementOrderRequestMethod:function(cmp)
    {
        		    var action = cmp.get("c.sendReplacementOrderRequest");
                    action.setParams({ 
                        "caseid" : cmp.get("v.recordId")
                     });
       
                    action.setCallback(this, function(response) {
                        console.log(response);
                    var state = response.getState();
                    console.log('state'+state);
					var data = response.getReturnValue();
        			});
                    window.location.reload();
         			$A.enqueueAction(action);
    },
    getRefundValues : function(cmp) {
                        
                    var action = cmp.get("c.sendReplacementOrderRequest");
                    action.setParams({ 
                        "caseId" : cmp.get("v.recordId")
                     });
       
                    action.setCallback(this, function(response) {
                        console.log(response);
                    var state = response.getState();
                    console.log('state'+state);
					var data = response.getReturnValue();
        			});                                                    
         				window.location.reload();
       $A.enqueueAction(action);
	},
    getOrderValues : function(cmp) {
    var action = cmp.get("c.submitReplacementOrder");
                    action.setParams({ 
                        "caseId" : cmp.get("v.recordId")
                     });
       
                    action.setCallback(this, function(response) {
                        console.log(response);
                    var state = response.getState();
                    console.log('state'+state);
					var data = response.getReturnValue();
        			});
	window.location.reload();
        $A.enqueueAction(action);
	},

})