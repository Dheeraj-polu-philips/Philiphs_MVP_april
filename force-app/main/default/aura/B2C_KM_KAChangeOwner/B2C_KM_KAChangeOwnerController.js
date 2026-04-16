({
    handleUpdate: function(component, event, helper){
        var selectedUserGetFromEvent1 = component.get('v.selectedRecord1');
        console.log('selectedUserGetFromEvent1------>'+selectedUserGetFromEvent1);
        var selectedUserGetFromEvent = component.get('v.selectedRecord');
        console.log('selectedUserGetFromEvent------>'+selectedUserGetFromEvent);
        var oldUserId = component.get('v.selectedRecord').Id;
        console.log('oldUserId------>'+oldUserId);
        var userId = component.get('v.selectedRecord1').Id;
        console.log('userId------>'+userId);
        if(oldUserId === undefined ||oldUserId === ""){
            alert('Please select the current creator');
        }
        else if(userId === undefined ||userId === ""){
        	alert('Please select the new creator');
        }
        else{
            console.log('--Controller---');
            var action = component.get("c.updateRecord");
            action.setParams({
               OwnerId : userId,
               OldOwnerId : oldUserId
            });
            action.setCallback(this, function(response) {
                var resp = response.getReturnValue();
                var state = response.getState();
                if (state === "SUCCESS") {
                    alert('A background process will run. Once complete you will receive an email. You can close or leave this page.');
                }  
                else{
                    alert('Article creator updation failed');
                }
                 });
            $A.enqueueAction(action);
        }
    },
    refresh : function(component , event , helper){
      $A.get('e.force:refreshView').fire();  
    },
})