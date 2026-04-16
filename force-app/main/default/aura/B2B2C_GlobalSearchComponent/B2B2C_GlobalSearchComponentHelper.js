({
    findcontent: function(component, event,helper) {
        var searchtext = component.find("search-page-text").get("v.value");        
        console.log(searchtext) ;  
        if(searchtext!='' && searchtext!=null){     
        	component.set("v.errorString",'');
            component.set("v.ShowAccountList", true) ;
           	component.set("v.ShowCaseList", false) ;
            helper.searchMethod(component,event,helper,searchtext);
        }
        else{
             component.set("v.errorString",$A.get("$Label.c.B2B2C_GlobalSearch_TextNull_Notification"));
        }
    },
    searchMethod: function(component,event,helper,searchString) {
        var action = component.get("c.searchResult");
        action.setParams({searchText : searchString,
                          });
        action.setCallback(this, function(response) {
            var state = response.getState(); 
            if (state === "SUCCESS") { 
                var searchResult = response.getReturnValue();
                console.log('searchResult...'+searchResult);
               	component.set("v.SearchResultItems",searchResult); 
                               
                if(searchResult.length==5){
                    component.set("v.errorString",$A.get("$Label.c.B2B2C_GlobalSearch_NoResult_Notification"));
                }
				else if(searchResult[0].exceptionMsg !='' || searchResult[0].exceptionMsg !=null || searchResult[0].exceptionMsg !='undefined'){
					console.log('set errorString...');
                    component.set("v.errorString",searchResult[0].exceptionMsg);
				}
                else 
                    component.set("v.errorString",'');
            }
        });
        $A.enqueueAction(action);
    },
    changeRefinerClass : function(component, event, helper, refinerAuraId){
        var refinerTypesArray = new Array();
		refinerTypesArray.push('accountRefiner');
		refinerTypesArray.push('caseRefiner');
		refinerTypesArray.push('articleRefiner');
		refinerTypesArray.push('assetRefiner');
		refinerTypesArray.push('contactRefiner');
		
        console.log('....refiner array length'+refinerTypesArray.length);
        for (var index = 0; index < refinerTypesArray.length; index++) {
           if(refinerAuraId == refinerTypesArray[index]){
               //var cmp1 = component.find(refinerTypesArray[index]);
               //$A.util.addClass(cmp1, 'active'); 
               document.getElementById(refinerTypesArray[index]).className = "active"; 
               console.log('... active class added for::'+refinerAuraId);
            }
            else{
                //var cmp2 = component.find(refinerTypesArray[index]);
                //$A.util.removeClass(cmp2, 'active');
                document.getElementById(refinerTypesArray[index]).className = ""; 
                console.log('... active class removed for::'+refinerTypesArray[index]);
            }
             
        }             
    },   
})