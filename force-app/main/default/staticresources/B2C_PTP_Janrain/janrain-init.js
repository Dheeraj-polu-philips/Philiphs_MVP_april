/*
Janrain initializations and settings for JUMP.

For more information about these settings, see the following documents:

    http://developers.janrain.com/documentation/widgets/social-sign-in-widget/social-sign-in-widget-api/settings/
    http://developers.janrain.com/documentation/widgets/user-registration-widget/capture-widget-api/settings/
    http://developers.janrain.com/documentation/widgets/social-sharing-widget/sharing-widget-js-api/settings/
*/

(function() {
    if (typeof window.janrain !== 'object') window.janrain = {};
    window.janrain.settings = {};
    window.janrain.settings.capture = {};

    janrain.settings.packages = ['login', 'capture'];

    // --- Engage Widget -------------------------------------------------------

    janrain.settings.language = 'en';
    janrain.settings.appUrl = 'https://philips.rpxnow.com';
    janrain.settings.tokenUrl = 'https://philips1.force.com/producttesterprogram/s/?language=en_US&locale=en_US';
    janrain.settings.tokenAction = 'event';
    janrain.settings.borderColor = '#ffffff';
    janrain.settings.fontFamily = 'Helvetica, Lucida Grande, Verdana, sans-serif';
    janrain.settings.width = 300;
    janrain.settings.actionText = ' ';

    // --- Capture Widget ------------------------------------------------------

    //janrain.settings.capture.appId = 'nt5dqhp6uck5mcu57snuy8uk6c';
	janrain.settings.capture.appId = 'jgehpoggnhbagolnihge';
    janrain.settings.capture.captureServer = 'https://philips.janraincapture.com';
    janrain.settings.capture.redirectUri = 'https://philips1.force.com/producttesterprogram/s/?language=en_US&locale=en_US';
    //janrain.settings.capture.clientId = 'z7f787cjvpxcb34tbzsm33gxvey5nq8a';
	janrain.settings.capture.clientId = 'sanx6arr7dydcz5krwysrb7kcgpmwqj9';
    janrain.settings.capture.flowVersion = 'HEAD';
    janrain.settings.capture.registerFlow = 'socialRegistration';
    janrain.settings.capture.setProfileCookie = true;
    janrain.settings.capture.keepProfileCookieAfterLogout = true;
    janrain.settings.capture.modalCloseHtml = '<span class="janrain-icon-16 janrain-icon-ex2"></span>';
    janrain.settings.capture.noModalBorderInlineCss = true;
    janrain.settings.capture.responseType = 'token';
    janrain.settings.capture.returnExperienceUserData = ['displayName'];
    janrain.settings.capture.hasSettings = true;

    // --- Mobile WebView ------------------------------------------------------

    //janrain.settings.capture.redirectFlow = true;
    //janrain.settings.popup = false;
    //janrain.settings.tokenAction = 'url';
    //janrain.settings.capture.registerFlow = 'socialMobileRegistration'

    // --- Federate  -----------------------------------------------------------

    janrain.settings.capture.federate = false;
    janrain.settings.capture.federateServer = '';
    janrain.settings.capture.federateXdReceiver = window.location.protocol + '//' + window.location.host + window.location.pathname.substring(0,window.location.pathname.lastIndexOf('/')) + '/xdcomm.html';
    janrain.settings.capture.federateLogoutUri = window.location.protocol + '//' + window.location.host + window.location.pathname.substring(0,window.location.pathname.lastIndexOf('/')) + '/logout.html';
    //janrain.settings.capture.federateLogoutCalllback = function() {};
    //janrain.settings.capture.federateEnableSafari = false;

    // --- Backplane -----------------------------------------------------------

    //janrain.settings.capture.backplane = true;
    //janrain.settings.capture.backplaneBusName = '';
    //janrain.settings.capture.backplaneVersion = 2;
    //janrain.settings.capture.backplaneBlock = 20;

    // --- Share widget --------------------------------------------------------

    //janrain.settings.share = {};
    //janrain.settings.packages.push('share');
    //janrain.settings.share.message = "";
    //janrain.settings.share.title = "";
    //janrain.settings.share.url = "";
    //janrain.settings.share.description = "";

    // --- Load URLs -----------------------------------------------------------

    var httpsLoadUrl = "https://rpxnow.com/load/philips";
    var httpLoadUrl = "http://widgets-cdn.rpxnow.com/load/philips";

    // var httpsShareLoadUrl = "https://rpxnow.com/js/lib/philips-eval/share_beta.js'";
    // var httpShareLoadUrl = "http://widget-cdn.rpxnow.com/js/lib/philips-eval/share_beta.js";

    // --- DO NOT EDIT BELOW THIS LINE -----------------------------------------

    function isReady() { janrain.ready = true; };
    if (document.addEventListener) {
        document.addEventListener("DOMContentLoaded", isReady, false);
    } else {
        window.attachEvent('onload', isReady);
    }

    var e = document.createElement('script');
    e.type = 'text/javascript';
    e.id = 'janrainAuthWidget';
    if (document.location.protocol === 'https:') {
        e.src = httpsLoadUrl;
    } else {
        e.src = httpLoadUrl;
    }
    var s = document.getElementsByTagName('script')[0];
    s.parentNode.insertBefore(e, s);

    // if (typeof window.janrain.settings.share === 'object') {
    //     var e = document.createElement('script');
    //     e.type = 'text/javascript';
    //     e.id = 'janrainWidgets';
    //     if (document.location.protocol === 'https:') {
    //         e.src = httpsShareLoadUrl;
    //     } else {
    //         e.src = httpShareLoadUrl;
    //     }
    //     var s = document.getElementsByTagName('script')[0];
    //     s.parentNode.insertBefore(e, s);
    // }
})();

function janrainReturnExperience() {
    var span = document.getElementById('traditionalWelcomeName');
    var name = janrain.capture.ui.getReturnExperienceData("displayName");
    if (span && name) {
        span.innerHTML = "Welcome back, " + name + "!";
    }
}

function getCookie(name) {
    var nameEQ = name + "=";
    var cookies = document.cookie.split(';');
    for(var i = 0; i < cookies.length; i++) {
        var c = cookies[i];
        while (c.charAt(0) == ' ') c = c.substring(1, c.length);
        if (c.indexOf(nameEQ) == 0) {
            return c.substring(nameEQ.length, c.length);
        }
    }
    return null;
}

function selectLang(selectElem) {
    document.cookie = 'lang=' + selectElem.options[selectElem.selectedIndex].value + '; path=/';
    window.location.reload();
}

function triggerClick(element) {
    if (document.createEvent) {
        var event = document.createEvent("HTMLEvents");
        event.initEvent('click', true, true);
        element.dispatchEvent(event);
        janrain.capture.ui.modal.close();
    } else if (document.createEventObject) {
        var event = document.createEventObject();
        element.fireEvent('onclick', event);
        janrain.capture.ui.modal.close();
    }
}

function updatePasswordRating() {
    var indicator = document.getElementById("passwordRating");
    if (indicator) {
        var rating = getPasswordRating(this);
        if (rating == 0) {
            indicator.innerHTML = "<span style='color: #666'>Empty</span>";
        } else if (rating >= 1 && rating <= 5) {
            indicator.innerHTML = "<span style='color: #A00'>Weak</span>";
        } else if (rating >= 6 && rating <= 8) {
            indicator.innerHTML = "<span style='color: #AA0'>Moderate</span>";
        } else if (rating >= 9 && rating <= 12) {
            indicator.innerHTML = "<span style='color: #0A0'>Strong</span>";
        } else if (rating >= 13) {
            indicator.innerHTML = "<span style='color: #0A0'>Very Strong</span>";
        }
    }
}

function getPasswordRating(element) {
    var value = element.value;

    var maxScore = 16; // 8 length points + 8 character class points points
    var charClasses = [/[a-z]/, /[A-Z]/, /[0-9]/, /[^a-zA-Z0-9]/]; // lowercase, uppercase, digits, other
    var rating;

    /* longer passwords are better */
    rating = Math.min(8, Math.floor(3 * (Math.log(value.length + 1))));
    /*
    1 char = 2 points
    2 chars = 3 points
    3-4 chars = 4 points
    5-6 chars = 5 points
    7-9 chars = 6 points
    10-13 chars = 7 points
    14+ chars = 8 points
    /*

    /* passwords with different character classes are better */
    var numberOfClasses = 0;
    for (var i = 0; i < charClasses.length; i++) {
        if (charClasses[i].test(value)) {
            numberOfClasses++;
        }
    }
    rating += Math.floor(Math.pow(2, numberOfClasses - 1));
    /*
    1 class = 1 point
    2 classes = 2 points
    3 classes = 4 points
    all 4 classes = 8 points
    */

    return rating;
}

function updatePhoneFields() {
    // update hidden phone fields
    var updateMainPhone = function () {
        var mainPhone = document.getElementById('capture_editProfile_mainPhone');
        var mainPhoneCountry = document.getElementById('capture_editProfile_mainPhoneCountry');
        var mainPhoneNumber = document.getElementById('capture_editProfile_mainPhoneNumber');
        mainPhone.value = mainPhoneCountry.value + '-' + mainPhoneNumber.value;
    };
    var mainPhone = document.getElementById('capture_editProfile_mainPhone');
    var mainPhoneCountry = document.getElementById('capture_editProfile_mainPhoneCountry');
    var mainPhoneNumber = document.getElementById('capture_editProfile_mainPhoneNumber');
    var splitNumbers;
    if (mainPhone && mainPhoneCountry && mainPhoneNumber) {
        mainPhoneCountry.onblur = updateMainPhone;
        mainPhoneNumber.onblur = updateMainPhone;
        if (mainPhone.value) {
            splitNumbers = mainPhone.value.split('-');
            mainPhoneCountry.value = splitNumbers[0];
            if (splitNumbers.length > 1) {
                mainPhoneNumber.value = splitNumbers[1];
            }
        }
        updateMainPhone();
    }
    var updateAltPhone = function () {
        var altPhone = document.getElementById('capture_editProfile_altPhone');
        var altPhoneCountry = document.getElementById('capture_editProfile_altPhoneCountry');
        var altPhoneNumber = document.getElementById('capture_editProfile_altPhoneNumber');
        altPhone.value = altPhoneCountry.value + "-" + altPhoneNumber.value;
    };
    var altPhone = document.getElementById('capture_editProfile_altPhone');
    var altPhoneCountry = document.getElementById('capture_editProfile_altPhoneCountry');
    var altPhoneNumber = document.getElementById('capture_editProfile_altPhoneNumber');
    if (altPhone && altPhoneCountry && altPhoneNumber) {
        altPhoneCountry.onblur = updateAltPhone;
        altPhoneNumber.onblur = updateAltPhone;
        if (altPhone.value) {
            splitNumbers = altPhone.value.split('-');
            altPhoneCountry.value = splitNumbers[0];
            if (splitNumbers.length > 1) {
                altPhoneNumber.value = splitNumbers[1];
            }
        }
        updateAltPhone();
    }
}

function updateLocale(screenname) {
    var language, country;
    var a = janrain.settings.language.split('-');
    if (a.length > 1) {
        language = a[0].toLowerCase();
        country = a[1].toUpperCase();
        var e;
        if (e = document.getElementById('capture_'+screenname+'_catalogLocaleItem')) {
            e.value = language+"_"+country+"_CONSUMER";
        }
        if (e = document.getElementById('capture_'+screenname+'_country')) {
            e.value = country;
        }
        if (e = document.getElementById('capture_'+screenname+'_preferredLanguage')) {
            e.value = language;
        }
    }
}