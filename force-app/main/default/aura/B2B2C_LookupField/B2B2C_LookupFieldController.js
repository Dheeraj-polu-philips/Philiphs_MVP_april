({
	searchProgram : function(component, event, helper) {
       console.log('***searchProgram');
       var accountName = component.find("Program__c");
       var searchTerm = accountName.get("v.value");
       var instiutionLookup = component.find('Institution_Lookup');
       if(searchTerm.length<1){
           var instiutionLookup = component.find('Institution_Lookup');
           $A.util.removeClass(instiutionLookup, "slds-is-open");
           component.set("v.accounts",[]);
           return; 
       }
       if(!(String.fromCharCode(event.getParams().keyCode).match(/[a-z]/i)||String.fromCharCode(event.getParams().keyCode).match(/[0-9]/i))&&event.getParams().keyCode!==8/*backspace*/){
           /*if it's not a character*/
           return; 
       }
       var data = component.get("c.searchAccounts");
       data.setParams({
           "searchTerm": searchTerm,
           "accountType": "Business Account",
           "searchLimit": 8 /*this affects the number of results returned. As-is, all will be displayed and only one is relevant*/
       });
       data.setCallback(this, function(response){
           var state = response.getState();
           if(component.isValid() && state=="SUCCESS"){ 
               var res=response.getReturnValue();
               console.log('res:'+JSON.stringify(res));
                   component.set("v.accounts",res); 
           }else{
               console.log("QUERY TO RETRIEVE SEARCH RESULTS FAILED WITH: "+response.getReturnValue());
           }
       });
       $A.util.addClass(instiutionLookup, "slds-is-open");
       $A.enqueueAction(data);
	}
})