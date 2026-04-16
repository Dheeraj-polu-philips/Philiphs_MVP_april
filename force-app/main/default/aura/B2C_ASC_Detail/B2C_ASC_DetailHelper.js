({
    getColumnAndAction : function(component) {
        var actions = [
            {label: 'Delete', name: 'delete'}
        ];
        component.set('v.columns', [
            {label: 'ASC Name', fieldName: 'ASC_Name__c', type: 'text'},
            {label: 'Branch', fieldName: 'Branch__c', type: 'text',editable:true},
            {label: 'Region', fieldName: 'Region__c', type: 'text',editable:true},
            {label: 'ASC Email', fieldName: 'ASC_Email__c', type: 'email',editable:true},
            {label: 'CSC Email', fieldName: 'CSC_Email__c', type: 'email',editable:true},
            {label: 'CSC Email 1', fieldName: 'CSC_Email_1__c', type: 'email',editable:true},
            {label: 'CSC Email 2', fieldName: 'CSC_Email_2__c', type: 'email',editable:true},
            {label: 'BSH Email', fieldName: 'BSH_Email__c', type: 'email',editable:true},
            {label: 'RCCM Email', fieldName: 'RCCM_Email__c', type: 'email',editable:true},
            {type: 'action', typeAttributes: { rowActions: actions } } 
        ]);
    },
     
    getAccounts : function(component, helper) {
        var action = component.get("c.getASC");
        action.setParams({
            
        });
        action.setCallback(this,function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var resultData = response.getReturnValue();
                component.set("v.data", resultData);
            }
        });
        $A.enqueueAction(action);
    },
        
    deleteRecord : function(component, event) {
        var action = event.getParam('action');
        var row = event.getParam('row');
         
        var action = component.get("c.deleteASC");
        action.setParams({
            'ascRec': row
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
               // alert("Record Deleted Successfully");
                var rows = component.get('v.data');
                var rowIndex = rows.indexOf(row);
                rows.splice(rowIndex, 1);
                component.set('v.data', rows);
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success!",
                    "type" : "success",
                    "message": "The record has been deleted successfully."
                });
                toastEvent.fire();
            }
        });
        $A.enqueueAction(action);
    }, 
    
    updateRecord : function (component, event, helper){
        
        var draftRecords = event.getParam('draftValues');
        var data = component.get('v.data');
        var action = component.get("c.updateACSrec");
        action.setParams({
            editedSettingList : draftRecords
        });
        action.setCallback(this,function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //if update is successful
                if(response.getReturnValue() === true){
                    
                    $A.get('e.force:refreshView').fire();
                    var toastEvent = $A.get("e.force:showToast");
               		toastEvent.setParams({
                    "title": "Success!",
                        "type" : "success",
                    "message": "The record has been updated successfully."
                });
                toastEvent.fire();
                } else{ 
                    alert('Record Update Failed');
                }
            }
        });   
      $A.enqueueAction(action);  
    },
   
})