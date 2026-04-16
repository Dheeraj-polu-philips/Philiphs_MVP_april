({
	onblur : function(component,event,helper){
        // on mouse leave clear the listOfSeachRecords & hide the search result component 
        component.set("v.listOfSearchRecords", null );
        component.set("v.SearchKeyWord", '');
        var forclose = component.find("searchRes");
        $A.util.addClass(forclose, 'slds-is-close');
        $A.util.removeClass(forclose, 'slds-is-open');
    },
    
    keyPressController : function(component, event, helper) {
        var getInputkeyWord = component.get("v.SearchKeyWord");
        if(getInputkeyWord.length < 3) {
            return;
        }
        $A.util.addClass(component.find("mySpinner"), "slds-show");
          
        if(getInputkeyWord.length > 3){
            var forOpen = component.find("searchRes");
            $A.util.addClass(forOpen, 'slds-is-open');
            $A.util.removeClass(forOpen, 'slds-is-close');
            helper.searchHelper(component,event,getInputkeyWord);
        }
        else{  
            component.set("v.listOfSearchRecords", null ); 
            var forclose = component.find("searchRes");
            $A.util.addClass(forclose, 'slds-is-close');
            $A.util.removeClass(forclose, 'slds-is-open');
        }
    },
    
    // This function call when the end User Select any record from the result list.   
    handleComponentEvent : function(component, event, helper) {
        component.set("v.SearchKeyWord",null);
        // get the selected object record from the COMPONENT event 	 
        var listSelectedItems =  component.get("v.lstSelectedRecords");
        var selectedAccountGetFromEvent = event.getParam("recordByEvent");
        listSelectedItems.push(selectedAccountGetFromEvent);
        
        var selectedRecordGetFromEvent = event.getParam("recordByEvent");
         
        
        var rowNumber = parseInt(component.get("v.rowNumber"));
        var articleNo = selectedRecordGetFromEvent.ArticleNumber;
        var articleNumbers = component.get("v.articleNumbers");
        var isExists = false;
        for(var i=0;i<articleNumbers.length;i++) {
            if(articleNumbers != null && articleNumbers.includes(articleNo)) {
                console.log('articleNumbers index >> ' + articleNumbers.indexOf(articleNo));
                if(articleNumbers.indexOf(articleNo) != (rowNumber)) {
                    isExists = true;
                    break;
                }
            }
        }
        if(isExists) {
            selectedAccountGetFromEvent["isExists"] = isExists;
            return;
        }   
        
        component.set("v.selectedRecord" , selectedRecordGetFromEvent);
        component.set("v.ArticleNumber" , articleNo);
        let urlString = "/lightning/r/Knowledge_Article__kav/" + selectedRecordGetFromEvent.Id + "/view";
        let isModifyIntake = component.get("v.isModifyIntake");
        if(!isModifyIntake) {
            helper.openParentTabWithSubtab(component,event,urlString);
        } else {
            
        }
    },
    
})