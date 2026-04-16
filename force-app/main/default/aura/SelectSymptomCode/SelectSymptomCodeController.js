/**
@Classname :       B2C_SymptomCodeCheckCompController
@Description :     Client side controller to call the helper methods on events.
@Author:           Anjali Shukla
@Last Modified:    19/7/2017 @ Anjali Shukla
**/
({
    doInit: function(component, event, helper){  
        
        // Fetching recordid from URL for NBA Screen Flows which invoke this lightning component-US 1879706
         console.log('v.recordId----> open',component.get("v.recordId"));
        //console.log('v.recordId----> open',component.get("v.caseId"));
          if(component.get("v.recordId")==undefined)
          {
              console.log("In Undefined");
              var x = window.location.href;
              var recordId;
              //var recordId=x.split('lightning__recordId=')[1].split('&')[0];
              if(x.includes('lightning__recordId=')){
                  recordId = x.split('lightning__recordId=')[1].split('&')[0];
              }else{
                  recordId = component.get("v.caseId");
              }
              component.set('v.recordId',recordId);
              
          }
component.set('v.ScreenFlowForNBA',true);
    
        //code starts here for symptom code functionality in feed item.
        console.log('v.recordId----> fetch',component.get("v.recordId"));
        helper.checkcheckbox(component);
        if(component.get("v.isOpen") == false){
      	helper.methodCheckDefault(component);
      	helper.methodInIt(component);  
        }
    },
    
 
   closeModel: function(component, event, helper) {
      // for Hide/Close Model,set the "isOpen" attribute to "Fasle"  
      component.set("v.isOpen", false);
       $A.get('e.force:refreshView').fire();
   },
 
   likenClose: function(component, event, helper) {
      // Display alert message on the click on the "Like and Close" button from Model Footer 
      // and set set the "isOpen" attribute to "False for close the model Box.
      alert('thanks for like Us :)');
      component.set("v.isOpen", false);
   },
    renderCode2 : function(component, event, helper){
       
        helper.methodRenderCode2(component);
	},
    
   renderCode3 : function(component, event, helper){
       helper.methodRenderCode3(component);
 	},
  closeWindow : function(component, event, helper){
      		  $A.get('e.force:refreshView').fire();
              // window.close();
   },
    
  renderSubmit : function(component, event, helper){	
       helper.fetchFollowUpQuestion2(component); //Added US 2250098
        helper.methodRenderSubmit(component);
     
    },
    
    submitSymptom : function(component, event, helper){
        helper.methodSubmitSymptom(component);
    }
    
 
})