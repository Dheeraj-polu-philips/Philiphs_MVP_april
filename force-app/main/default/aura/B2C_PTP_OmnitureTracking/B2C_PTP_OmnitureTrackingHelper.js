({
    OmnitureCreation : function(component,event,helper) { 
        try{
        var strUrl = location.search;
        var strUrlArray = strUrl.split('?');
        strUrl = strUrlArray[1];
        strUrlArray = strUrl.split('&');
        var myLocaleVal = strUrlArray[1].slice(7,12);
        var Locale;
        var Language;
        for (var i = 0; i < strUrlArray.length; i++){            
            var newstrArray = strUrlArray[i].split('=');
            if(newstrArray[0] == "locale"){
                Locale = newstrArray[1];
                component.set("v.locale1", Locale); 
                Locale = Locale.substring(Locale.indexOf("_") + 1);
                Locale = Locale.toLowerCase();
                if(Locale == 'sa' || Locale == 'rw')
                {
                    component.set("v.locale", 'me'); 
                }
                else
                {
                    component.set("v.locale", Locale);
                }
            } 
            if(newstrArray[0] == "language"){
                Language = newstrArray[1];
                if(Language == 'cy')
                {
                    component.set("v.language", 'En'); 
                }
                else if(Language == 'uk')
                {
                    component.set("v.language", 'Ru');   
                }
                    else if(Language == 'in')
                    {
                        component.set("v.language", 'Id');   
                    }
                        else if(Language.length == 5)
                        {
                            Language = Language.substring(0, Language.indexOf("_"));
                            Language = Language.charAt(0).toUpperCase() + Language.slice(1);
                            component.set("v.language", Language);
                        } 
                            else
                            {
                                Language = Language.charAt(0).toUpperCase() + Language.slice(1);
                                component.set("v.language", Language);
                            }
            }
        }
        
        var OmintureMetaDivision = document.createElement('meta'); 
        OmintureMetaDivision.name ="PHILIPS.METRICS.DIVISION";
        OmintureMetaDivision.content = "CP";
        document.getElementsByTagName('head')[0].appendChild(OmintureMetaDivision);
        
        var OmintureMetaCountryName = document.createElement('meta');  
        OmintureMetaCountryName.name ="PHILIPS.METRICS.COUNTRY" ;
        OmintureMetaCountryName.content =component.get("v.locale");	
        document.getElementsByTagName('head')[0].appendChild(OmintureMetaCountryName); 
        
        var OmintureMetaLanguage = document.createElement('meta');  
        OmintureMetaLanguage.name ="PHILIPS.METRICS.LANGUAGE" ;
        OmintureMetaLanguage.content = component.get("v.language");		
        document.getElementsByTagName('head')[0].appendChild(OmintureMetaLanguage); 
        
        var OmintureMetaSectionName = document.createElement('meta');  
        OmintureMetaSectionName.name ="PHILIPS.METRICS.SECTION" ;
        OmintureMetaSectionName.content = "product_tester_platform";	
        document.getElementsByTagName('head')[0].appendChild(OmintureMetaSectionName); 
        
        var OmintureMetaPageName = document.createElement('meta');  
        OmintureMetaPageName.name ="PHILIPS.METRICS.PAGENAME" ;
        OmintureMetaPageName.content = component.get("v.PageName");	
        document.getElementsByTagName('head')[0].appendChild(OmintureMetaPageName); 
        
        var OmintureMetaRepSuiteName = document.createElement('meta');  
        OmintureMetaRepSuiteName.name ="PHILIPS.METRICS.REPSUITE" ;
        OmintureMetaRepSuiteName.content = "philipsglobal";	
        document.getElementsByTagName('head')[0].appendChild(OmintureMetaRepSuiteName);
        /*
        		var DTMConsent = document.createElement('meta'); 
                DTMConsent.name ="PHILIPS.METRICS.CONSENT";
                DTMConsent.content = "expressed";
                document.getElementsByTagName('head')[0].appendChild(DTMConsent);*/
        
        /*var OmintureScript = document.createElement('script');
        OmintureScript.setAttribute('name','Omniture');
        OmintureScript.setAttribute('src','//www.crsc.philips.com/crsc/scripts/s_code_philipsglobal.js');                   
        OmintureScript.setAttribute("type","text/javascript");
        document.getElementsByTagName("head")[0].appendChild(OmintureScript);*/
            var environmentVal = 'www'; // this need to be change as per the environment {{env}} = dev|tst|acc|stg|prd (set per environment)
            myLocaleVal= myLocaleVal.toLowerCase();
            var LocaleList = [
                ['ar_AE','.philips.ae'],
                ['ar_EG','.philips.com.eg'],
                ['ar_RW','.philips.ae'],
                ['bg_BG','.philips.bg'],
                ['cs_CZ','.philips.cz'],
                ['da_DK','.philips.dk'],
                ['de_AT','.philips.at'],
                ['de_CH','.philips.ch'],
                ['de_DE','.philips.de'],
                ['el_GR','.philips.gr'],
                ['en_AE','.philips.ae'],
                ['en_AU','.philips.com.au'],
                ['en_CA','.philips.ca'],
                ['en_EG','.philips.com.eg'],
                ['en_GB','.philips.co.uk'],
                ['en_ID','.philips.co.id'],
                ['en_IN','.philips.co.in'],
                ['en_KE','.philips.co.ke'],
                ['en_MY','.philips.com.my'],
                ['en_PH','.philips.com.ph'],
                ['en_SA','.philips.sa'],
                ['en_SG','.philips.com.sg'],
                ['en_US','.usa.philips.com'],
                ['en_ZA','.philips.co.za'],
                ['es_AR','.philips.com.ar'],
                ['es_CL','.philips.cl'],
                ['es_ES','.philips.es'],
                ['es_MX','.philips.com.mx'],
                ['fr_BE','.philips.be'],
                ['fr_CA','.philips.ca'],
                ['fr_CH','.philips.ch'],
                ['fr_FR','.philips.fr'],
                ['hr_HR','.philips.hr'],
                ['hu_HU','.philips.hu'],
                ['id_ID','.philips.co.id'],
                ['it_IT','.philips.it'],
                ['ja_JP','.philips.co.jp'],
                ['lt_LT','.philips.lt'],
                ['lv_LV','.philips.lv'],
                ['nl_BE','.philips.be'],
                ['nl_NL','.philips.nl'],
                ['no_NO','.philips.no'],
                ['pl_PL','.philips.pl'],
                ['pt_BR','.philips.com.br'],
                ['pt_PT','.philips.pt'],
                ['ro_RO','.philips.ro'],
                ['ru_RU','.philips.ru'],
                ['sk_SK','.philips.sk'],
                ['sl_SI','.philips.si'],
                ['sv_SE','.philips.se'],
                ['th_TH','.philips.co.th'],
                ['tr_TR','.philips.com.tr'],
                ['uk_UA','.philips.ua'],
                ['vi_VN','.philips.com.vn'],
                ['fi_FI','.philips.fi']
            ];
            
            var GTMScriptTag = document.createElement('script');
            for(i=0;i<=LocaleList.length;i++){
                if(myLocaleVal == LocaleList[i][0].toLowerCase()){
                    GTMScriptTag.setAttribute('src','https://' + environmentVal + LocaleList[i][1].toLowerCase() +'/a1l4rgpa1fx2crzaqh/t1lmzeth8pa31a2imnwvn.js');
                    break;
                }
            }
            GTMScriptTag.setAttribute('async','');
            document.getElementsByTagName("head")[0].appendChild(GTMScriptTag);
        }
        catch(err) {
            console.log("GTM Error: " + err.message);
        }
    },
    
    bvReviewScript : function(component,event,helper) { 
        var BVScript = document.createElement('script');
        BVScript.setAttribute('name','bv');
        BVScript.setAttribute('src','https://apps.bazaarvoice.com/deployments/philipsglobal/crm_campaigns/production/'+component.get("v.locale1")+'/bv.js'); /* ../resource/1571731332000/B2C_PTP_BVPopUp */
        /*
        https://apps.bazaarvoice.com/deployments/philipsglobal/main_site/staging/en_GB/bv.js
        https://apps.bazaarvoice.com/deployments/philipsglobal/crm_campaigns/staging/en_GB/bv.js
		https://apps.bazaarvoice.com/deployments/philipsglobal/crm_campaigns/production/en_GB/bv.js
        */
        BVScript.setAttribute("type","text/javascript");
        BVScript.setAttribute("async","");
        document.getElementsByTagName("head")[0].appendChild(BVScript);
        console.log("Omni bvReviewScript");        
        
    },
    
    cookieConsentDTM : function(component,event,helper) { 
        /*
        console.log("DTM start head");
        var DTMScript = document.createElement('script');
        DTMScript.setAttribute('name','DTM');
        DTMScript.setAttribute('src','http://www.crsc.philips.com/analytics/production/satellitelib.js'); 
        DTMScript.setAttribute("type","text/javascript");
        document.getElementsByTagName("head")[0].appendChild(DTMScript);
        console.log("DTM End head");*/
        
        /*var DTMScript1 = document.createElement('script');
        DTMScript1.setAttribute("type","text/javascript");
        var inlineScript = document.createTextNode("_satellite.pageBottom();");
        DTMScript1.appendChild(inlineScript); 
        document.getElementsByTagName("body")[0].appendChild(DTMScript1);*/
        
    }
    
})