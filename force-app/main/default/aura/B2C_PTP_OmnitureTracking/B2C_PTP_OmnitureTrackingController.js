({
    handleOmnitureCreation : function(component, event, helper) {
        //var fileref = document.createElement('script');
        //fileref.setAttribute('src','../resource/1540890925000/usabilla');
        //fileref.setAttribute("type","text/javascript");
        //document.getElementsByTagName("head")[0].appendChild(fileref); 
        
        helper.OmnitureCreation (component, event);//Fetch Omniture resource path
        console.log('hey 9');
        
        helper.bvReviewScript (component, event);
        // helper.cookieConsentDTM (component, event);
    },
    
    handleRerender : function(component, event, helper) {
        
        helper.cookieConsentDTM (component, event);
    },
    handleOmnitureTagging : function(component, event, helper) {
        var PageName = event.getParam("pageName");
        console.log('PageName130=='+PageName);
        //helper.FBPixel(component, event); //Instal FB Pixel
        console.log('13 omni '+ document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"]);
        //console.log('13 omni '+ document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].getAttribute('content'));
        console.log('13 omni '+ document.getElementsByName('PHILIPS.METRICS.PAGENAME')[0].getAttribute('content'));
        // document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
        document.querySelector("[name='PHILIPS.METRICS.PAGENAME']").remove(); 
        var OmintureMetaPageName = document.createElement('meta');  
        OmintureMetaPageName.name ="PHILIPS.METRICS.PAGENAME" ;
        OmintureMetaPageName.content = PageName;
        document.getElementsByTagName('head')[0].appendChild(OmintureMetaPageName);
        
        ////////////////////
        /*
        console.log('PageName130=='+PageName);
        philips.analytics.trackAjax({
         pagename:PageName
        });
         console.log('PageName130=='+PageName);
    },
    handleOmnitureTaggingTest : function(component, event, helper) {
        var PageName = event.getParam("pageName");
        document.getElementsByTagName('meta')["PHILIPS.METRICS.PAGENAME"].content = PageName;
		*/
        ///////////////////////
        /*console.log('PageName130=='+PageName);
        philips.analytics.trackAjax({
         pagename:PageName
        });
         console.log('PageName130=='+PageName);*/
        // changed for GTM
        window.eddlEvents = window.eddlEvents || [];
        window.eddlEvents.push({
            trigger: 'adobe.analytics.track.ajax',
            payload: {
                pagename:PageName
            }
            
        });
    }
})