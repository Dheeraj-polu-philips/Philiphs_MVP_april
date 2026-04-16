({
	getPicklistValues : function(component, event, helper,selectedValuesList) {
        
		var action = component.get("c.getPicklistSelectOptions");	
        //console.log('in getPicklistValues...'+action);
        action.setParams({ objectName : component.get("v.objectAPIName"),
                           fieldName  : component.get("v.fieldAPIName")});
        action.setCallback(this, function(response) {
            var state = response.getState();     
            //console.log('state...'+state + response);
            
            if (state === "SUCCESS") {
             //  console.log('in success...');              
                var valueList = response.getReturnValue();
                var options = [];
                for(var i=0; i< valueList.length; i++){
                    if(valueList[i].picklable != '--None--'){
                        options.push({
                           'label' : valueList[i].picklable,
                           'value' : valueList[i].pickVal
                       });
                    }
                }                
                var picklistV = component.find('picklist');
               component.set("v.allValuesFinal",options);
                //Match the already saved values and push saved values into selected box,
                //remove the same values from available box.
                var optionsLabel = [];
                var rightSelected = component.find('selectedValuesBox');
             //   optionsLabel = rightSelected.get("v.options");
                
                for(var i=0; i< selectedValuesList.length; i++){
                    for(var j=0; j< options.length; j++){
                        if(options[j].label == selectedValuesList[i]) {
                          //  console.log('Matched Found...');
                            optionsLabel.push( options[j]);
                            options.splice(j,1);
                        } 
                    }       
                }
                picklistV.set('v.options', options);
                
                rightSelected.set('v.options', optionsLabel);
            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
	},
    
   addValuesToRight : function(component, event, helper,selectedValue) { 
    	var selectedValuesList=[];
		selectedValuesList = selectedValue.split(';');
        
        //maintain the list of already selected values
        var optionsLabel = [];
        var rightSelected = component.find('selectedValuesBox');
        optionsLabel = rightSelected.get("v.options");
        
        //Get all the filtered values which are available values
        var valuesToFilter = component.find('picklist');
        var totalopts = valuesToFilter.get('v.options');
        console.log('value totalopts...' +totalopts);
        
        //Match the selected values and push selected values into selected box,
        //remove the same values from available box.
        for(var i=0; i< selectedValuesList.length; i++){
            for(var j=0; j< totalopts.length; j++){
                if(totalopts[j].label == selectedValuesList[i]) {
                  //  console.log('Matched Found...');
                    optionsLabel.push( totalopts[j]);
                    totalopts.splice(j,1);
                } 
        	}       
        }
        console.log('selectedValues..'+optionsLabel);
       
        //set values in both the boxes 
        rightSelected.set("v.options",optionsLabel);
        valuesToFilter.set('v.options',totalopts);
        
        //Setting the values to be saved
        var saveValues = [];
        for(var j=0; j< optionsLabel.length; j++){
            saveValues.push(optionsLabel[j].value);
        }
        component.set("v.valuesToSave", saveValues);
   },
	filterValueChange: function(component, event, helper) { 
    
    //get the filtered text
        var filterText = component.get("v.filterPicklistText");
        var valuesToFilter = component.find('picklist');
      
        //Getting the already selected values list
        var rightSelected = component.find('selectedValuesBox');
        optionsLabel = rightSelected.get("v.options");
        console.log('helper..text change ..right selected...'+JSON.stringify(optionsLabel));
        //Getting the whole list of picklist values for further manupulation
        component.set("v.allValues" ,  component.get("v.allValuesFinal"));
        var allValues1 = component.get("v.allValues");
        
        console.log('allValues1..'+JSON.stringify(allValues1));
        //Checking whether we already have values into selected box
        //if it is presnt then remove them from available box and load other values into available
        
        if(optionsLabel.length > 0){
             for(var i=0; i< optionsLabel.length; i++){
                for(var j=0; j< allValues1.length; j++){
                    if(allValues1[j].label == optionsLabel[i].label) {
                      //  console.log('Matched Found...');
                        allValues1.splice(j,1);
                    } 
                }       
            }
             console.log('allValues1 after splice..'+JSON.stringify(allValues1));
        }
        //Setting the values into available box
        valuesToFilter.set('v.options', allValues1);
        
        //Applying the filter for all available values
        var totalopts = valuesToFilter.get('v.options');
        
        var optionsLabel = [];
        var  re = new RegExp( "string", "i" );
        var upperSearchString = filterText.toUpperCase();
        for(var i=0; i< totalopts.length; i++){
            //console.log('Label totalopts...' +totalopts[i].label);
            //if(totalopts[i].label.match(filterText) &&
              if(totalopts[i].label.toUpperCase().startsWith(upperSearchString)){
                  console.log('Matched...!');
                optionsLabel.push( totalopts[i]);
            }
        }
        //console.log('selectedValues..'+optionsLabel);
        //setting the filtered values in available box
        valuesToFilter.set('v.options',optionsLabel);
	}
})