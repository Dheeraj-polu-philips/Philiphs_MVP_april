/**
@Classname :       B2C_SymptomCodeCheckCompHelper
@Description :     Helper class to write client side logic and render values to the component which are calculated from the apex class
@Author:           Anjali Shukla
@Last Modified:    19/7/2017 @ Anjali Shukla
**/
({
	methodInIt : function(cmp) {
		 var action = cmp.get("c.checkCode1");
        action.setParams({ 
            "caseId" : cmp.get("v.caseId")
         });
        var options = [];
      	action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('state'+state);
			if(response.error && response.error.length){
                return $A.error('Unexpected error: '+response.error[0].message);
            }
            var data = response.getReturnValue();
            console.log('in code 1 check $$$ '+data);
              this.methodCode1Default(cmp);
             var checkDefault = cmp.get("v.selectedCode1");
            console.log('1^^^^^^'+checkDefault); 
           if(checkDefault != null || checkDefault != '' || checkDefault != 'None')
            {
                console.log('%%% in none '+checkDefault);
                options.push({
                    'label' : '--None--',
                    'value' : '--None--'
                })
            }
            if(data.length > 0){
                  for(var i=0; i< data.length; i++){
                    options.push({
                       'label' : data[i],
                       'value' : data[i]
                   });
            }
                console.log('list values'+options);
                  var picklistV = cmp.find('picklistCode1');
                picklistV.set('v.options', options);
              
               
            }
	});
           $A.enqueueAction(action);
    },
    
	 /**
    @Description: Method to render values if case already has symptom code.
	@Author : Anjali Shukla
    **/     
    methodCheckDefault :function(cmp){
      var action = cmp.get("c.checkDefault");
        action.setParams({ 
            "caseId" : cmp.get("v.caseId")});
      	action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('state'+state);
			if(response.error && response.error.length){
                return $A.error('Unexpected error: '+response.error[0].message);
            }
            var data = response.getReturnValue();
            if(data == true)
            {
             cmp.set("v.isRenderCode2", true);  
             cmp.set("v.isRenderCode3", true); 
             cmp.set("v.isRenderSubmit", true);
             this.methodCode2Default(cmp);
             this.methodCode3Default(cmp);
                 
            }
          });
          $A.enqueueAction(action);
    },
   
    /**
    @Description: Method to render default value in 'Select code1' field.
	@Author : Anjali Shukla
    **/ 
    methodCode1Default : function(cmp){
      var action = cmp.get("c.checkDefaultCode1");
        action.setParams({ 
            "caseId" : cmp.get("v.caseId"),
        });
      	action.setCallback(this, function(response) {
            var state = response.getState();
			if(response.error && response.error.length){
                return $A.error('Unexpected error: '+response.error[0].message);
            }
            var data = response.getReturnValue();
            if(data != null)
            {
              
              //cmp.set("v.defaultCode1",data);
             cmp.set("v.selectedCode1",data);
                 console.log('data!!! '+data);
            }
          });
          $A.enqueueAction(action);   
        
    },
      /**
    @Description: Method to render default value in 'Select code2' field.
	@Author : Anjali Shukla
    **/ 
     methodCode2Default : function(cmp){
        console.log('in default code 2'); 
      var action = cmp.get("c.checkDefaultCode2");
        action.setParams({ 
            "caseId" : cmp.get("v.caseId")});
          var options = [];
      	action.setCallback(this, function(response) {
            var state = response.getState();
			if(response.error && response.error.length){
                return $A.error('Unexpected error: '+response.error[0].message);
            }
            var data = response.getReturnValue();
             if(data.length > 0){
                 console.log('data in code 2'+data[0].selectValues);
                 var valueList = data[0].selectValues;
                 console.log('data in code 2 list'+valueList);
                  for(var i=0; i< valueList.length; i++){
                    options.push({
                       'label' : valueList[i],
                       'value' : valueList[i]
                   });
                  }
             }
 
                var picklistV2 = cmp.find('picklistCode2');
                 picklistV2.set('v.options', options);
                cmp.set("v.selectedCode2",data[0].defaultValue);
         
          });
          $A.enqueueAction(action);   
        
    },

       /**
    @Description: Method to render default value in 'Select code3' field.
	@Author : Anjali Shukla
    **/ 
     methodCode3Default : function(cmp){
      var action = cmp.get("c.checkDefaultCode3");
        action.setParams({ 
            "caseId" : cmp.get("v.caseId")});
         var options = [];
      	action.setCallback(this, function(response) {
            var state = response.getState();
			if(response.error && response.error.length){
                return $A.error('Unexpected error: '+response.error[0].message);
            }
            var data = response.getReturnValue();
             if(data.length > 0 && data != null){
                 console.log('data in code 3'+data[0].selectValues);
                 var valueList = data[0].selectValues;
                 console.log('data in code 3 list'+valueList);
                  for(var i=0; i< valueList.length; i++){
                    options.push({
                       'label' : valueList[i],
                       'value' : valueList[i]
                   });
                  }
             }
 
                var picklistV2 = cmp.find('picklistCode3');
                 picklistV2.set('v.options', options);
                cmp.set("v.selectedCode3",data[0].defaultValue);
        
          });
          $A.enqueueAction(action);   
        
    },

     /**
    @Description: Method to render all values in 'Select code2' field
  	@Author : Anjali Shukla
    **/ 
    methodRenderCode2 : function(cmp) {
        var action = cmp.get("c.checkCode2");
        action.setParams({ 
            "code1Selected" : cmp.get("v.selectedCode1"),
        	"caseId" : cmp.get("v.caseId")
        });
        var options = [];
      	action.setCallback(this, function(response) {
            cmp.set("v.isRenderCode3", false);
            cmp.set("v.isRenderSubmit", true);
            cmp.set("v.selectedCode3", '--None--');
            var state = response.getState();
            console.log('state'+state);
			if(response.error && response.error.length){
                return $A.error('Unexpected error: '+response.error[0].message);
            }
             var data = response.getReturnValue();
             cmp.set("v.isRenderError", false);
            var check = cmp.get("v.selectedCode1");
            if( check != '--None--'){
            cmp.set("v.isRenderCode2", true);
            cmp.set("v.isRenderSubmit", true);
                
            }
            if(check == '--None--'){
            	cmp.set("v.isRenderCode2", false);  
                cmp.set("v.isRenderSubmit", true);
            }
  				
              if(data.length > 0){
                    for(var i=0; i< data.length; i++){
                    options.push({
                       'label' : data[i],
                       'value' : data[i]
                   });
                  }
             }
 				console.log('checking data 3 %%% '+data);
                var picklistV2 = cmp.find('picklistCode2');
                 picklistV2.set('v.options', options);
     			cmp.set("v.selectedCode3",'--None--');
            console.log('$$$ check '+cmp.get("v.selectedCode3"));
    });
           $A.enqueueAction(action);
    },
    
     /**
    @Description: Method to render all values in 'Select code3' field
  	@Author : Anjali Shukla
    **/ 
   methodRenderCode3 : function(cmp) {
       var d = '--None--';
       cmp.set("v.selectedCode3",d);
       console.log('in code 3 check ####'+cmp.get("v.selectedCode3"));
          var action = cmp.get("c.checkCode3");
         action.setParams({ 
            "code2Selected" : cmp.get("v.selectedCode2"),
            "code1Selected" : cmp.get("v.selectedCode1"),
            "caseId" : cmp.get("v.caseId")
             });
             var options = [];
      	action.setCallback(this, function(response) {
			if(response.error && response.error.length){
                return $A.error('Unexpected error: '+response.error[0].message);
            }
            var data = response.getReturnValue();
           cmp.set("v.isRenderError", false);
            cmp.set("v.isRenderSubmit", true);
            var check3 = cmp.get("v.selectedCode2");
           	if(check3 == '--None--'){
          	cmp.set("v.isRenderCode3", false);  
        }
              if(check3 != '--None--'){
            	cmp.set("v.isRenderCode3", true);   
            }
            
             if(data.length > 0){
                    for(var i=0; i< data.length; i++){
                    options.push({
                       'label' : data[i],
                       'value' : data[i]
                   });
                  }
             }
 
                var picklistV3 = cmp.find('picklistCode3');
                 picklistV3.set('v.options', options);
    });
           $A.enqueueAction(action);
      },
    
      /**
    @Description: Method to render warning messages and activate Submit button.
  	@Author : Anjali Shukla
    **/ 
   methodRenderSubmit : function(cmp){
          var action = cmp.get("c.escalateCase");
        action.setParams({ 
            "code1Selected" : cmp.get("v.selectedCode1"),
            "code2Selected" : cmp.get("v.selectedCode2"),
            "code3Selected" : cmp.get("v.selectedCode3"),
            "caseId" : cmp.get("v.caseId")
         });
     	action.setCallback(this, function(response) {
			var data = response.getReturnValue();
			console.log('check data'+data);
                if(data != null || data != ''){
                    if(data[0] != 'Error'){
                cmp.set("v.isRenderError", true);
              	cmp.set("v.errorMessage1", data[0]);
                cmp.set("v.errorMessage2", data[1]);
                cmp.set("v.isRenderSubmit", false);
            if(data[0] == 'This case will be automatically escalated, please confirm and follow the escalation process.'){
              cmp.set("v.submitLabel", 'Submit & Escalate');  
               }
                     if(data[0] != 'This case will be automatically escalated, please confirm and follow the escalation process.'){
              cmp.set("v.submitLabel", 'Submit');  
               }
                    }
            }
            
            if(data == null || data == 'Error'){
                console.log('%%% data'+ data[0]);
                console.log('check submit %%%% '+cmp.get("v.isRenderSubmit"));
                cmp.set("v.isRenderSubmit", false);
            }
            var code3Check = cmp.get("v.selectedCode3");
            if(code3Check == null ||code3Check == '--None--')
                cmp.set("v.isRenderSubmit", true);
                  
    });
           $A.enqueueAction(action);     
      },
    
        /**
    @Description: Method to initiate Submit action and show excaptions
  	@Author : Anjali Shukla
    **/     
    methodSubmitSymptom :function(cmp){
          var action = cmp.get("c.submitCodes");

        action.setParams({ 
            "code1Selected" : cmp.get("v.selectedCode1"),
            "code2Selected" : cmp.get("v.selectedCode2"),
            "code3Selected" : cmp.get("v.selectedCode3"),
            "caseId" : cmp.get("v.caseId")
         });
      	action.setCallback(this, function(response) {
			if(response.error && response.error.length){
               return $A.error('Unexpected error: '+response.error[0].message);
           }
            var state = response.getState();
            console.log('state'+state);
            if(state == 'SUCCESS'){
                 var data = response.getReturnValue();
                cmp.set("v.isRenderExc", true);
                cmp.set("v.isRenderSubmit", true);
                cmp.set("v.ExcMessage", data[0].exceptionMessage);
                cmp.set("v.isRenderError", false);
                if(data[0].exceptionMessage == null || data[0].exceptionMessage == '')
                     window.close();
               //	window.parent.location = "/" +data[0].cs;
            }
            else{
                console.log(response.getError());
                var errors = response.getError();
                if(errors[0] && errors[0].pageErrors)
                    cmp.set("v.ExcMessage", errors[0].pageErrors[0].meExcMessage); 
                
            }
           
    });
           $A.enqueueAction(action);  
    }
})