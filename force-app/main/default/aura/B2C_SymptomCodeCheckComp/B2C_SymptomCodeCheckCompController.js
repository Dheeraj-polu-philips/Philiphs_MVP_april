/**
@Classname :       B2C_SymptomCodeCheckCompController
@Description :     Client side controller to call the helper methods on events.
@Author:           Anjali Shukla
@Last Modified:    19/7/2017 @ Anjali Shukla
**/
({
    doInit: function(component, event, helper){  
      
       	helper.methodCheckDefault(component);
        helper.methodInIt(component);
    },
    
    
    renderCode2 : function(component, event, helper){
       
        helper.methodRenderCode2(component);
	},
    
   renderCode3 : function(component, event, helper){
       helper.methodRenderCode3(component);
 	},
  closeWindow : function(component, event, helper){
             window.close();
   },
    
  renderSubmit : function(component, event, helper){	
        helper.methodRenderSubmit(component);
    },
    
    submitSymptom : function(component, event, helper){
        helper.methodSubmitSymptom(component);
    }
    
 
})