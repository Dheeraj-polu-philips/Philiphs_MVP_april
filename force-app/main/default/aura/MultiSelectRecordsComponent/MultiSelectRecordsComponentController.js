/**
@Componentname :   MultiSelectRecords
@Author:           Rohit Saraogi
* Modification Log =======================================
Ver      Date         Author             Modification description 
-     08/02/2022  Rohit Saraogi        MultiSelectRecords Aura Component Controller 
**/
({
    doInit: function (cmp, event, helper){
        // Call the helper function for fetch records from apex class 
        helper.fetchData(cmp, helper);
    },
    // this function automatic called by aura:waiting event  
    showSpinner: function(cmp, event, helper) {
        // Make spinner attribute true for display loading spinner 
        cmp.set("v.Spinner", true); 
    },
    // this function automatic called by aura:doneWaiting event 
    hideSpinner : function(cmp, event, helper){
        // Make spinner attribute to false for hide loading spinner    
        cmp.set("v.Spinner", false);
    },
    // For count the selected checkboxes. 
    updateSelectedRows: function (cmp, event, helper) {
        helper.selectedRows(cmp, event);
    },  
    onFirst : function(component, event, helper) { 
        //Setting current page number
        component.set("v.pageNumber",1);
        //Setting pageChange variable to true
        component.set("v.hasPageChanged", true);
        helper.fetchData(component, helper);
        component.set("v.hasPageChanged", false);        
    },    
    onLast : function(component, event, helper) { 
        //Get current page number
        var pageNumber = component.get("v.PageCount");
        //Setting current page number
        component.set("v.pageNumber", pageNumber);
        //Setting pageChange variable to true
        component.set("v.hasPageChanged", true);
        helper.fetchData(component, helper);
        component.set("v.hasPageChanged", false);        
    }, 
    onNext : function(component, event, helper) { 
        //Get current page number
        var pageNumber = component.get("v.pageNumber");
        //Setting current page number
        component.set("v.pageNumber", pageNumber+1);
        //Setting pageChange variable to true
        component.set("v.hasPageChanged", true);
        helper.fetchData(component, helper);
        component.set("v.hasPageChanged", false);
    }, 
    onPrev : function(component, event, helper) {        
        //Get current page number
        var pageNumber = component.get("v.pageNumber");
        //Setting current page number
        component.set("v.pageNumber", pageNumber-1);
        //Setting pageChange variable to true
        component.set("v.hasPageChanged", true);
        helper.fetchData(component, helper);
        component.set("v.hasPageChanged", false);
    },
    onSend : function(cmp, event, helper) {
        // Function is called when the button is clicked
         if (window.confirm("Do you want to proceed?")) {
    			helper.sendDataTable(cmp, event, helper);
  			} else {	
  			}        
    },   
    onSendAll : function(cmp, event, helper) {
        // Function is called when the button is clicked
        if (window.confirm("Do you want to proceed? \r\n **Note: It Sends Email to First 500 Consumers")) {
        		cmp.set("v.sendAll", true);
        		helper.sendAllDataTable(cmp, event, helper);
  			} else {	
  			}         
    },
    onDelete : function(cmp, event, helper) {
        // Function is called when the button is clicked
         if (window.confirm("Do you want to proceed?")) {
        		helper.deleteDataTable(cmp, event, helper);
  			} else {	
  			}
    },
    onDeleteAll : function(cmp, event, helper) {
        // Function is called when the button is clicked
         if (window.confirm("Do you want to proceed? \r\n **Note: It will delete all the Consumers records in the table")) {
                cmp.set("v.deleteAll", true);
                helper.deleteAllDataTable(cmp, event, helper);
  			} else {	
  			}
    },
    onRefresh : function(cmp, event, helper) {
        // Function is called when the Refresh button is clicked
        $A.get("e.force:refreshView").fire();
    },
    
})