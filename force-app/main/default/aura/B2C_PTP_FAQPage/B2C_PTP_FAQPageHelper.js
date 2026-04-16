({
    getQueryParams: function(component, event, url) {
        var qs = url.substring(url.indexOf('?') + 1);
        if (qs) {
            var params = {},
                tokens,
                re = /[?&]?([^=]+)=([^&]*)/g;
            while (tokens = re.exec(qs)) {
                params[decodeURIComponent(tokens[1])] = decodeURIComponent(tokens[2]);
            }
            
            return params;
        } else {
            return false;
        }
    },
    addJqFile: function(component, event, helper){
        var d = new Date();
        var nDate = d.getTime();
        var jqScript = document.createElement('script');
        jqScript.setAttribute('name','jqFile');
        jqScript.setAttribute('src','../resource/B2C_PTP_JQP/jquery.min.js?da12ta-' + nDate); 
        jqScript.setAttribute("type","text/javascript");
        document.getElementsByTagName("head")[0].appendChild(jqScript);
        nDate=nDate+2;
        /*
        var jqScript1 = document.createElement('script');
        jqScript1.setAttribute('name','jqFile');
        jqScript1.setAttribute('src','../resource/B2C_PTP_JQP/jquery-1.12.4.js?data-' + nDate); 
        jqScript1.setAttribute("type","text/javascript");
        document.getElementsByTagName("head")[0].appendChild(jqScript1);
        nDate=nDate+2;
        
        var jqScript2 = document.createElement('script');
        jqScript2.setAttribute('name','jqFile');
        jqScript2.setAttribute('src','../resource/B2C_PTP_JQP/jquery-ui.js?data-' + nDate); 
        jqScript2.setAttribute("type","text/javascript");
        document.getElementsByTagName("head")[0].appendChild(jqScript2);
        nDate=nDate+2;
        *//*
        var jsScript = document.createElement('script');
        jsScript.setAttribute('name','jqFile');
        jsScript.setAttribute('src','../resource/B2C_PTP_JQP/jqueryFile.js?weedata-' + nDate); 
        jsScript.setAttribute("type","text/javascript");
        document.getElementsByTagName("head")[0].appendChild(jsScript);*/
        //alert(1);
        // this.scriptsLoad(component, event, helper)
    },
    scriptsLoad:function(component, event, helper){
        jQuery(document).ready(function(){
            console.log("Helper faqQuestion JS File Ready");
            jQuery(".faqQuestion").click(function(){
                console.log("Helper faqQuestion fun");
                if(jQuery(this).parent('li').hasClass("open")){
                    jQuery(this).parent('li').removeClass('open');
                    jQuery(".faqQuestionLiSec").removeClass("open");
                    jQuery(this).siblings(".faqAns").slideUp("slow");
                }else{
                    jQuery(".faqQuestionLiSec").removeClass("open");
                    jQuery(this).parent('li').addClass('open');
                    jQuery(".faqQuestion").siblings(".faqAns").slideUp("slow");
                    jQuery(this).siblings(".faqAns").slideDown("slow");
                }
            });
            jQuery(".expand").click(function(){
                console.log("Helper expand fun");
                jQuery(".faqQuestion").parent('li').addClass('open');
                jQuery(".faqQuestion").siblings(".faqAns").slideDown("slow");
            });
            jQuery(".collapse").click(function(){
                console.log("Helper collapse fun");
                jQuery(".faqQuestion").parent('li').removeClass('open');
                jQuery(".faqQuestion").siblings(".faqAns").slideUp("slow");
            });
        });
    }
})