___INFO___

{
  "type": "MACRO",
  "id": "cvt_temp_public_id",
  "version": 1,
  "securityGroups": [],
  "displayName": "Firestore Campaign Reader",
  "description": "Get campaign data from Firestore for offline Data Manager API usage",
  "containerContexts": [
    "SERVER"
  ]
}


___TEMPLATE_PARAMETERS___

[
  {
    "type": "TEXT",
    "name": "gcpProjectId",
    "displayName": "Project ID",
    "simpleValueType": true,
    "valueValidators": [
      {
        "type": "NON_EMPTY"
      }
    ]
  },
  {
    "type": "TEXT",
    "name": "collection",
    "displayName": "Firestore collection name",
    "simpleValueType": true,
    "valueValidators": [
      {
        "type": "NON_EMPTY"
      }
    ]
  }
]


___SANDBOXED_JS_FOR_SERVER___

const log = require('logToConsole');
const Firestore = require('Firestore');
const getType = require('getType');
const getEventData = require('getEventData');
const Promise = require('Promise');
const JSON = require('JSON');
const sha256Sync = require('sha256Sync');

const projectId = data.gcpProjectId;
const collectionPath = data.collection;

// --------------------
// User extraction
// --------------------
var user = getEventData('user_data') || {};

var email_address = normaliseEmail(user.email || user.email_address || '');
var phone_number = user.phone_number || '';

// Nothing to look up
if (!email_address && !phone_number) {
  return false;
}

// --------------------
// Campaign resolution
// --------------------
return getCampaignData(email_address, phone_number);

function getCampaignData(email, phone) {
  if (email) {
    // Try email first
    return getCampaignDataFromFireStore(collectionPath, 'email', email)
      .then(function (emailResult) {

        if (emailResult) {
          log('Email match found');
          return emailResult;
        }

        log('No document found for email');

        if (phone) {
          return getCampaignDataFromFireStore(collectionPath, 'phone_number', phone)
            .then(function (phoneResult) {

              if (phoneResult) {
                log('Phone match found');
                return phoneResult;
              }

              log('No document found for phone');
              return false;
            });
        }

        return false;
      });
  }

  // No email, try phone directly
  return getCampaignDataFromFireStore(collectionPath, 'phone_number', phone)
    .then(function (phoneResult) {

      if (phoneResult) {
        log('Phone match found');
        return phoneResult;
      }

      log('No document found for phone. No email provided');
      return false;
    });
}

// --------------------
// Firestore access
// --------------------
function isAlreadyHashed(input) {
  return input && (input.toString().match('^[A-Fa-f0-9]{64}$') != null);
}

function hashData(input) {
  if (input == null || isAlreadyHashed(input)) {
    return input;
  }
  return sha256Sync(input.toString().trim().toLowerCase(), { outputEncoding: 'hex' });
}

function normaliseEmail(input) {
  if (input == null || isAlreadyHashed(input)) return input;
  var str = input.toString().trim().toLowerCase();
  var atIndex = str.indexOf('@');
  if (atIndex > 0) {
    var localPart = str.substring(0, atIndex);
    var domain = str.substring(atIndex + 1);
    if (domain === 'gmail.com' || domain === 'googlemail.com') {
      localPart = localPart.split('.').join('');
    }
    str = localPart + '@' + domain;
  }
  return str;
}

function getCampaignDataFromFireStore(collectionId, keyType, keyValue) {
  if (!keyValue) {
    return Promise.resolve(false);
  }

  var firestore = Firestore;
  if (getType(Firestore) === 'function') {
    firestore = Firestore();
  }

  var hashedKey = hashData(keyValue);
  
  log('Querying Firestore for ' + keyType + ': ' + hashedKey);

  return firestore
    .query(
      collectionId,
      [
        [keyType, '==', hashedKey]
      ],
      {
        projectId: projectId,
        limit: 1
      }
    )
    .then(function (result) {
      if (!result || !result.length) {
        return false;
      }

      return result[0].data;
    })
    .catch(function (err) {
      log('Firestore query error for ' + keyType + ': ' + JSON.stringify(err));
      return false;
    });
}


___SERVER_PERMISSIONS___

[
  {
    "instance": {
      "key": {
        "publicId": "logging",
        "versionId": "1"
      },
      "param": [
        {
          "key": "environments",
          "value": {
            "type": 1,
            "string": "debug"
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
        "publicId": "access_firestore",
        "versionId": "1"
      },
      "param": [
        {
          "key": "allowedOptions",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "projectId"
                  },
                  {
                    "type": 1,
                    "string": "path"
                  },
                  {
                    "type": 1,
                    "string": "operation"
                  },
                  {
                    "type": 1,
                    "string": "databaseId"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "*"
                  },
                  {
                    "type": 1,
                    "string": "*"
                  },
                  {
                    "type": 1,
                    "string": "read"
                  },
                  {
                    "type": 1,
                    "string": "(default)"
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
  },
  {
    "instance": {
      "key": {
        "publicId": "read_event_data",
        "versionId": "1"
      },
      "param": [
        {
          "key": "eventDataAccess",
          "value": {
            "type": 1,
            "string": "any"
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
setup: ''


___NOTES___

Created on 05/03/2026, 09:21:49


