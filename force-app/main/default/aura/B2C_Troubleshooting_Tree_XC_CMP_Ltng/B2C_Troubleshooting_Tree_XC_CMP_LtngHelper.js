({
    //function to load country codes
    getCountry : function(component, event, helper) {
        //console.log(component.get("v.recordId"));
        console.log('I am in get country class');
        var action = component.get("c.getselectOptions");
        action.setCallback(this, function(response){
            //alert(response.getReturnValue());
            component.set("v.Countries", response.getReturnValue());
        });
        $A.enqueueAction(action);
    },
    getAsset :function(component)
    {
        var action = component.get("c.getAssetName");
        action.setParams({"CaseId" : component.get("v.recordId")});
        action.setCallback(this, function(response){
            console.log('**GetAssets**'+response.getReturnValue());
            component.set("v.childAttr", response.getReturnValue());
            if(response.getReturnValue() == '' || response.getReturnValue()== null)
                component.set("v.childAttr1",'');
        });
       
        $A.enqueueAction(action);
    },
    //function to load Account Email
    getAccntEmail : function(component, event, helper) {
        //console.log(component.get("v.recordId"));
        var action = component.get("c.getAccntEmail");
        action.setParams({"CaseId" : component.get("v.recordId")});
        action.setCallback(this, function(response){
            //alert(response.getReturnValue());
            component.set("v.AccountEmail", response.getReturnValue());
        });
        $A.enqueueAction(action);
    },
    //function to get Case country which needs to be pre populated
    getCaseCountry : function(component, event, helper) {
        //alert(component.get("v.recordId"));
        var action = component.get("c.getCaseCountry");
        action.setParams({"CaseId" : component.get("v.recordId")});
        action.setCallback(this, function(response){
            //alert(response.getReturnValue());
            component.set("v.CaseCountry", response.getReturnValue());
        });
        $A.enqueueAction(action);
    },
    //function to get Case ProdCat which needs to be pre populated
    getCaseProdCat : function(component, event, helper) {
        //alert(component.get("v.recordId"));
        var action = component.get("c.getCaseProdCat");
        action.setParams({"CaseId" : component.get("v.recordId")});
        action.setCallback(this, function(response){
            //alert(response.getReturnValue());
            component.set("v.CaseProdCat", response.getReturnValue());
        });
        $A.enqueueAction(action);
    },
    //function to populate Product category based on prepopulted Country
    loadIntProdCat : function(component, event, helper) {
        //alert(component.get("v.recordId"));
        var allvalues = [];
        //alert(component.find("a_opt").value);
        var action = component.get("c.getIntProdCat");
        action.setParams({"CaseId" : component.get("v.recordId")});
        action.setCallback(this, function(response){
            //alert(response.getReturnValue());
            allvalues = response.getReturnValue();
            let unique_array = Array.from(new Set(allvalues))
            //alert(unique_array);
            component.set("v.ProdCategories", unique_array);
        });
        $A.enqueueAction(action);
    },
    //function to populate Complaint based on prepopulted Country
    loadIntComp : function(component, event, helper) {
        //alert(component.get("v.recordId"));
        var allvalues = [];
        //alert(component.find("a_opt").value);
        var action = component.get("c.getIntComp");
        action.setParams({"CaseId" : component.get("v.recordId")});
        action.setCallback(this, function(response){
            //alert(response.getReturnValue());
            allvalues = response.getReturnValue();
            let unique_array = Array.from(new Set(allvalues))
            //alert(unique_array);
            component.set("v.Complaints", unique_array);
        });
        $A.enqueueAction(action);
    },
    //Function to populate product categories based on the country selection
    loadProdCat : function(component, event, helper) {
        var allvalues = [];
        var action = component.get("c.getProdCategories");
        action.setParams({"CaseCnt" : component.find("a_opt").get("v.value")});
        action.setCallback(this, function(response){
            allvalues = response.getReturnValue();
            let unique_array = Array.from(new Set(allvalues))
            component.set("v.ProdCategories", unique_array);
            component.set("v.isOpenlast", false);
            component.set("v.isOpenFinal", false);
        });
        $A.enqueueAction(action);
    },
    //function to load complaints based on Country and Product category
    loadComplaints : function(component, event, helper) {
        //alert(component.find("prodCat").value);
        var caseCnt = '';
        component.set("v.isOpenlast", false);
        //method to populate the country. If user is not changing the country means it has to
        //assigned with case country
        if(component.find("a_opt").get("v.value"))
        {
            caseCnt = component.find("a_opt").get("v.value")
            //alert('In if cond'+caseCnt);
        }
        else
        {
            caseCnt = component.get("v.CaseCountry")
            //alert('In else cond'+caseCnt);
        }
        var caseProdCat = '';
        if(component.find("prodCat").get("v.value"))
        {
            caseProdCat = component.find("prodCat").get("v.value")
        }
        else
        {
            caseProdCat = component.get("v.CaseProdCat")
        }
        var allvalues = [];
        var action = component.get("c.getCaseComplaints");
        action.setParams({"caseCnt" : caseCnt,
                          "prodCat" : caseProdCat});
        action.setCallback(this, function(response){
            //alert(response.getReturnValue());
            allvalues = response.getReturnValue();
            //logic to get unique values
            let unique_array = Array.from(new Set(allvalues))
            //alert(unique_array);
            component.set("v.Complaints", unique_array);
            component.set("v.isOpenlast", false);
            component.set("v.isOpenFinal", false);
        });
        $A.enqueueAction(action);
        
    },
    //Logic to load Policies based on Country and Product Category
    loadPolicy : function(component, event, helper) {
        //alert(component.find("prodCat").value);
        var caseCnt = '';
        //method to populate the country. If user is not changing the country means it has to
        //assigned with case country
        if(component.find("a_opt").get("v.value"))
        {
            caseCnt = component.find("a_opt").get("v.value")
            //alert('In if cond'+caseCnt);
        }
        else
        {
            caseCnt = component.get("v.CaseCountry")
            //alert('In else cond'+caseCnt);
        }
        var caseProdCat = '';
        if(component.find("prodCat").get("v.value"))
        {
            caseProdCat = component.find("prodCat").get("v.value")
        }
        else
        {
            caseProdCat = component.get("v.CaseProdCat")
        }
        var allvalues = [];
        var action = component.get("c.getLegalPolicy");
        action.setParams({"caseCnt" : caseCnt,
                          "prodCat" : caseProdCat,
                          "complaint" : component.find("Complaint").get("v.value")});
        action.setCallback(this, function(response){
            console.log('***LegalPolicy : '+ JSON.stringify(response.getReturnValue()));
            component.set("v.LegalPolicy", response.getReturnValue());
        });
        $A.enqueueAction(action);
    },
    //Logic to populate first question based on Country, Category and complaint
    getQue : function(component, event, helper) {
        var caseCnt = '';
        //method to populate the country. If user is not changing the country means it has to
        //assigned with case country
        if(component.find("a_opt").get("v.value"))
        {
            caseCnt = component.find("a_opt").get("v.value")
            //alert('In if cond'+caseCnt);
        }
        else
        {
            caseCnt = component.get("v.CaseCountry")
            //alert('In else cond'+caseCnt);
        }
        var caseProdCat = '';
        if(component.find("prodCat").get("v.value"))
        {
            caseProdCat = component.find("prodCat").get("v.value")
        }
        else
        {
            caseProdCat = component.get("v.CaseProdCat")
        }
        var action = component.get("c.getQuest");
        action.setParams({"caseCnt" : caseCnt,
                          "prodCat" : caseProdCat,
                          "complaint" : component.find("Complaint").get("v.value"),
                          "qnum" : 1});
        action.setCallback(this, function(response){
            //alert(response.getReturnValue());
            component.set("v.Questions", response.getReturnValue());
            component.set("v.isOpenlast", false);
            component.set("v.isOpenFinal", false);
            component.set("v.FinRootCause",'');
            component.set("v.FinalSoln",'');
            var ques = response.getReturnValue();
            //alert(JSON.stringify(ques));
            for(var i = 0; i< ques.length; i++)
            {
                if(ques[i].Final_Root_Cause_XC__c!= null || ques[i].Final_Solution_XC__c!= null)
                {
                    component.set("v.FinRootCause", ques[i].Final_Root_Cause_XC__c);
                    component.set("v.FinalSoln", ques[i].Final_Solution_XC__c);
                }
            }
        });
        $A.enqueueAction(action);
    },
    //function to remove below questions when user relaize above question is correct
    removeOtherQues : function(component, event, helper) {
        var self = this;  // safe reference
        var quesadd = component.get("v.Questions");
        var quenum1 = event.getSource().get("v.text");
        var inde = -1;
        for(var i = 0; i<quesadd.length; i++)
        {
            if(quesadd[i].Concat_Ques_Num_and_Resolution_Ans_XC__c === quenum1)
            {
                inde = i;
            }
        }
        //alert('Index'+inde);
        //alert('obj Length: '+quesadd.length);
        if(inde  != -1)
        {
            for(var j = quesadd.length-1; j>inde; j--)
            {
                //alert('val of J: '+j);
                quesadd.splice(j, 1);
            }
            component.set("v.Questions", quesadd);
        }
    },
    unCheckNo : function(component, event, helper) {
        var self = this;  // safe reference
        var quenum1 = event.getSource().get("v.text");
        var quesadd = component.get("v.Questions");
        var notSatisrows = component.find("notsatis");
        for(var i = 0; i<quesadd.length; i++)
        {
            if(quesadd[i].Concat_Ques_Num_and_Resolution_Ans_XC__c === quenum1)
            {
                var temp = notSatisrows[i];
                //alert(temp);
                if(temp!=undefined)
                {
                    //alert('notSatisrows'+temp);
                    temp.set("v.value", false);    
                }
            }
        }
    },
    /*unCheckNo1 : function(component, event, helper) {
        var notSatisrows = component.find("notsatis");
        if(notSatisrows.length == undefined)
        {
            //alert('In if condition');
            var notSat = component.getElements();
            var temp = notSat;
            alert('temp'+event.getSource().get("v.value"));
            //temp.set("v.value", false);
           // alert(document.getElementById("notsatis").value);
        }
    },
    unCheckYes1 : function(component, event, helper) {
        var Satisrows = component.find("satis");
        //alert('Satisrows'+Satisrows.length);
        if(Satisrows.length == undefined)
        {
            //alert('In if condition');
            var Sati = component.getElements();
            var temp1 = Sati;
            alert('temp1'+event.getSource().get("v.value"));
            //temp1.set("v.value", false);
        }
    },*/
    unCheckYes : function(component, event, helper) {
        var self = this;  // safe reference
        var quenum2 = event.getSource().get("v.text");
        var quesadd = component.get("v.Questions");
        var satisrow = component.find("satis");
        //alert('satisrow'+JSON.stringify(satisrow));
        for(var j = 0; j<quesadd.length; j++)
        {
            if(quesadd[j].Concat_Ques_Num_and_Resolution_Ans_XC__c == quenum2)
            {
                var temp1 = satisrow[j];
                //alert('temp1'+temp1);
                if(temp1 != undefined)
                {
                    //alert(temp1);
                    temp1.set("v.value", false);
                }
            }
        }
    },
    //Logic to load data when USer clicks on Yes
    getSatisques : function(component, event, helper) {
        var self = this;  // safe reference
        var quenum1 = event.getSource().get("v.text");
        var queval = event.getSource().get("v.value");
        var fields = quenum1.split('~');
        var queNum = fields[0];
        //alert('queNum'+queNum);
        var resSoln = fields[1];
        if(queval)
        {
            component.set("v.lastSelectedOption",'Yes');
            if(resSoln === 'Yes')
            {
                component.set("v.isOpenFinal", true);     
                component.set("v.isOpenlast", false);
            }
            else
            {
                var caseCnt = '';
                //method to populate the country. If user is not changing the country means it has to
                //assigned with case country
                if(component.find("a_opt").get("v.value"))
                {
                    caseCnt = component.find("a_opt").get("v.value")
                    //alert('In if cond'+caseCnt);
                }
                else
                {
                    caseCnt = component.get("v.CaseCountry")
                }
                var caseProdCat = '';
                if(component.find("prodCat").get("v.value"))
                {
                    caseProdCat = component.find("prodCat").get("v.value")
                }
                else
                {
                    caseProdCat = component.get("v.CaseProdCat")
                }
                var quesadd = component.get("v.Questions");
                var queNum2 = +queNum + 1;
                var action = component.get("c.getQuest");
                action.setParams({"caseCnt" : caseCnt,
                                  "prodCat" : caseProdCat,
                                  "complaint" : component.find("Complaint").get("v.value"),
                                  "qnum" : queNum2});
                action.setCallback(this, function(response){
                    var ques = response.getReturnValue();
                    //component.set("v.FinRootCause",'');
            		//component.set("v.FinalSoln",'');
                    //alert(JSON.stringify(ques));
                    if(ques.length === 0)
                    {
                        component.set("v.isOpenlast", true);
                        component.set("v.isOpenFinal", false);  
                    }
                    else
                    {
                        for(var i = 0; i< ques.length; i++)
                        {
                            quesadd.push(ques[i]);
                            if(ques[i].Final_Root_Cause_XC__c!= null || ques[i].Final_Solution_XC__c!= null)
                            {
                                component.set("v.FinRootCause", ques[i].Final_Root_Cause_XC__c);
                                component.set("v.FinalSoln", ques[i].Final_Solution_XC__c);
                            }
                        }
                        //alert('quesadd'+JSON.stringify(quesadd));
                        component.set("v.Questions", quesadd);
                        component.set("v.isOpenFinal", false);
                    }
                    
                });
                $A.enqueueAction(action);
            }
        }
        else
        {
            component.set("v.isOpenFinal", false); 
            component.set("v.isOpenlast", false);
        }
    },
    //logic to load next question when user selects No
    getadQuestions : function(component, event, helper) {
        var self = this;  // safe reference
        var quenum1 = event.getSource().get("v.text");
        var queval = event.getSource().get("v.value");
        var fields = quenum1.split('~');
        var queNum = fields[0];
        //alert('queNum'+queNum);
        var resSoln = fields[1];
        //var satisrow = component.find("satis");
        //alert('satisrow'+JSON.stringify(satisrow));
        if(queval)
        {
        	component.set("v.lastSelectedOption",'No');
            if(resSoln === 'No')
            {
                component.set("v.isOpenFinal", true);    
                component.set("v.isOpenlast", false);
            }
            else
            {
                var caseCnt = '';
                //method to populate the country. If user is not changing the country means it has to
                //assigned with case country
                if(component.find("a_opt").get("v.value"))
                {
                    caseCnt = component.find("a_opt").get("v.value")
                    //alert('In if cond'+caseCnt);
                }
                else
                {
                    caseCnt = component.get("v.CaseCountry")
                }
                var caseProdCat = '';
                if(component.find("prodCat").get("v.value"))
                {
                    caseProdCat = component.find("prodCat").get("v.value")
                }
                else
                {
                    caseProdCat = component.get("v.CaseProdCat")
                }
                var quesadd = component.get("v.Questions");
                var queNum2 = +queNum + 1;
                var action = component.get("c.getQuest");
                action.setParams({"caseCnt" : caseCnt,
                                  "prodCat" : caseProdCat,
                                  "complaint" : component.find("Complaint").get("v.value"),
                                  "qnum" : queNum2});
                action.setCallback(this, function(response){
                    var ques = response.getReturnValue();
                    //component.set("v.FinRootCause",'');
            		//component.set("v.FinalSoln",'');
                    //alert(JSON.stringify(ques));
                    if(ques.length === 0)
                    {
                        component.set("v.isOpenlast", true);
                        component.set("v.isOpenFinal", false);  
                    }
                    else
                    {
                        for(var i = 0; i< ques.length; i++)
                        {
                            quesadd.push(ques[i]);
                            if(ques[i].Final_Root_Cause_XC__c!= null || ques[i].Final_Solution_XC__c!= null)
                            {
                                component.set("v.FinRootCause", ques[i].Final_Root_Cause_XC__c);
                                component.set("v.FinalSoln", ques[i].Final_Solution_XC__c);
                            }
                        }
                        component.set("v.Questions", quesadd);
                        component.set("v.isOpenFinal", false);
                    }
                    
                });
                $A.enqueueAction(action);
            }
        }
        else
        {
            component.set("v.isOpenFinal", false); 
            component.set("v.isOpenlast", false);
        }
    },
    //logic to populate final answer in modifiable field
    getFinalAns : function(component, event, helper) {
        var self = this;  // safe reference
        var quenum = [];
        var caseCnt = '';
        var action = component.get("c.getQuest");
        var quen = component.find("notsatis");
        //method to populate the country. If user is not changing the country means it has to
        //assigned with case country
        if(component.find("a_opt").get("v.value"))
        {
            caseCnt = component.find("a_opt").get("v.value")
            //alert('In if cond'+caseCnt);
        }
        else
        {
            caseCnt = component.get("v.CaseCountry")
            //alert('In else cond'+caseCnt);
        }
        var caseProdCat = '';
        if(component.find("prodCat").get("v.value"))
        {
            caseProdCat = component.find("prodCat").get("v.value")
        }
        else
        {
            caseProdCat = component.get("v.CaseProdCat")
        }
        var quenum1 = event.getSource().get("v.text");
        //alert('quenum1'+quenum1);
        //
        var fields = quenum1.split('~');
        var queNum = fields[0];
        var resSoln = fields[1];
        //var quenum3 =  quenum1.toString();
        action.setParams({"caseCnt" : caseCnt,
                          "prodCat" : caseProdCat,
                          "complaint" : component.find("Complaint").get("v.value"),
                          "qnum" : queNum});
        //alert('qnum'+qnum);
        action.setCallback(this, function(response){
            component.set("v.FinalAnswer", response.getReturnValue());            
        });
        $A.enqueueAction(action);
    },
    //Logic to display feed back section
    onChk : function(component, event, helper) {
        var feedback = event.getSource().get("v.value");
        if(feedback)
        {
            component.set("v.isOpenfeedback", true);
            component.find("feebYes").set("v.value",false);
            component.find("feebNo").set("v.value",true);
        }
        else
        {
            component.set("v.isOpenfeedback", false);
        }
    },
    //logic on sub mit button
    handleSub : function(component, event, helper) {
        var TTQuestionAnswersList =  component.get("v.TTQuestionAnswersList");
        var TTQuestionAnswersListString = JSON.stringify(TTQuestionAnswersList);
        //alert('I am in HandleClick Helper');
        var feedNo = component.find("feedbackchkbox").get("v.value");
        //var complaint = component.find("Complaint").get("v.value");
        //var retailer = component.find("retailer").get("v.value");
        
        var retailer = component.find("retailer").get("v.value");
        var popDateVal = component.get("v.purchaseDate");
        var caseID = component.get("v.recordId");
        console.log('Case ID'+caseID);
        var finalSol = '';
		var nbaSolution = '';
        var question =  '';
        var lastSelOption = component.get("v.lastSelectedOption");
        var feedbackeff = '';
        var sendmail = '';
        var Comm = '';
        var noError = 'Yes';
        var localPolicy = component.get("v.LegalPolicy");
        var locPolicyapp = 'No';
        var TroNotsuccessful = 'No';
        var caseCnt = '';
        var caseProdCat = '';
        if(component.find("prodCat").get("v.value"))
        {
            caseProdCat = component.find("prodCat").get("v.value")
        }
        else
        {
            caseProdCat = component.get("v.CaseProdCat")
        } 
        if(component.find("a_opt").get("v.value"))
        {
            caseCnt = component.find("a_opt").get("v.value")
            //alert('In if cond'+caseCnt);
        }
        else
        {
            caseCnt = component.get("v.CaseCountry")
            //alert('In else cond'+caseCnt);
        }
        //alert('sent'+component.find("sendmail").get("v.value"));
        if(component.find("sendmail").get("v.value"))
        {
            sendmail = 'Yes';
        }
        else
        {
            sendmail = 'No';
        }
        if(component.get("v.isOpenlast") == true)
        {
            var tempo = component.get("v.FinalAnswer");
            for(var i = 0; i< tempo.length; i++)
            {
            	question = tempo[i].Diagnostic_Question_XC__c;
                localPolicy = tempo[i].Local_Policy_Process_XC__c;
				nbaSolution = tempo[i].Solution_For_NBA__c;
            }
            finalSol = component.get("v.FinalSoln");
            console.log('Final Solution from attribute',finalSol);
            //rootCause = component.get("v.FinRootCause");
            locPolicyapp = 'Yes';
            TroNotsuccessful = 'Yes';
        }
        if(component.get("v.isOpenFinal")== true)
        {
            var tempo = component.get("v.FinalAnswer");
            for(var i = 0; i< tempo.length; i++)
            {
                question = tempo[i].Diagnostic_Question_XC__c;
                finalSol = tempo[i].Answer_XC__c;
                console.log('Final Solution from for loop',finalSol);
				nbaSolution = tempo[i].Solution_For_NBA__c;
                //rootCause = tempo[i].Root_Cause_XC__c;
            }
        }
        if(component.find("feedbackchkbox").get("v.value")== true)
        {
            var thelpedNo = component.find("feebNo").get("v.value");
            //alert('feebNo'+thelpedNo);
            var searchField = component.find("Commen");
            Comm =searchField.get("v.value");
            
            if(component.find("feebNo").get("v.value") == true)
            {
                feedbackeff = 'No';
            }
            else 
            {
                feedbackeff = 'Yes';
            }
            //alert(Comm.length);
            if ($A.util.isEmpty(Comm) && thelpedNo){
                searchField.set("v.errors", [{message:"Comments are mandatory."}]);
                noError = 'No';
                component.set("v.NoError", 'No');
            }
            else
            {
                component.set("v.NoError", 'Yes');
            }
        }
		
		var containsAsPerLocalPolicy = finalSol.includes("as per local policy"); 
        if(nbaSolution == undefined){
            nbaSolution = 'NA';
        }
		//check retailer field
		
        var action = component.get("c.createTask");
        action.setParams({"CaseId" : caseID,
                          "complaint" : component.find("Complaint").get("v.value"),
                          "feedComments" : Comm,
                          "feedEff" : feedbackeff,
                          "quest" : question,
                          "solution" : finalSol,
                          "lastSelOption" : lastSelOption,
                          "retailer" : retailer,
                          "sendMail" : sendmail,
                          "noError" : noError,
                          "localPolicy" : localPolicy,
                          "locPolicyapp" : locPolicyapp,
                          "TroNotsuccessful" : TroNotsuccessful,
                          "caseCnt": caseCnt,
                          "accntEmail": component.get("v.AccountEmail"),
                          "TTQuestionAnswersWrapperStr" : TTQuestionAnswersListString,
                          "caseProdCat" : caseProdCat,
						  "containsAsPerLocalPolicy" : containsAsPerLocalPolicy,
                          "nbaSolution" : nbaSolution,
                          "POP":popDateVal});
        
        action.setCallback(this, function(response){
            var ret = response.getReturnValue();   
            
        });
        $A.enqueueAction(action);
         
       // if(component.get("v.selectedRecord") != '' || component.get("v.childAttr1") == '' || component.get("v.childAttr1") == null){
        if(component.get("v.selectedRecord") == ''){ 
            var assName = component.get("v.childAttr");
            component.set("v.selectedRecord",assName);
            }
        
         var action1 = component.get("c.getcaseData");
        action1.setParams({"caseId" : component.get("v.recordId"),
                           "compVal": component.find("Complaint").get("v.value"),
                           "SelectRec" :component.get("v.selectedRecord"),
                            "TTQuestionAnswersWrapperStr" : TTQuestionAnswersListString,
                           "retVal": component.find("retailer").get("v.value"),
                           "troubleShoot_Solution":finalSol,
                           });
        action1.setCallback(this, function(response){
            
        });
        $A.enqueueAction(action1);
        //helper.setOutput(component,event);        
        if(noError != 'No'){
            $A.get('e.force:refreshView').fire();
        }
        
    },
    setOutput : function(component, event, helper) {
        //alert('I am in SetOutput Helpler');
        if(component.get("v.NoError")=='Yes')
        {
            var caseId = component.get("v.recordId");
            
            var workspaceAPI = component.find("workspace");
            
            workspaceAPI.getFocusedTabInfo().then(function(response) {
                        var focusedTabId = response.tabId;
                        component.set("v.recordId",caseId);
                        //workspaceAPI.closeTab({tabId: focusedTabId});
                        workspaceAPI.openTab({
                            recordId: caseId,
                            focus: true
                        }).then(function(response) {
                            workspaceAPI.focusTab({
                                tabId: response
                            });
                            setTimeout(function(){
                                $A.get('e.force:refreshView').fire();
                            }, 1000); 

                        })
                        .catch(function(error) {
                            console.log(error);
                        });

                    });
        }
	},
    //logic to update No Radio button as soon as we click Yes radio button
    changnofeed : function(component, event, helper) {
        var selected = component.find("feebNo")
        selected.set("v.value",false);
    },
    //logic to update Yes Radio button as soon as we click No radio button
    changyesfeed : function(component, event, helper) {
        var selected = component.find("feebYes")
        selected.set("v.value",false);
    },
    //logic to collect question and answers
    getQuesAns: function(component, event, selectedOption){
        var TTQuestionAnswersList =  component.get("v.TTQuestionAnswersList");
        //console.log('***TTQuestionAnswersList 592'+JSON.stringify(TTQuestionAnswersList));
        var quenum1 =  event.getSource().get("v.text");
        var question = event.getSource().get("v.name");
        var selectedValue = event.getSource().get("v.value");
        var fields = quenum1.split('~');
        var queNum = fields[0];
        var TTQuestionAnswer = component.get("v.TTQuestionAnswer");
        var arrayIndex = queNum - 1;
        if(selectedValue == true){
            TTQuestionAnswer = { 'questionText' : question,
             'answerText' : selectedOption,
             'QuestionNumber' : queNum
                            };                 
            TTQuestionAnswersList.splice(arrayIndex, 1, TTQuestionAnswer);
            for(var i = TTQuestionAnswersList.length; i > arrayIndex; i--){
                if(typeof TTQuestionAnswersList[i] === 'undefined'){
                    //index does not exists in an array
                }else{
                    //index exists and need to remove
                    TTQuestionAnswersList.splice(i, 1);
                }            
        	}
        }else if(selectedValue == false){            
            
            for(var i = TTQuestionAnswersList.length; i > arrayIndex; i--){
                if(typeof TTQuestionAnswersList[i] === 'undefined'){
                    //index does not exists in an array
                }else{
                    //index exists and need to remove
                    TTQuestionAnswersList.splice(i, 1);
                }            
        	}
            TTQuestionAnswersList.splice(arrayIndex, 1);
        }      
        
        component.set("v.TTQuestionAnswersList",TTQuestionAnswersList);
        //console.log('***TTQuestionAnswersList after push'+JSON.stringify(TTQuestionAnswersList));       
    },
    submitTroubleShoot:function(component,event,helper)
    {
        
        var validTroubleShoot = true;
        var retailField = component.find("retailer");
        var retailVal = retailField.get("v.value");
        if(retailVal=='' || retailVal==null || retailVal=='Undefined')
        {
            validTroubleShoot=false;
            component.set("v.retailValidationMsg","Please fill Retailer field.");
        }else{
            component.set("v.retailValidationMsg","");
        }
        
        //Date Validation on Submit 
        var purchaseDateVal = component.get("v.purchaseDate")
        if(purchaseDateVal=='' || purchaseDateVal==null || purchaseDateVal=='Undefined')
        {	
            validTroubleShoot=false;
            component.set("v.dateValidationMsg","Please choose datepicker calendar for correct date time format");
        }else{
             component.set("v.dateValidationMsg","");
        }
        
        if(validTroubleShoot==true)
        {
                this.handleSub(component,event);
                this.setOutput(component,event);
        }
    },
    handleRetailChanged :function(component,event,helper)
    {
        var retailField = component.find("retailer");
        var retailVal = retailField.get("v.value");
        if(retailVal=='' || retailVal==null || retailVal=='Undefined')
        {
            component.set("v.retailValidationMsg","Please fill Retailer field.");
        }else{
            component.set("v.retailValidationMsg","");
        }
        
        
    },
    handleDateChanged :function(component,event,helper)
    {
        var purchaseDateVal = component.get("v.purchaseDate")
        if(purchaseDateVal=='' || purchaseDateVal==null || purchaseDateVal=='Undefined')
        {
            component.set("v.dateValidationMsg","Please choose datepicker calendar for correct date time format");
        }else{
             component.set("v.dateValidationMsg","");
        }
    }
})