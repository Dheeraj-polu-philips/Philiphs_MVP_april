({
     doInit : function(component, event, helper) {
         console.log('in PicklistFilter INIT' +component.get("v.valuesToSave"));
		 var alreadySavedValues = component.get("v.valuesToSave");
         var selectedValuesList=[];
         if(alreadySavedValues != null){
        	selectedValuesList = alreadySavedValues.split(';');
         }
         helper.getPicklistValues(component, event, helper,selectedValuesList); 
        
        //helper.addValuesToRight(component, event, helper,alreadySavedValues);
     }, //a.match(b)
	onFilterValueChange : function(component, event, helper) {  
        helper.filterValueChange(component, event, helper);
	},
    addSelectedVal : function(component, event, helper) {  
        //Get the newly selected values from left side available box
        var selectedValue= component.get("v.fieldValue");
        helper.addValuesToRight(component, event, helper,selectedValue);
    },
    //After clicking remove button the selected values will get back to available values list
    removeSelectedVal : function(component, event, helper) {
        var removeValue = component.get("v.selectedValues");
        console.log('Remove removeValues...'+removeValue);
        
        var removeValues = removeValue.split(';');
        var optionsLabel = [];
        var rightSelected = component.find('selectedValuesBox');
        optionsLabel = rightSelected.get("v.options");
        
        //Get all the filtered values which are available values
        var valuesToFilter = component.find('picklist');
        var totalopts = valuesToFilter.get('v.options');
        
          for(var i=0; i< removeValues.length; i++){
            for(var j=0; j< optionsLabel.length; j++){
                if(optionsLabel[j].label == removeValues[i]) {
                    console.log('Matched Found...'+optionsLabel[j].value);
                    totalopts.push(optionsLabel[j]);
                    optionsLabel.splice(j,1);
                } 
        	}       
        }
        //Setting the finale values into both right and left boxes 
        console.log('totalopts...'+JSON.stringify(totalopts));
        rightSelected.set('v.options',optionsLabel);
        valuesToFilter.set('v.options',totalopts);
        
        //Setting the values to be saved
        var saveValues = [];
        for(var j=0; j< optionsLabel.length; j++){
            saveValues.push(optionsLabel[j].value);
        }
        component.set("v.valuesToSave", saveValues);
    },
    RefreshMedicalConditionsEvent: function(component, event, helper) {
        component.set("v.filterPicklistText","");
        helper.filterValueChange(component, event, helper);
    }
})