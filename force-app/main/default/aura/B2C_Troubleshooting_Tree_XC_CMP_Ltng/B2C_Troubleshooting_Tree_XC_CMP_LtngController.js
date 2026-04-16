({
	doInit : function(component, event, helper) {
        var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
    	component.set('v.todayDate', today);
        //console.log('inside controller');
        helper.getAsset(component);
		helper.getCountry(component);
        helper.getAccntEmail(component);
        helper.getCaseCountry(component);
        //helper.getCaseProdCat(component);
        helper.loadIntProdCat(component);
        //helper.loadIntComp(component);
        
        //helper.loadComplaints(component);
	},
    change : function(component, event, helper) {
        component.set("v.isOpen", false);
        helper.loadProdCat(component);
        helper.loadComplaints(component);
	},
    getComplaints : function(component, event, helper) {
        helper.loadComplaints(component);
        //helper.loadPolicy(component);
        component.set("v.isOpen", false);
	},
    getQuestions : function(component, event, helper) {
        component.set("v.isOpen", true);
        helper.getQue(component,event);
        helper.loadPolicy(component,event);
	},
    feedBackSec : function(component, event, helper) {
        helper.removeOtherQues(component,event);
        helper.getSatisques(component,event);
        helper.unCheckNo(component,event);
        //helper.unCheckNo1(component,event);
        helper.getFinalAns(component,event);
        var selectedOption = "Yes";
        helper.getQuesAns(component,event, selectedOption);
        
	},
    getaddQuestions : function(component, event, helper) {
        //component.set("v.isOpen", true);
        helper.removeOtherQues(component,event);
        helper.getadQuestions(component,event);
        helper.unCheckYes(component,event);
        //helper.unCheckYes1(component,event);
        helper.getFinalAns(component,event);
        var selectedOption = "No";
        helper.getQuesAns(component,event, selectedOption);
	},
    onCheck : function(component, event, helper) {
        helper.onChk(component,event);
	},
    handleClick : function(component, event, helper) {
    	helper.submitTroubleShoot(component,event,helper);
    },
    changenofeed : function(component, event, helper) {
        helper.changnofeed(component);
    },
    changeyesfeed : function(component, event, helper) {
        helper.changyesfeed(component);
    },
    handleComponentEvent:function(component, event, helper){
        
        console.log('&&&&'+component.get("v.childAttr1"));
       // if(component.get("v.childAttr1") == '')
        //{
           var selectedAccountGetFromEvent = event.getParam("assetByEvent");
           console.log('%%In event in trouble%%%'+selectedAccountGetFromEvent);
           component.set("v.selectedRecord" , selectedAccountGetFromEvent); 
       //}
        /*else{
             component.set("v.selectedRecord" ,component.get("v.childAttr"));
        }*/
      
       
    },
    retailChanged:function(component,event,helper)
    {
        helper.handleRetailChanged(component,event,helper);
    },
    dateChanged:function(component,event,helper)
    {
     	helper.handleDateChanged(component,event,helper);   
    }
})