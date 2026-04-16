({
	handleClick : function(component, event, helper) {
		var selectedButtonLabel = event.getSource().get("v.label");
        console.log(selectedButtonLabel);
        component.set("v.finalRating", selectedButtonLabel);
        const buttonIds = ['button1', 'button2', 'button3', 'button4', 'button5', 'button6', 'button7', 'button8', 'button9', 'button10'];
        for (var i in buttonIds) {
            $A.util.removeClass(component.find(buttonIds[i]), 'addStyle');
        }
        $A.util.addClass(component.find(event.getSource().getLocalId()), 'addStyle');
	},

    handleSubmit : function(component, event, helper) {
        var userId = $A.get("$SObjectType.CurrentUser.Id");
        console.log('userid=' +userId);
        console.log('feature name='+ component.get("v.featureName"));
        
		console.log('rating qs='+component.get("v.ratingText"));
        console.log('rating='+component.get("v.finalRating"));
        
        console.log('option qs1='+component.get("v.optionQS1"));
        console.log('option ans1='+component.get("v.selectedValue1"));
        
        console.log('option qs2='+component.get("v.optionQS2"));
        console.log('answer qs2='+component.get("v.selectedValue2"));
        
        console.log('long text qs1='+component.get("v.feedbackText"));
        console.log('long text ans1='+component.get("v.finalLongQs1"));
        
        console.log('long text qs2='+component.get("v.longQS2"));
        console.log('long text ans2='+component.get("v.finalLongQs2"));
       
        var action = component.get("c.featureFeedback");
        action.setParams({
            'userId': userId, 
            'featureName': component.get("v.featureName"),
            'qs1': component.get("v.ratingText"),
            'ans1': component.get("v.finalRating"),
            'qs2': component.get("v.optionQS1"),
            'ans2': component.get("v.selectedValue1"),
            'qs3': component.get("v.optionQS2"),
            'ans3': component.get("v.selectedValue2"),
            'qs4': component.get("v.feedbackText"),
            'ans4': component.get("v.finalLongQs1"),
            'qs5': component.get("v.longQS2"),
            'ans5': component.get("v.finalLongQs2")
        });
        action.setCallback(this, function( response ) {
            var state = response.getState();
            if (state === "SUCCESS") {
               console.log('success block');
                component.find('notifLib').showToast({
                    "variant": "success",
                    "title": "Thank you! your feedback has been submitted"
                });
                helper.resetData(component, event);
                component.destroy();
            }
            else {
                console.log(response.getError());
            }
        });
        $A.enqueueAction(action);
    }
})