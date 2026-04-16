({
	resetData : function(component, event) {
		component.set("v.featureName",'');
        component.set("v.finalRating",'');
        component.set("v.selectedValue1",'');
        component.set("v.selectedValue2",'');
        component.set("v.finalLongQs1",'');
        component.set("v.finalLongQs2",'');
        const buttonIds = ['button1', 'button2', 'button3', 'button4', 'button5', 'button6', 'button7', 'button8', 'button9', 'button10'];
        for (var i in buttonIds) {
            $A.util.removeClass(component.find(buttonIds[i]), 'addStyle');
        }
	}
})