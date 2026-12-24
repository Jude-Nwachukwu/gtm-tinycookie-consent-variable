___TERMS_OF_SERVICE___

By creating or modifying this file you agree to Google Tag Manager's Community
Template Gallery Developer Terms of Service available at
https://developers.google.com/tag-manager/gallery-tos (or such other URL as
Google may provide), as modified from time to time.


___INFO___

{
  "type": "MACRO",
  "id": "cvt_temp_public_id",
  "version": 1,
  "securityGroups": [],
  "displayName": "DD TinyCookie CMP Consent State (Unofficial)",
  "categories": [
    "TAG_MANAGEMENT"
  ],
  "description": "A Google Tag Manager variable that helps you retrieve and use visitors’ TinyCookie consent preferences, making it easier to control tracking and marketing tags based on their consent choices.",
  "containerContexts": [
    "WEB"
  ]
}


___TEMPLATE_PARAMETERS___

[
  {
    "type": "SELECT",
    "name": "tcConsentStateCheckType",
    "displayName": "Select Consent State Check Type",
    "macrosInSelect": false,
    "selectItems": [
      {
        "value": "tcAllConsentState",
        "displayValue": "All Consent State Check"
      },
      {
        "value": "tcSpecificConsentState",
        "displayValue": "Specific Consent State"
      }
    ],
    "simpleValueType": true,
    "help": "Select the type of consent state check you want to perform—either a specific consent category or all consent categories."
  },
  {
    "type": "RADIO",
    "name": "tcConsentCategoryCheck",
    "displayName": "Select Consent Category",
    "radioItems": [
      {
        "value": "tcAnalytics",
        "displayValue": "Analytics"
      },
      {
        "value": "tcRequired",
        "displayValue": "Required Cookies"
      },
      {
        "value": "tcMarketing",
        "displayValue": "Marketing"
      },
      {
        "value": "tcFunctional",
        "displayValue": "Functional Cookies"
      }
    ],
    "simpleValueType": true,
    "enablingConditions": [
      {
        "paramName": "tcConsentStateCheckType",
        "paramValue": "tcSpecificConsentState",
        "type": "EQUALS"
      }
    ]
  },
  {
    "type": "CHECKBOX",
    "name": "tcEnableOptionalConfig",
    "checkboxText": "Enable Optional Output Transformation",
    "simpleValueType": true
  },
  {
    "type": "GROUP",
    "name": "tcOptionalConfig",
    "displayName": "TinyCookie Consent State Value Transformation",
    "groupStyle": "ZIPPY_CLOSED",
    "subParams": [
      {
        "type": "SELECT",
        "name": "tcGranted",
        "displayName": "Transform \"Granted\"",
        "macrosInSelect": false,
        "selectItems": [
          {
            "value": "tcGrantedAccept",
            "displayValue": "accept"
          },
          {
            "value": "tcGrantedtTrue",
            "displayValue": "true"
          }
        ],
        "simpleValueType": true
      },
      {
        "type": "SELECT",
        "name": "tcDenied",
        "displayName": "Transform \"Denied\"",
        "macrosInSelect": false,
        "selectItems": [
          {
            "value": "tcDeniedDeny",
            "displayValue": "deny"
          },
          {
            "value": "tcDeniedFalse",
            "displayValue": "false"
          }
        ],
        "simpleValueType": true
      },
      {
        "type": "CHECKBOX",
        "name": "tcUndefined",
        "checkboxText": "Also transform \"undefined\" to \"denied\"",
        "simpleValueType": true
      }
    ],
    "enablingConditions": [
      {
        "paramName": "tcEnableOptionalConfig",
        "paramValue": true,
        "type": "EQUALS"
      }
    ]
  }
]


___SANDBOXED_JS_FOR_WEB_TEMPLATE___

const getCookieValues = require('getCookieValues');
const copyFromWindow = require('copyFromWindow');

// --------------------------------------------------
// 1. READ THE TINYCOOKIE CONSENT COOKIE FIRST
// --------------------------------------------------

const cookieValues = getCookieValues('tinycookie_acc');

// --------------------------------------------------
// 2. DEFINE CONSENT CATEGORY TOKENS
// --------------------------------------------------

const consentCategories = {
  tcRequired: {
    name: 'Required',
    token: 'req'
  },
  tcFunctional: {
    name: 'Functional',
    token: 'func'
  },
  tcAnalytics: {
    name: 'Analytics',
    token: 'anal'
  },
  tcMarketing: {
    name: 'Marketing',
    token: 'mark'
  }
};

// --------------------------------------------------
// 3. CHECK WHETHER THE CONSENT COOKIE EXISTS
// --------------------------------------------------

const hasConsentCookie =
  cookieValues &&
  cookieValues.length > 0;

// --------------------------------------------------
// 4. IF THE COOKIE IS ABSENT, CHECK TINYCOOKIE
// --------------------------------------------------

let tinyCookieAvailable = false;

if (!hasConsentCookie) {
  const tinyCookie = copyFromWindow('TinyCookie');

  tinyCookieAvailable =
    tinyCookie !== undefined &&
    tinyCookie !== null;
}

// --------------------------------------------------
// 5. DETERMINE THE CONSENT STATE
// --------------------------------------------------

const getConsentState = function(category) {

  // Validate the requested category.
  if (!consentCategories[category]) {
    return undefined;
  }

  // If the consent cookie exists, use its tokens.
  if (hasConsentCookie) {

    let isGranted = false;

    cookieValues.forEach(function(cookieValue) {

      if (typeof cookieValue !== 'string') {
        return;
      }

      const tokens = cookieValue.split(',');

      if (tokens.indexOf(consentCategories[category].token) !== -1) {
        isGranted = true;
      }

    });

    return isGranted ? 'granted' : 'denied';
  }

  // If the cookie is absent but TinyCookie exists:
  // Required = granted
  // Optional categories = denied.

  if (tinyCookieAvailable) {
    return category === 'tcRequired' ? 'granted' : 'denied';
  }

  // Neither the cookie nor TinyCookie exists.
  return undefined;
};

// --------------------------------------------------
// 6. APPLY OPTIONAL OUTPUT TRANSFORMATIONS
// --------------------------------------------------

const transformConsentState = function(state) {

  // Transform undefined only when optional configuration
  // and the undefined transformation are both enabled.

  if (state === undefined) {
    if (data.tcEnableOptionalConfig && data.tcUndefined) {
      return 'denied';
    }

    return undefined;
  }

  // Keep the original consent states if transformations
  // are disabled.

  if (!data.tcEnableOptionalConfig) {
    return state;
  }

  // Transform granted.
  if (state === 'granted') {
    return data.tcGranted === 'tcGrantedtTrue' ? true : 'accept';
  }

  // Transform denied.
  if (state === 'denied') {
    return data.tcDenied === 'tcDeniedFalse' ? false : 'deny';
  }

  return state;
};

// --------------------------------------------------
// 7. RETURN ALL CONSENT STATES
// --------------------------------------------------

if (data.tcConsentStateCheckType === 'tcAllConsentState') {

  return {
    Required: transformConsentState(getConsentState('tcRequired')),
    Marketing: transformConsentState(getConsentState('tcMarketing')),
    Functional: transformConsentState(getConsentState('tcFunctional')),
    Analytics: transformConsentState(getConsentState('tcAnalytics'))
  };

}

// --------------------------------------------------
// 8. RETURN A SPECIFIC CONSENT STATE
// --------------------------------------------------

if (data.tcConsentStateCheckType === 'tcSpecificConsentState') {

  return transformConsentState(
    getConsentState(data.tcConsentCategoryCheck)
  );

}

// Invalid configuration.
return undefined;


___WEB_PERMISSIONS___

[
  {
    "instance": {
      "key": {
        "publicId": "get_cookies",
        "versionId": "1"
      },
      "param": [
        {
          "key": "cookieAccess",
          "value": {
            "type": 1,
            "string": "specific"
          }
        },
        {
          "key": "cookieNames",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 1,
                "string": "tinycookie_acc"
              }
            ]
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "access_globals",
        "versionId": "1"
      },
      "param": [
        {
          "key": "keys",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "key"
                  },
                  {
                    "type": 1,
                    "string": "read"
                  },
                  {
                    "type": 1,
                    "string": "write"
                  },
                  {
                    "type": 1,
                    "string": "execute"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "tinycookie"
                  },
                  {
                    "type": 8,
                    "boolean": true
                  },
                  {
                    "type": 8,
                    "boolean": false
                  },
                  {
                    "type": 8,
                    "boolean": false
                  }
                ]
              },
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "key"
                  },
                  {
                    "type": 1,
                    "string": "read"
                  },
                  {
                    "type": 1,
                    "string": "write"
                  },
                  {
                    "type": 1,
                    "string": "execute"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "TinyCookie"
                  },
                  {
                    "type": 8,
                    "boolean": true
                  },
                  {
                    "type": 8,
                    "boolean": false
                  },
                  {
                    "type": 8,
                    "boolean": false
                  }
                ]
              }
            ]
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  }
]


___TESTS___

scenarios: []


___NOTES___

Created on 5/20/2025, 9:51:11 AM


