({  
    init: function(component, event, helper) {
         var paramString = location.search.substring(location.search.indexOf('?') + 1);
         var paramValue = paramString.split('=')
         var searchText = (paramValue[1])? paramValue[1]: '';
        
         searchText= searchText.replace(/[+]/g, ' ');
         searchText = decodeURIComponent(searchText);
         console.log('..searchText from URL Param:::'+searchText);
         component.set("v.searchText", searchText) ;
         helper.findcontent(component, event,helper);
    },
    searchContent: function(component, event, helper) {
       	 var searchtext = component.find("search-page-text").get("v.value"); 
         console.log('...in searchContent::'+searchtext) ;
         if(searchtext =='' || searchtext ==null){
            searchtext='';
            component.set("v.errorString",$A.get("$Label.c.B2B2C_GlobalSearch_TextNull_Notification"));
         } 
        else{
          var searchInputText = encodeURIComponent(searchtext);
          var searchUrl = $A.get("$Label.c.B2B2C_CommunityURL") +'customglobalsearch?searchText='+searchInputText;;
          console.log('...in searchContent::'+searchUrl) ; 
       	  component.set("v.globalSearchUrl", searchUrl); 
          component.set("v.errorString",'');
          component.set("v.searchText", searchtext) ;
          if(event.getParams().keyCode == 13){
              location.href = searchUrl;
          }  
        }
    },
    
    refineData: function(component, event, helper){
        var refinerType = event.currentTarget.dataset.id;
        if(refinerType=='Cases'){
            component.set("v.ShowCaseList", true) ;
            component.set("v.ShowAccountList", false) ;
			component.set("v.ShowArticleList", false) ;
			component.set("v.ShowContactList", false) ;
			component.set("v.ShowAssetList", false) ;
            var refinerAuraId = 'caseRefiner';
            helper.changeRefinerClass(component, event, helper, refinerAuraId);
        }else if(refinerType == 'Accounts'){
            component.set("v.ShowAccountList", true) ;
            component.set("v.ShowCaseList", false) ;
			component.set("v.ShowArticleList", false) ;
			component.set("v.ShowContactList", false) ;
			component.set("v.ShowAssetList", false) ;
            var refinerAuraId = 'accountRefiner';
        	helper.changeRefinerClass(component, event, helper, refinerAuraId);
        }else if(refinerType == 'Articles'){
			component.set("v.ShowArticleList", true) ;
            component.set("v.ShowAccountList", false) ;
			component.set("v.ShowContactList", false) ;
            component.set("v.ShowCaseList", false) ;
			component.set("v.ShowAssetList", false) ;
			var refinerAuraId = 'articleRefiner';
        	helper.changeRefinerClass(component, event, helper, refinerAuraId);
        }else if(refinerType == 'Assets'){
			component.set("v.ShowAssetList", true) ;
			component.set("v.ShowArticleList", false) ;
            component.set("v.ShowAccountList", false) ;
            component.set("v.ShowCaseList", false) ;
			component.set("v.ShowContactList", false) ;
			var refinerAuraId = 'assetRefiner';
        	helper.changeRefinerClass(component, event, helper, refinerAuraId);
        }else if(refinerType == 'Contacts'){
			component.set("v.ShowContactList", true) ;
			component.set("v.ShowArticleList", false) ;
            component.set("v.ShowAccountList", false) ;
            component.set("v.ShowCaseList", false) ;
			component.set("v.ShowAssetList", false) ;
			var refinerAuraId = 'contactRefiner';
        	helper.changeRefinerClass(component, event, helper, refinerAuraId);
        }
    },
   })