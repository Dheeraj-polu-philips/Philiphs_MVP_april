/**
@Componentname :   MultiSelectRecords
@Author:           Rohit Saraogi
* Modification Log =======================================
Ver      Date         Author             Modification description 
-     08/02/2022  Rohit Saraogi        MultiSelectRecords Aura Component Helper 
**/
({
    // Getting the records from the Apex Controller
    fetchData: function (cmp, helper) {
        console.log(" started fetch data ");
        var sObject = cmp.get("v.object");
        var sColumn = cmp.get("v.fields");
        var recLimit = cmp.get("v.recLimit").toString();
        var pageNumber = cmp.get("v.pageNumber").toString();
        var mergeCol = cmp.get("v.mainColumn");
        // Call apex class method 
        var action = cmp.get("c.getsObjectRecords");
        action.setParams({
            ObjectName : sObject,
            fieldstoget : sColumn,
            recLimit : recLimit,
            pageNumber : pageNumber
        });
        action.setCallback(this,function(response){
            // Store state of response
            var state = response.getState();
            if(state === 'SUCCESS'){
                var rtnValue = response.getReturnValue();
                console.log(rtnValue);
                rtnValue.tableColumn.forEach(function (column, index, object) {
                    column.sortable = false;
                    if(column.fieldName == 'Scenario_Name__c') {
                     column.type = 'url';
                    }
                    if(column.fieldName == 'Consumer__c') {
                     column.type = 'url';
                    }
                    if(column.fieldName == 'Id') {
                        column.type = 'url';
                        column.label = mergeCol;
                        column['typeAttributes'] = { label: { fieldName: mergeCol }, target: '_blank' };
                    }
                    if(column.fieldName == mergeCol){
                        rtnValue.tableColumn.forEach(function (col) {
                            if(col.fieldName == 'Id') {
                                object.splice(index, 1);
                            }
                        });
                    }
                });
                rtnValue.tableRecord.forEach(function (column, index, object) {
                    column.Id = '/'+ column.Id;
                });
                cmp.set("v.columns",rtnValue.tableColumn);
                cmp.set("v.listOfRecords",rtnValue.tableRecord);
                cmp.set("v.CountOfAllRecords",rtnValue.tableRecord1);
                cmp.set("v.emailSentToday",rtnValue.tableRecordsentcount);
                cmp.set("v.intialListOfRecords",rtnValue.tableRecord);
                cmp.set("v.numberOfRecords",rtnValue.tableRecord.length);
                var roundedvalue = cmp.get("v.CountOfAllRecords")/cmp.get("v.recLimit");
                cmp.set("v.PageCount",parseInt(Math.round(roundedvalue*100)/100)+1);
                
                if(rtnValue.tableRecord.length < recLimit){
                    cmp.set("v.isLastPage", true);
                } else{
                    cmp.set("v.isLastPage", false);
                }
            } else if (state === "INCOMPLETE") {
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, 'You are in offline.', 'warning', 'sticky');
            }else if (state === "ERROR") {
                var errors = response.getError();
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, errors[0].message, 'error', 'pester');
            }else {
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, 'Unknown error.', 'info', 'dismissible');
            }  
        });
        $A.enqueueAction(action);        
    },
    // Ask Lightning Data Service to Send Selected Email
    sendDataTable: function (cmp, event, helper) {
        //call apex class method
        var action = cmp.get("c.emailObjectRecords");
        // pass the all selected record's Id's and isSendAll as false to apex method 
        action.setParams({
            "recordIds" : cmp.get("v.selectedIds"),
            "isEmailAll" : cmp.get("v.sendAll")
        });
        action.setCallback(this, function(saveResult) {
            //store state of response
            var state = saveResult.getState();
            if (state === "SUCCESS" ) {
                $A.get("e.force:closeQuickAction").fire();
                //Setting the values to null after the records have been processed
                cmp.set("v.selectedRows",[]);
                cmp.set("v.selectedRowsCount",0);
                cmp.set("v.selectedIds","");
                helper.showToast(event, 'Email Sent to selected Consumers.', 'success', 'pester');	
                $A.get('e.force:refreshView').fire();
            }else if (state === "INCOMPLETE") {
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, 'You are in offline.', 'warning', 'sticky');
            }else if (state === "ERROR") {
                var errors = saveResult.getError();
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, errors[0].message, 'error', 'pester');
            }else {
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, 'Unknown error.', 'info', 'dismissible');
            }   
        });
        $A.enqueueAction(action);
    },
    // Ask Lightning Data Service to Send All Email (Limited to 500)
    sendAllDataTable: function (cmp, event, helper) {
        //call apex class method
        var action = cmp.get("c.emailObjectRecords");
        // pass isSendAll as true 
        action.setParams({
            "isEmailAll" : cmp.get("v.sendAll")
        });
        action.setCallback(this, function(response) {
            //store state of response
            var state = response.getState();
            console.log(state);
            if (state === "SUCCESS" ) {
                var resultString = response.getReturnValue();
                console.log(resultString);
                if(resultString == "true") {
                    cmp.set("v.sendAll", false);
                    console.log("Please start fetch data");
                  }
                    //Setting the values to null after the records have been processed
                    cmp.set("v.selectedRows",[]);
                    cmp.set("v.selectedRowsCount",0);
                    cmp.set("v.selectedIds","");
                    helper.showToast(event, 'Email sent to First 500 Consumers successfully.', 'success', 'pester');	
                    $A.get('e.force:refreshView').fire();
            }else if (state === "INCOMPLETE") {
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, 'You are in offline.', 'warning', 'sticky');
            }else if (state === "ERROR") {
                var errors = saveResult.getError();
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, errors[0].message, 'error', 'pester');
            }else {
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, 'Unknown error.', 'info', 'dismissible');
            }   
        });
        $A.enqueueAction(action);
    },
    // Ask Lightning Data Service to Delete Selected record 
    deleteDataTable: function (cmp, event, helper) {
        //call apex class method
        var action = cmp.get("c.deleteObjectRecords");
        // pass the all selected record's Id's to apex method 
        action.setParams({
            "recordIds" : cmp.get("v.selectedIds"),
            "isDeleteAll" : cmp.get("v.deleteAll")
        });
        action.setCallback(this, function(saveResult) {
            //store state of response
            var state = saveResult.getState();
            if (state === "SUCCESS" ) {
                $A.get("e.force:closeQuickAction").fire();
                //Setting the values to null after the records have been processed
                cmp.set("v.selectedRows",[]);
                cmp.set("v.selectedRowsCount",0);
                cmp.set("v.selectedIds","");
                helper.showToast(event, 'Deleted selected Consumer records successfully.', 'success', 'pester');	
                $A.get('e.force:refreshView').fire();
            }else if (state === "INCOMPLETE") {
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, 'Records Not Deleted.', 'warning', 'sticky');
            }else if (state === "ERROR") {
                var errors = saveResult.getError();
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, errors[0].message, 'error', 'pester');
            }else {
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, 'Unknown error.', 'info', 'dismissible');
            }   
        });
        $A.enqueueAction(action);
    },
     // Ask Lightning Data Service to Delete All Records in table
    deleteAllDataTable: function (cmp, event, helper) {
        //call apex class method
        var action = cmp.get("c.deleteObjectRecords");
        // pass the all selected record's Id's to apex method 
        action.setParams({
            "isDeleteAll" : cmp.get("v.deleteAll")
        });
        action.setCallback(this, function(response) {
            //store state of response
            var state = response.getState();
            console.log(state);
            if (state === "SUCCESS" ) {
                var resultString = response.getReturnValue();
                console.log(resultString);
                if(resultString == "successful") {
                    cmp.set("v.deleteAll", false);
                    console.log("Please start fetch data");
                    this.fetchData(cmp, event);
                    $A.get("e.force:closeQuickAction").fire();
                    //Setting the values to null after the records have been processed
                    cmp.set("v.selectedRows",[]);
                    cmp.set("v.selectedRowsCount",0);
                    cmp.set("v.selectedIds","");
                    helper.showToast(event, 'Deleted All Consumer records successfully.', 'success', 'pester');	
                    $A.get('e.force:refreshView').fire(); 
                }
            }else if (state === "INCOMPLETE") {
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, 'Records Not Deleted.', 'warning', 'sticky');
            }else if (state === "ERROR") {
                var errors = saveResult.getError();
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, errors[0].message, 'error', 'pester');
            }else {
                $A.get("e.force:closeQuickAction").fire();
                helper.showToast(event, 'Unknown error.', 'info', 'dismissible');
            }   
        });
        $A.enqueueAction(action);
    },
    //Function to select rows
    selectedRows : function (cmp, event){
        // Avoid any operation if page has changed
        // as this event will be fired when new data will be loaded in page 
        if(!cmp.get("v.hasPageChanged") || cmp.get("v.initialLoad")){
            //set initial load to false
            cmp.set("v.initialLoad", false);
            
            //Get currently select rows on current page
            var selectedRows = event.getParam('selectedRows');
            //Get all selected rows from datatable, this will give all the selected data from all the pages
            var allSelectedRows = cmp.get("v.selectedRows");
            
            var currentPageIds = [];
            var currentRecs = cmp.get("v.listOfRecords");
            currentRecs.forEach(function (column, index, object) {
                currentPageIds.push(column.Id);
            });
            
            for(var i = 0 ; i < allSelectedRows.length ; i += 1){
                for(var j = 0 ; j < currentPageIds.length ; j += 1){
                    if (allSelectedRows[i] == currentPageIds[j]) { 
                        allSelectedRows.splice(i, 1);
                    } 
                }
            }
            
            //Adding all the new selected rows in allSelectedRowsWithCurrentIds
            selectedRows.forEach(function(row) {
                if(allSelectedRows.indexOf(row.Id) === -1){
                    allSelectedRows.push(row.Id);
                }
            });
            
            //Set the actual value on selectedCount attribute to show on header part
            cmp.set('v.selectedRowsCount', allSelectedRows.length);
            
            //Setting new value in selection attribute
            //Store the selected row as attribute for future automation. 
            cmp.set("v.selectedRows", allSelectedRows);
            
            //Store the selected record id as an array for future automation
            var selectedIds = [];
            allSelectedRows.forEach(function (col) {
                selectedIds.push(col.substring(1));
            });
            cmp.set('v.selectedIds', selectedIds);
        } else{
            cmp.set("v.hasPageChanged", false);
        }
    },
    // Show toast message
    showToast : function(event, message, type, mode){
        var title = type.includes('error') ? 'Error' : type.includes('success') ? 'Success' : 
        type.includes('warning') ? 'Warning' : 'Unknown';
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title: title +' Message',
            message: message,
            type : type, 
            duration: '100',
            key: 'info_alt',
            mode: mode 
        });
        toastEvent.fire();
    }, 
})