({
	fetchOptionsHelper : function(component,event,helper) 
    {
                     /* ============== Code for init Country load  ==================== */
        				console.log('On Load Called');
       				    var changedCountryCode = component.find("countrycodepicklist").get("v.value");
        				if(changedCountryCode=='Undefined' || changedCountryCode=='' || changedCountryCode==null)
                        {
							var defaultCountry = component.get("v.defaultCountryValue");
                            if(defaultCountry!='Undefined')
                            {
                                changedCountryCode = defaultCountry;
                            }
        	                            
                        }
        				component.set("v.selectedCountryCode",changedCountryCode);
        				var action = component.get('c.getCountryData');
                        action.setParams({
                            "objName" :$A.get("$Label.c.B2C_Account_Troubleshoot"),
                            "fieldName" :$A.get("$Label.c.B2C_Billing_Country_Code_Troubleshoot"),
                            
                        });
                        action.setCallback(this, function(response){
                            var state = response.getState();
                            if(component.isValid() && state==="SUCCESS"){ 
                                component.set("v.countryCode",response.getReturnValue());
                            }
                        });
             			$A.enqueueAction(action);
         
        /* ============== Code for init Product Category load  ==================== */
       console.log('On Load Called Product Category');
        				var selectedCountry = component.find("countrycodepicklist").get("v.value");
        				//var changedCountryCode = component.find("countrycodepicklist").get("v.value");
        				if(selectedCountry=='Undefined' || selectedCountry=='' || selectedCountry==null)
                        {
							var defaultCountry = component.get("v.defaultCountryValue");
                            if(defaultCountry!='Undefined')
                            {
                                selectedCountry = defaultCountry;
                            }
        	                            
                        }
        
       				    var changedProductCategory = component.find("productcategorypicklist").get("v.value");
		                component.set("v.selectedProductCategory",changedProductCategory);
        
                            if(selectedCountry!='undefined' && selectedCountry!='None')
                            {
                                            var action = component.get('c.getProductCategoryData');
                                            action.setParams({
                                                "objName" :$A.get("$Label.c.B2C_Troubleshoot_Object"),
                                                "fieldName" :$A.get("$Label.c.B2C_Product_Category_Field"),
                                                "selectedCountry":selectedCountry,
                                                
                                            });
                                            action.setCallback(this, function(response){
                                                var state = response.getState();
                                                if(component.isValid() && state==="SUCCESS"){ 
                                                    component.set("v.productCategory",response.getReturnValue());
                                                }
                                            });
                                            $A.enqueueAction(action);
                                }
        
        /* ============== Code for init Complaint load  ==================== */
       console.log('On Load Called Complaint');
        				var countryCode =component.get("v.selectedCountryCode");
        				if(countryCode=='Undefined' || countryCode=='' || countryCode==null)
                        {
							var defaultCountry = component.get("v.defaultCountryValue");
                            if(defaultCountry!='Undefined')
                            {
                                countryCode = defaultCountry;
                            }
        	                            
                        }
       					console.log('countryCode**',countryCode);
        				var productCategory =component.get("v.selectedProductCategory");
                        console.log('productCategory**',productCategory);
       				    var changedcomplaint = component.find("complaintpicklist").get("v.value");
        				console.log('changedcomplaint**',changedcomplaint);
       				    component.set("v.selectedComplaint",changedcomplaint);
        
        if(countryCode!='undefined' && productCategory!='undefined' && countryCode!='None' && productCategory!='None')
        {	
		                var action = component.get('c.fetchComplaintData');
                        action.setParams({
                            "objName" :$A.get("$Label.c.B2C_Troubleshoot_Object"),
                            "fieldName" :$A.get("$Label.c.B2C_Complaint_Field"),
                            "selectedCountry":countryCode,
                            "selectedProductCaegory":productCategory,
                            
                        });
                        action.setCallback(this, function(response){
                            var state = response.getState();
                            if(component.isValid() && state==="SUCCESS"){ 
                                component.set("v.complaint",response.getReturnValue());
                            }
                        });
             			$A.enqueueAction(action);
        }
    },    
   
        
   
    handleCountryCodeChangeHelper:function(component,event,helper)
    {
        console.log('Onchange Event Occurred');
        var changedCountryCode = component.find("countrycodepicklist").get("v.value");
        component.set("v.selectedCountryCode",changedCountryCode);
        console.log('Changed Country Code Value' +changedCountryCode);
        this.handleProductCategoryChangeHelper(component,event,helper);
    },
    handleComplaintChangeHelper:function(component,event,helper)
    {
        var countryCode =component.get("v.selectedCountryCode");
       					console.log('countryCode**',countryCode);
        				var productCategory =component.get("v.selectedProductCategory");
                        console.log('productCategory**',productCategory);
       				    var changedcomplaint = component.find("complaintpicklist").get("v.value");
        				console.log('changedcomplaint**',changedcomplaint);
       				    component.set("v.selectedComplaint",changedcomplaint);
        
        if(countryCode!='undefined' && productCategory!='undefined' && countryCode!='None' && productCategory!='None')
        {	
		                var action = component.get('c.fetchComplaintData');
                        action.setParams({
                            "objName" :$A.get("$Label.c.B2C_Troubleshoot_Object"),
                            "fieldName" :$A.get("$Label.c.B2C_Complaint_Field"),
                            "selectedCountry":countryCode,
                            "selectedProductCaegory":productCategory,
                            
                        });
                        action.setCallback(this, function(response){
                            var state = response.getState();
                            if(component.isValid() && state==="SUCCESS"){ 
                                component.set("v.complaint",response.getReturnValue());
                            }
                        });
             			$A.enqueueAction(action);
        }
        
    },
    handleProductCategoryChangeHelper:function(component,event,helper)
    {
        var selectedCountry = component.find("countrycodepicklist").get("v.value");
        				console.log('selectedCountry **',selectedCountry);
        
       				    var changedProductCategory = component.find("productcategorypicklist").get("v.value");
		                component.set("v.selectedProductCategory",changedProductCategory);
        
                            if(selectedCountry!='undefined' && selectedCountry!='None')
                            {
                                            var action = component.get('c.getProductCategoryData');
                                            action.setParams({
                                                "objName" :$A.get("$Label.c.B2C_Troubleshoot_Object"),
                                                "fieldName" :$A.get("$Label.c.B2C_Product_Category_Field"),
                                                "selectedCountry":selectedCountry,
                                                
                                            });
                                            action.setCallback(this, function(response){
                                                var state = response.getState();
                                                if(component.isValid() && state==="SUCCESS"){ 
                                                    component.set("v.productCategory",response.getReturnValue());
                                                }
                                            });
                                            $A.enqueueAction(action);
                                this.handleComplaintChangeHelper(component,event,helper);
                                }
        
       
    }
    
})