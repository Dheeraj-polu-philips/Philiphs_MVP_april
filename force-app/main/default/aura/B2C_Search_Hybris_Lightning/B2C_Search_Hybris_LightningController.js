({
    doInit: function(cmp, event, helper){  
		
        var url = window.location.href
        var pattern = 'orderNumber';
        console.log(url);
        if(url.includes(pattern))
        {
        var order = url.substring(url.lastIndexOf(pattern)+12, url.length); 
        if(order != null || order != ''){
            cmp.set("v.caseOrder",order);
            helper.RenderOrderDetails(cmp,event, helper);  
         }
        }
     	helper.accEmailHelper(cmp, event, helper);
    },
    
  
    searchHybris : function(cmp, event, helper){ 
    	 
       	helper.searchHybris(cmp,event, helper);    
    },
    
    DisableEmail: function(cmp, event, helper){  
       	helper.methodCheckDefault2(cmp,event, helper);    
    },

    ClickFunc :function(cmp, event, helper){ 
        helper.RenderOrderTable(cmp,event, helper); 
    },
    
    SaveToCase :function(cmp, event, helper){ 
        helper.SaveToCase(cmp,event, helper); 
       // helper.RefreshTab(cmp,event, helper); 
    },
    
    handleRadioClick :function(cmp, event, helper){ 
        helper.radioClicked(cmp,event, helper); 
    }
})