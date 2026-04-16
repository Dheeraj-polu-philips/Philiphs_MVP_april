({
    
    doInit: function(component, event){
      
     console.log('hello');  
        console.log('Profile Name is :' +component.get("v.article.profname"));
	 var url = window.location.href
     console.log('url is : '+url);
        var pattern = '&caseId=';
        var patternLgtn ='Case%2F';
        if(url.includes(pattern))
        {
        var c = url.substring(url.lastIndexOf(pattern)+8, url.lastIndexOf(pattern)+23);
             	console.log('checking case id 1 '+c)
        
        if(c != null || c != ''){
            component.set("v.caseId",c);
          }
        } 
        else if(url.includes(patternLgtn)){
           var c = url.substring(url.lastIndexOf(patternLgtn)+7, url.lastIndexOf(patternLgtn)+22);
             	console.log('checking case id 2 '+c)
        
        if(c != null || c != ''){
            component.set("v.caseId",c);
          } 
        }
        
        var action = component.get("c.showAttachToCase");
        console.log('in user check');
          action.setCallback(this, function(response) { 
              var state = response.getState();
            if (state === "SUCCESS") {
             
              var data = response.getReturnValue();
                 console.log('showCaseAttach value'+ data);  
                 component.set("v.showCaseAttach",data);
            }
          });
        $A.enqueueAction(action);
        var action = component.get("c.checkUser");
        console.log('in user check');
          action.setCallback(this, function(response) { 
              var state = response.getState();
            if (state === "SUCCESS") {
             
              var data = response.getReturnValue();
                 console.log('user value'+ data);  
                 component.set("v.userInt",data);
            }
          });
        $A.enqueueAction(action); 

        
        
		var action = component.get("c.checkUserProf");
        console.log('in user prof check');
          action.setCallback(this, function(response) { 
              var state = response.getState();
            if (state === "SUCCESS") {
             
              var data = response.getReturnValue();
                 console.log('user prof value'+ data);  
                 component.set("v.userProf",data);
            }
          });
        $A.enqueueAction(action); 
        
        var action = component.get("c.checkUserRoleforFeedback");
        console.log('in user Role for Feedback check');
          action.setCallback(this, function(response) { 
              var state = response.getState();
            if (state === "SUCCESS") {
             
              var data = response.getReturnValue();
                 console.log('user userRoleFeedback value'+ data);  
                 component.set("v.userRoleFeedback",data);
            }
          });
        $A.enqueueAction(action); 
        
        
         var c = component.get("v.caseId");
         
         var action = component.get("c.checkCase");
         action.setParams({caseID:c});
          action.setCallback(this, function(response) { 
              var state = response.getState();
            if (state === "SUCCESS") {
               var data = response.getReturnValue();
                 var u = component.get("v.userInt");
                 
                if(data != null){
                var caseNumber = "Original Case Number : "+data;
                var CaseNo = ""+data;
                }
                else
                 var caseNumber = "";   
                console.log('case nunmber '+data);
                console.log('%%%%%%%%%%%%%%'+component.get("v.userInt"));
                if(u == true){
                 component.set("v.Feedback",caseNumber);
                 component.set("v.caseNumber",CaseNo);   
                }
            }
          });
        $A.enqueueAction(action); 
        
        var recId = component.get("v.recordId");
        console.log('%%%%%recId...'+recId);
         var c = component.get("v.caseId");
        console.log('%%%%%caseId...'+recId);
         var action = component.get("c.getArticleViews");
         action.setParams({articleId:recId,
                          caseId: c});
         action.setCallback(this, function(response) { 
              var state = response.getState();
            if (state === "SUCCESS") {
              var data = response.getReturnValue();
                 console.log('article view'+ data); 
            }
         });
        $A.enqueueAction(action);
        
        
    },
    
    afterScriptsLoaded:  function(component, event){
        console.log('helloo');
        // console.log('case id'+component.get("v.caseId")); 
        var recId = component.get("v.recordId");
        console.log('recId...'+recId);
        var action = component.get("c.getArticles");
        action.setParams({artId:recId});
        action.setCallback(this, function(response) {      
            //console.log('status '+response.getState());
            var ResponseValue = response.getReturnValue();
            // Checking support agent profile and setting value for feedback visibility.
                var proName = ResponseValue.profname;
                console.log('Name of Pro :'+proName);
        		var Profiles = $A.get("$Label.c.B2B2C_Profiles_AdditionalInfo");
				component.set("v.ProfileName", Profiles);
				var Profiles_split = Profiles.split(',');
                console.log('Profiles_split :'+Profiles_split);
        		var check = Profiles_split.includes(proName);
            console.log('check prof  :' +check);
            
            component.set("v.hide",!(check));
            console.log(component.get("v.hide"));
        //
            //var converter = new showdown.Converter();
            //Amruta : US266773 : 19-apr-2018 : NEW js file with 1.7 version, has attribute to open link in new tab.
            var converter = new showdown.Converter({ openLinksInNewWindow: true,disableForced4SpacesIndentedSublists: true});
            var bodyValue , html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body0__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body0__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body1__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body1__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body2__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body2__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body3__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body3__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body4__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body4__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body5__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body5__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body6__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body6__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body7__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body7__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body8__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body8__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body9__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body9__c = html; 
            
            bodyValue = ResponseValue.knowledgeArticle.Body10__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body10__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body11__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body11__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body12__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body12__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body13__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body13__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body14__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body14__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body15__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body15__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body16__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body16__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body17__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body17__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body18__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body18__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body19__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body19__c = html;
            
            bodyValue = ResponseValue.knowledgeArticle.Body20__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Body20__c = html;
            
            
            bodyValue = ResponseValue.knowledgeArticle.Internal_Comments__c;
            html = converter.makeHtml(bodyValue); 
            ResponseValue.knowledgeArticle.Internal_Comments__c = html;
            
            component.set("v.article", response.getReturnValue());
            console.log('Response....'+JSON.stringify(component.get("v.article")));            
     
            
        });
        $A.enqueueAction(action); 
         
    },
    artMainInfoSec :function(component,helper, event) {
        var MarketingInfo = component.find('artMainInfo');
        $A.util.toggleClass(MarketingInfo, "slds-hide");
        var toggleMenu = component.find('accHdnartMainInfo');
        $A.util.toggleClass(toggleMenu, 'accHdnOpenCls'); 
    },
    markDwnMainInfoSec :function(component,helper, event) {
        var MarketingInfo = component.find('markDwnMainInfo');
        $A.util.toggleClass(MarketingInfo, "slds-hide");
        var toggleMenu = component.find('accHdnmarkDwnMainInfo');
        $A.util.toggleClass(toggleMenu, 'accHdnOpenCls'); 
    },
     additionalInfoSection :function(component, event,helper) {
        var additionalInfo = component.find('additionalInfo');
        $A.util.toggleClass(additionalInfo, "slds-hide");
        
        var toggleMenu = component.find('accHdnConsumerNameInfo');
        $A.util.toggleClass(toggleMenu, 'accHdnOpenCls'); 
    },
    detailInfoSection :function(component, event,helper) {
        var detailInfo = component.find('detailInfo');
        $A.util.toggleClass(detailInfo, "slds-hide");
        
        var toggleMenu = component.find('accHdndetailInfo');
        $A.util.toggleClass(toggleMenu, 'accHdnOpenCls'); 
    },
    feedbackSection :function(component, event,helper) {
        var feedbackSection = component.find('feedbackSection');
        $A.util.toggleClass(feedbackSection, "slds-hide");
        
        var toggleMenu = component.find('accHdndfeedback');
        $A.util.toggleClass(toggleMenu, 'accHdnOpenCls'); 
       
    },
    submitFeedback :function(component, event,helper) {
        var waitingPanel = component.find('autoPopulateSpinner');
        component.set("v.spinner", true);
           // $A.util.addClass(waitingPanel, 'spinner-show');
        var articleid = component.get("v.article.knowledgeArticle.Id");
        console.log('val is-->'+JSON.stringify(component.get("v.article.knowledgeArticle.Id")));
        var feedbackstring = component.get("v.Feedback");
        var articleRating = component.get("v.Rating");
        var feedbackType = component.get("v.FeedbackType");
        var modelNumberString = component.get("v.ModelNumber");
        console.log('articleRating - '+ articleRating);
        console.log('feedbackType - '+feedbackType );
        console.log('modelNumberString - '+modelNumberString );
        if(articleRating === "undefined" || articleRating =='' || feedbackstring === "undefined" || feedbackstring =='' || feedbackType === "undefined" || feedbackType =='' || modelNumberString === "undefined" || modelNumberString ==''){
           alert('Please Fill Feedback Information');
           component.set("v.spinner", false);
           return;
        }
        var action = component.get("c.casefeedback");
        action.setParams({Articleid:articleid,
                          Feedback: feedbackstring,
                          Rating:articleRating,
                          Type: feedbackType,
                          MNumber:modelNumberString});
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var returndata = response.getReturnValue();
                component.set("v.returndata", returndata);
                 //$A.util.removeClass(waitingPanel, 'spinner-show');
                component.set("v.spinner", false);
                console.log('return is-->'+returndata);
                component.set("v.Feedback", null);
                component.set("v.isOpen", true);
               /* var showToast = $A.get('e.force:showToast');
                showToast.setParams(
            {
                "title": "Success!",
                'message': returndata
            }
        );

        //fire the event
        showToast.fire();*/
            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
            });
        $A.enqueueAction(action); 
    },
    
   attach : function(component, event, helper){ 
    	helper.attachToCase(component,event, helper);
       setTimeout(function() { 
                      component.set("v.isOpen", false);
                }, 2000);
    },
    
    closeModel: function(component, event, helper) {
      component.set("v.isOpen", false);
   },
})