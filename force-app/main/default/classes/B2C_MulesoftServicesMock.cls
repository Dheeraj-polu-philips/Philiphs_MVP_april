/**
@Classname :       B2C_MulesoftServicesMock 
@Description :     This mock class to create fake response
@Author:           Anup Kulkarni
@Last Modified:    10/01/2022
**/

global class B2C_MulesoftServicesMock implements HttpCalloutMock {  
    
    Boolean  isMockResponseSuccessful;  // set by constructor, used to vary the mockresponse

    public B2C_MulesoftServicesMock(Boolean isMockResponseSuccessful) {
        this.isMockResponseSuccessful  = isMockResponseSuccessful;
    }
    
    global HTTPResponse respond(HTTPRequest req) {
        
        HttpResponse res = new HttpResponse();
        
        if (this.isMockResponseSuccessful) {
            if (req.getEndpoint().contains('/oauth2/v2.0/token')) {
                res = new HTTPResponse();
                res.setHeader('Content-Length', 'application/json');
                String json = '{'+
                 '    \"access_token\": \"Test123\",'+
                 '    \"token_type\": \"Test\" '+
                 '}';
                res.setBody(json);
                res.setStatusCode(200);               
            }  
            else if(req.getEndpoint().contains('allorders?lang=en_US&pageSize')){
                res = new HTTPResponse();
                res.setHeader('Content-Length', 'application/json');
                String json = '{'+
    '    \"orders\": ['+
    '        {'+
    '            \"code\": \"14000204686\",'+
    '            \"guid\": \"5768a35f-6a42-40e5-8cbb-ed784a3d1827\",'+
    '            \"placed\": \"2017-04-22T11:07:50+0000\",'+
    '            \"status\": \"CREATED\",'+
    '            \"statusDisplay\": \"created\",'+
    '            \"total\": {'+
    '                \"currencyIso\": \"USD\",'+
    '                \"formattedValue\": \"$141.43\",'+
    '                \"priceType\": \"BUY\",'+
    '                \"value\": 141.43'+
    '            }'+
    '        },'+
    '        {'+
    '            \"code\": \"14000204687\",'+
    '            \"guid\": \"b1b743e6-0e98-4b62-9791-8694e5d2cb89\",'+
    '            \"placed\": \"2017-04-22T11:07:50+0000\",'+
    '            \"statusDisplay\": \"processing\",'+
    '            \"total\": {'+
    '                \"currencyIso\": \"USD\",'+
    '                \"formattedValue\": \"$123.00\",'+
    '                \"priceType\": \"BUY\",'+
    '                \"value\": 123'+
    '            }'+
    '        },'+
    '        {'+
    '            \"code\": \"14000204690\",'+
    '            \"guid\": \"9b268c50-7f30-4fad-987c-9507583d4cb4\",'+
    '            \"placed\": \"2017-04-22T11:14:41+0000\",'+
    '            \"status\": \"PAYMENT_AMOUNT_RESERVED\",'+
    '            \"statusDisplay\": \"processing\",'+
    '            \"total\": {'+
    '                \"currencyIso\": \"USD\",'+
    '                \"formattedValue\": \"$218.01\",'+
    '                \"priceType\": \"BUY\",'+
    '                \"value\": 218.01'+
    '            }'+
    '        },'+
    '        {'+
    '            \"code\": \"14000206999\",'+
    '            \"guid\": \"7ef95b4a-c486-4e57-8383-4e1091acd8a7\",'+
    '            \"placed\": \"2017-05-05T11:12:07+0000\",'+
    '            \"status\": \"CREATED\",'+
    '            \"statusDisplay\": \"created\",'+
    '            \"total\": {'+
    '                \"currencyIso\": \"USD\",'+
    '                \"formattedValue\": \"$202.07\",'+
    '                \"priceType\": \"BUY\",'+
    '                \"value\": 202.07'+
    '            }'+
    '        },'+
    '        {'+
    '            \"code\": \"14000207000\",'+
    '            \"guid\": \"1a4aaae2-760f-4639-9fcc-6180b8d8e833\",'+
    '            \"placed\": \"2017-05-05T11:12:07+0000\",'+
    '            \"statusDisplay\": \"processing\",'+
    '            \"total\": {'+
    '                \"currencyIso\": \"USD\",'+
    '                \"formattedValue\": \"$189.99\",'+
    '                \"priceType\": \"BUY\",'+
    '                \"value\": 189.99'+
    '            }'+
    '        }'+
    '    ],'+
    '    \"pagination\": {'+
    '        \"currentPage\": 0,'+
    '        \"pageSize\": 5,'+
    '        \"sort\": \"byOrderNumber\",'+
    '        \"totalPages\": 6,'+
    '        \"totalResults\": 29'+
    '    },'+
    '    \"sorts\": ['+
    '        {'+
    '            \"code\": \"byDate\",'+
    '            \"selected\": false'+
    '        },'+
    '        {'+
    '            \"code\": \"byOrderNumber\",'+
    '            \"selected\": true'+
    '        }'+
    '    ]'+
    '}';
                res.setBody(json);
                res.setStatusCode(200); 
            } 
            
            else{
                res = new HTTPResponse();
                res.setHeader('Content-Length', 'application/json');
                String json = '{'+
    '    \"type\": \"orderWsDTO\",'+
    '    \"appliedOrderPromotions\": ['+
    '        {'+
    '            \"description\": \"You spent over Â£5.00 to qualify for free shipping\",'+
    '            \"promotion\": {'+
    '                \"code\": \"free shipping 01\",'+
    '                \"enabled\": true'+
    '            }'+
    '        },'+
    '        {'+
    '            \"description\": \"You spent over Â£5.00 to qualify for free shipping\",'+
    '            \"promotion\": {'+
    '                \"code\": \"free shipping 01\",'+
    '                \"enabled\": true'+
    '            }'+
    '        }'+
    '    ],'+
    '    \"appliedProductPromotions\": ['+
    '        {'+
    '            \"consumedEntries\": ['+
    '                {'+
    '                    \"adjustedUnitPrice\": 200,'+
    '                    \"orderEntryNumber\": 0,'+
    '                    \"quantity\": 1'+
    '                }'+
    '            ],'+
    '            \"description\": \"Fixed price of Â£200.00 - You have saved Â£120.00\",'+
    '            \"promotion\": {'+
    '                \"code\": \"RVE - XC item promotuion\",'+
    '                \"enabled\": true'+
    '            }'+
    '        }'+
    '    ],'+
    '    \"calculated\": true,'+
    '    \"code\": \"14000004926\",'+
    '    \"deliveryAddress\": {'+
    '        \"country\": {'+
    '            \"isocode\": \"GB\"'+
    '        },'+
    '        \"firstName\": \"Test\",'+
    '        \"houseNumber\": \"Stree\",'+
    '        \"id\": \"8804679286807\",'+
    '        \"lastName\": \"Tester\",'+
    '        \"line1\": \"Stree,Street 123\",'+
    '        \"phone1\": \"+441122334455\",'+
    '        \"postalCode\": \"1234\",'+
    '        \"town\": \"Eindhoven\"'+
    '    },'+
    '    \"deliveryCost\": {'+
    '        \"currencyIso\": \"GBP\",'+
    '        \"formattedValue\": \"Â£7.99\",'+
    '        \"priceType\": \"BUY\",'+
    '        \"value\": 7.99'+
    '    },'+
    '    \"deliveryItemsQuantity\": 4,'+
    '    \"deliveryMode\": {'+
    '        \"code\": \"standard-gross\",'+
    '        \"deliveryCost\": {'+
    '            \"currencyIso\": \"GBP\",'+
    '            \"formattedValue\": \"Â£7.99\",'+
    '            \"priceType\": \"BUY\",'+
    '            \"value\": 7.99'+
    '        },'+
    '        \"description\": \"3-5 business days\",'+
    '        \"name\": \"Standard Delivery Mode\"'+
    '    },'+
    '    \"deliveryOrderGroups\": ['+
    '        {'+
    '            \"entries\": ['+
    '                {'+
    '                    \"entryNumber\": 0,'+
    '                    \"product\": {'+
    '                        \"availableForPickup\": false,'+
    '                        \"code\": \"CRP102/01\",'+
    '                        \"purchasable\": true,'+
    '                        \"stock\": {},'+
    '                        \"url\": \"/c/CRP102-01/p/CRP102_01\"'+
    '                    },'+
    '                    \"quantity\": 3,'+
    '                    \"totalPrice\": {'+
    '                        \"currencyIso\": \"GBP\",'+
    '                        \"value\": 225'+
    '                    }'+
    '                },'+
    '                {'+
    '                    \"entryNumber\": 1,'+
    '                    \"product\": {'+
    '                        \"availableForPickup\": false,'+
    '                        \"code\": \"S7530/50\",'+
    '                        \"name\": \"S7530/50\",'+
    '                        \"purchasable\": true,'+
    '                        \"stock\": {},'+
    '                        \"url\": \"/c/S7530-50/p/S7530_50\"'+
    '                    },'+
    '                    \"quantity\": 1,'+
    '                    \"totalPrice\": {'+
    '                        \"currencyIso\": \"GBP\",'+
    '                        \"value\": 320'+
    '                    }'+
    '                }'+
    '            ],'+
    '            \"totalPriceWithTax\": {'+
    '                \"currencyIso\": \"GBP\",'+
    '                \"formattedValue\": \"Â£635.83\",'+
    '                \"priceType\": \"BUY\",'+
    '                \"value\": 635.83'+
    '            }'+
    '        }'+
    '    ],'+
    '    \"entries\": ['+
    '        {'+
    '            \"entryNumber\": 0,'+
    '            \"product\": {'+
    '                \"availableForPickup\": false,'+
    '                \"code\": \"CRP102/01\",'+
    '                \"purchasable\": true,'+
    '                \"stock\": {},'+
    '                \"url\": \"/c/CRP102-01/p/CRP102_01\"'+
    '            },'+
    '            \"quantity\": 3,'+
    '            \"totalPrice\": {'+
    '                \"currencyIso\": \"GBP\",'+
    '                \"value\": 225'+
    '            }'+
    '        },'+
    '        {'+
    '            \"entryNumber\": 1,'+
    '            \"product\": {'+
    '                \"availableForPickup\": false,'+
    '                \"code\": \"S7530/50\",'+
    '                \"name\": \"S7530/50\",'+
    '                \"purchasable\": true,'+
    '                \"stock\": {},'+
    '                \"url\": \"/c/S7530-50/p/S7530_50\"'+
    '            },'+
    '            \"quantity\": 1,'+
    '            \"totalPrice\": {'+
    '                \"currencyIso\": \"GBP\",'+
    '                \"value\": 320'+
    '            }'+
    '        }'+
    '    ],'+
    '    \"guid\": \"b29a33cc-26c7-4efe-8637-a99c87c835f3\",'+
    '    \"net\": false,'+
    '    \"orderDiscounts\": {'+
    '        \"currencyIso\": \"GBP\",'+
    '        \"formattedValue\": \"Â£7.99\",'+
    '        \"priceType\": \"BUY\",'+
    '        \"value\": 7.99'+
    '    },'+
    '    \"paymentInfo\": {'+
    '        \"billingAddress\": {'+
    '            \"country\": {'+
    '                \"isocode\": \"GB\"'+
    '            },'+
    '            \"firstName\": \"Test\",'+
    '            \"houseNumber\": \"Stree\",'+
    '            \"id\": \"8804679352343\",'+
    '            \"lastName\": \"Tester\",'+
    '            \"line1\": \"Stree,Street 123\",'+
    '            \"phone1\": \"+441122334455\",'+
    '            \"postalCode\": \"1234\",'+
    '            \"town\": \"Eindhoven\"'+
    '        },'+
    '        \"defaultPayment\": false,'+
    '        \"saved\": false'+
    '    },'+
    '    \"pickupItemsQuantity\": 0,'+
    '    \"productDiscounts\": {'+
    '        \"currencyIso\": \"GBP\",'+
    '        \"formattedValue\": \"Â£0.00\",'+
    '        \"priceType\": \"BUY\",'+
    '        \"value\": 0'+
    '    },'+
    '    \"site\": \"UK_Pub\",'+
    '    \"store\": \"UK_Pub\",'+
    '    \"subTotal\": {'+
    '        \"currencyIso\": \"GBP\",'+
    '        \"formattedValue\": \"Â£545.00\",'+
    '        \"priceType\": \"BUY\",'+
    '        \"value\": 545'+
    '    },'+
    '    \"totalDiscounts\": {'+
    '        \"currencyIso\": \"GBP\",'+
    '        \"formattedValue\": \"Â£7.99\",'+
    '        \"priceType\": \"BUY\",'+
    '        \"value\": 7.99'+
    '    },'+
    '    \"totalItems\": 2,'+
    '    \"totalPrice\": {'+
    '        \"currencyIso\": \"GBP\",'+
    '        \"formattedValue\": \"Â£545.00\",'+
    '        \"priceType\": \"BUY\",'+
    '        \"value\": 545'+
    '    },'+
    '    \"totalPriceWithTax\": {'+
    '        \"currencyIso\": \"GBP\",'+
    '        \"formattedValue\": \"Â£545.00\",'+
    '        \"priceType\": \"BUY\",'+
    '        \"value\": 545'+
    '    },'+
    '    \"totalTax\": {'+
    '        \"currencyIso\": \"GBP\",'+
    '        \"formattedValue\": \"Â£90.83\",'+
    '        \"priceType\": \"BUY\",'+
    '        \"value\": 90.83'+
    '    },'+
    '    \"user\": {'+
    '        \"name\": \"Guest\",'+
    '        \"uid\": \"d4876932-2cd3-46da-a264-81fd3cbf6b9a|roel.verheijen@philips.com\"'+
    '    },'+
    '    \"consignments\": ['+
    '        {'+
    '            \"code\": \"14000004926\",'+
    '            \"entries\": ['+
    '                {'+
    '                    \"orderEntry\": {'+
    '                        \"entryNumber\": 0,'+
    '                        \"product\": {'+
    '                            \"availableForPickup\": false,'+
    '                            \"code\": \"CRP102/01\",'+
    '                            \"purchasable\": true,'+
    '                            \"stock\": {},'+
    '                            \"url\": \"/c/CRP102-01/p/CRP102_01\"'+
    '                        },'+
    '                        \"quantity\": 3,'+
    '                        \"totalPrice\": {'+
    '                            \"currencyIso\": \"GBP\",'+
    '                            \"value\": 225'+
    '                        }'+
    '                    },'+
    '                    \"quantity\": 3,'+
    '                    \"shippedQuantity\": 2'+
    '                }'+
    '            ],'+
    '            \"shippingAddress\": {'+
    '                \"country\": {'+
    '                    \"isocode\": \"GB\"'+
    '                },'+
    '                \"firstName\": \"Test\",'+
    '                \"houseNumber\": \"Stree\",'+
    '                \"id\": \"8804679286807\",'+
    '                \"lastName\": \"Tester\",'+
    '                \"line1\": \"Stree,Street 123\",'+
    '                \"phone1\": \"+441122334455\",'+
    '                \"postalCode\": \"1234\",'+
    '                \"town\": \"Eindhoven\"'+
    '            },'+
    '            \"status\": \"SHIPPED\",'+
    '            \"statusDate\": \"2015-08-17T00:00:00+0000\",'+
    '            \"trackingID\": \"4455663322\"'+
    '        }'+
    '    ],'+
    '    \"created\": \"2017-09-08T08:46:09+0000\",'+
    '    \"guestCustomer\": true,'+
    '    \"status\": \"CREATED\",'+
    '    \"statusDisplay\": \"created\",'+
    '    \"unconsignedEntries\": ['+
    '        {'+
    '            \"entryNumber\": 1,'+
    '            \"product\": {'+
    '                \"availableForPickup\": false,'+
    '                \"code\": \"S7530/50\",'+
    '                \"name\": \"S7530/50\",'+
    '                \"purchasable\": true,'+
    '                \"stock\": {},'+
    '                \"url\": \"/c/S7530-50/p/S7530_50\"'+
    '            },'+
    '            \"quantity\": 1,'+
    '            \"totalPrice\": {'+
    '                \"currencyIso\": \"GBP\",'+
    '                \"value\": 320'+
    '            }'+
    '        }'+
    '    ]'+
    '}';
             res.setBody(json);
             res.setStatusCode(200); 
            }
      }
      
      else{
          res.setStatusCode(400);
          res.setStatus('Bad request');     
      }
        return res;
    }
}