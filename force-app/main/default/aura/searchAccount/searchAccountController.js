({
	handleSearch : function(component, event, helper) {
        window.localStorage.clear();
        /*var elements = document.getElementsByClassName("displayData");
        elements[0].style.display = 'block';*/
		var email = component.find("emailId").get("v.value");
        var phone = component.find("phId").get("v.value");
        var checkStatus = component.find("checkId").get("v.value");

        if (email == 'undefined')
            email = '';
        if (phone == 'undefined')
            phone = '';
        var action = component.get("c.getAccounts");
        action.setParams({
            'accemail': email, 
            'accphone': phone,
            'matchletters' : 'false'
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var responseValue = response.getReturnValue();
                let respVal = JSON.parse(responseValue);
                console.log(respVal);
                component.set('v.sfList', respVal.sfList);
                component.set('v.janRainList', respVal.janRainList);
                respVal = helper.rename(respVal);
                console.log(component.get("v.sfList"));
                console.log(component.get("v.janRainList"));
                
                //prepare home address column
                for (let index in respVal.sfList) {
                    let homeAddress = (undefined!=respVal.sfList[index].PersonOtherStreet ? respVal.sfList[index].PersonOtherStreet : '') 
                                    + (undefined!=respVal.sfList[index].PersonOtherState ? '\n'+respVal.sfList[index].PersonOtherState : '') 
                                    + (undefined!=respVal.sfList[index].PersonOtherPostalCode ? '\n'+respVal.sfList[index].PersonOtherPostalCode : '') 
                                    + (undefined!=respVal.sfList[index].PersonOtherCountry ? '\n'+respVal.sfList[index].PersonOtherCountry : '');
                    respVal.sfList[index].homeAddress = homeAddress;
                    console.log(homeAddress);
                }
                
                //US-2926452:Abhinaba Poddar:02-Feb-2024:Added below code - START
                for (let index in respVal.janRainList) {
                    let homeAddress2 = (undefined!=respVal.janRainList[index].primaryAddress1360 ? respVal.janRainList[index].primaryAddress1360 : '') +(undefined!=respVal.janRainList[index].primaryAddress2360 ? ','+respVal.janRainList[index].primaryAddress2360 : '')+(undefined!=respVal.janRainList[index].primaryAddress3360 ? ','+respVal.janRainList[index].primaryAddress3360 : '') 
                                    + (undefined!=respVal.janRainList[index].state360 ? '\n'+respVal.janRainList[index].state360 : '') 
                                    + (undefined!=respVal.janRainList[index].zip360 ? '\n'+respVal.janRainList[index].zip360 : '') 
                                    + (undefined!=respVal.janRainList[index].country360 ? '\n'+respVal.janRainList[index].country360 : '');
                    respVal.janRainList[index].homeAddress = homeAddress2;
                    console.log(homeAddress2);
                }
                //US-2926452:Abhinaba Poddar:02-Feb-2024:Added below code - END
                
                let sfList = respVal.sfList;
                let jrList = respVal.janRainList;
                
                if (sfList.length == 0 && jrList.length == 0) {
                    component.set("v.message", 'No Records Found');
                    component.set("v.data", []);
                    component.set("v.columns", []);
                }
                else {
                    component.set("v.message", '');
                    component.set("v.data", sfList.concat(jrList));
                    component.set('v.columns', [
                        	{label: 'Source', fieldName: 'source', type: 'text'},
                            {label: 'Account Name', fieldName: 'linkName', type: 'url', 
                             typeAttributes:{label: { fieldName: 'FullName' }, target: '_parent'}},
                            {label: 'Email', fieldName: 'Email', type: 'text'},
                            {label: 'Country', fieldName: 'Country', type: 'text'},
                            {label: 'Phone', fieldName: 'Phone', type: 'text'},
                        {label: 'Home Address', fieldName: 'homeAddress', type: 'text', wrapText: true}
                    ]);
                }
            }
            else {
                alert('Error in getting data');
            }
         },'SUCCESS');
        $A.enqueueAction(action, false);
	},

    clearData: function(component, event, helper) {
        if (component.get('v.data').length > 0) {
            component.set('v.data', []);
            window.localStorage.clear();
        }
    },

    handleReset : function(component, event, helper) {
        component.find("emailId").set("v.value", ""); 
        component.find("phId").set("v.value", "");
		if (component.get('v.data').length > 0) {
            component.set('v.data', []);
        }
        /*var elements = document.getElementsByClassName("displayData");
        elements[0].style.display = 'none';*/
    },
    
    newAccount : function(component, event, helper) {
        var event = $A.get("e.force:navigateToComponent");      
        event.setParams({
            componentDef:"c:addAccount",
            componentAttributes: {
                RecordId :  component.get("v.recordId") ,
                ObjectName :  component.get("v.sObjectName") 
            }
        });
        event.fire();
        $A.get('e.force:refreshView').fire();
    },
    
    getSelectedText : function(component, event, helper) {
        var selectedRows = event.getParam('selectedRows');
        component.set("v.currentRow", selectedRows[0]);
    },
    
    attachToCase : function(component, event, helper) {
        console.log(component.get("v.currentRow"));//added below null check for BUG 2644976
        if(component.get("v.currentRow") != null && component.get("v.currentRow") != '' && component.get("v.currentRow") != 'Undefined'){
            let id = component.get("v.currentRow").Id;
            let source = component.get("v.currentRow").source;
            switch (source) {
                case 'Salesforce':
                    helper.associateSFAccountToCase(component, event, id);
                    break;
                case 'JanRain 360':
                    helper.associateJRAccountToCase(component, event, id);
                    break;
            }
        } 
    }
})