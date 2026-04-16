/**
@Classname :       B2C_HybrisOrderOverviewResponseHandler
@Description :     This class is written to parse the response recieved for Order Overview as JSON to apex wrapper.
@Author:           Anjali Shukla
@Last Modified:    14/09/2017
**/
public class B2C_HybrisOrderOverviewResponseHandler {
    public static void consumeObject(JSONParser parser) {
        Integer depth = 0;
        do {
            JSONToken curr = parser.getCurrentToken();
            if (curr == JSONToken.START_OBJECT || 
                curr == JSONToken.START_ARRAY) {
                depth++;
            } else if (curr == JSONToken.END_OBJECT ||
                curr == JSONToken.END_ARRAY) {
                depth--;
            }
        } while (depth > 0 && parser.nextToken() != null);
    }

    public class Sorts {
        public String code {get;set;} 
        public Boolean selected {get;set;} 

        public Sorts(JSONParser parser) {
            while (parser.nextToken() != JSONToken.END_OBJECT) {
                if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
                    String text = parser.getText();
                    if (parser.nextToken() != JSONToken.VALUE_NULL) {
                        if (text == 'code') {
                            code = parser.getText();
                        } else if (text == 'selected') {
                            selected = parser.getBooleanValue();
                        } else {
                            System.debug(LoggingLevel.WARN, 'Sorts consuming unrecognized property: '+text);
                            consumeObject(parser);
                        }
                    }
                }
            }
        }
    }
    
    public class Orders {
        public String code {get;set;} 
        public String guid {get;set;} 
        public String placed {get;set;} 
        public String status {get;set;} 
        public String statusDisplay {get;set;} 
        public Total total {get;set;} 
        public String store {get;set;} 
        public String site {get;set;} 
        public Orders(JSONParser parser) {
            while (parser.nextToken() != JSONToken.END_OBJECT) {
                if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
                    String text = parser.getText();
                    if (parser.nextToken() != JSONToken.VALUE_NULL) {
                        if (text == 'code') {
                            code = parser.getText();
                        } else if (text == 'guid') {
                            guid = parser.getText();
                        } else if (text == 'placed') {
                            placed = parser.getText();
                        } else if (text == 'status') {
                            status = parser.getText();
                        } else if (text == 'statusDisplay') {
                            statusDisplay = parser.getText();
                        } else if (text == 'total') {
                            total = new Total(parser);
                        } else if (text == 'store') {
                            store = parser.getText();
                        } else if (text == 'site') {
                            site = parser.getText();
                        }
                        else {
                            System.debug(LoggingLevel.WARN, 'Orders consuming unrecognized property: '+text);
                            consumeObject(parser);
                        }
                    }
                }
            }
        }
    }
    
    public class Pagination {
        public Integer currentPage {get;set;} 
        public Integer pageSize {get;set;} 
        public String sort_Z {get;set;} // in json: sort
        public Integer totalPages {get;set;} 
        public Integer totalResults {get;set;} 

        public Pagination(JSONParser parser) {
            while (parser.nextToken() != JSONToken.END_OBJECT) {
                if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
                    String text = parser.getText();
                    if (parser.nextToken() != JSONToken.VALUE_NULL) {
                        if (text == 'currentPage') {
                            currentPage = parser.getIntegerValue();
                        } else if (text == 'pageSize') {
                            pageSize = parser.getIntegerValue();
                        } else if (text == 'sort') {
                            sort_Z = parser.getText();
                        } else if (text == 'totalPages') {
                            totalPages = parser.getIntegerValue();
                        } else if (text == 'totalResults') {
                            totalResults = parser.getIntegerValue();
                        } else {
                            System.debug(LoggingLevel.WARN, 'Pagination consuming unrecognized property: '+text);
                            consumeObject(parser);
                        }
                    }
                }
            }
        }
    }
    
    public class B2C_HybrisOrderOverviewResponse {
        public List<Orders> orders {get;set;} 
        public Pagination pagination {get;set;} 
        public List<Sorts> sorts {get;set;} 

        public B2C_HybrisOrderOverviewResponse(JSONParser parser) {
            while (parser.nextToken() != JSONToken.END_OBJECT) {
                if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
                    String text = parser.getText();
                    if (parser.nextToken() != JSONToken.VALUE_NULL) {
                        if (text == 'orders') {
                            orders = new List<Orders>();
                            while (parser.nextToken() != JSONToken.END_ARRAY) {
                                orders.add(new Orders(parser));
                            }
                        } else if (text == 'pagination') {
                            pagination = new Pagination(parser);
                        } else if (text == 'sorts') {
                            sorts = new List<Sorts>();
                            while (parser.nextToken() != JSONToken.END_ARRAY) {
                                sorts.add(new Sorts(parser));
                            }
                        } else {
                            System.debug(LoggingLevel.WARN, 'B2C_HybrisOrderOverviewResponse consuming unrecognized property: '+text);
                            consumeObject(parser);
                        }
                    }
                }
            }
        }
    }
    
    public class Total {
        public String currencyIso {get;set;} 
        public String formattedValue {get;set;} 
        public String priceType {get;set;} 
        public Double value {get;set;} 

        public Total(JSONParser parser) {
            while (parser.nextToken() != JSONToken.END_OBJECT) {
                if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
                    String text = parser.getText();
                    if (parser.nextToken() != JSONToken.VALUE_NULL) {
                        if (text == 'currencyIso') {
                            currencyIso = parser.getText();
                        } else if (text == 'formattedValue') {
                            formattedValue = parser.getText();
                        } else if (text == 'priceType') {
                            priceType = parser.getText();
                        } else if (text == 'value') {
                            value = parser.getDoubleValue();
                        } else {
                            System.debug(LoggingLevel.WARN, 'Total consuming unrecognized property: '+text);
                            consumeObject(parser);
                        }
                    }
                }
            }
        }
    }
    
    public class Total_Z {
        public String currencyIso {get;set;} 
        public String formattedValue {get;set;} 
        public String priceType {get;set;} 
        public Integer value {get;set;} 

        public Total_Z(JSONParser parser) {
            while (parser.nextToken() != JSONToken.END_OBJECT) {
                if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
                    String text = parser.getText();
                    if (parser.nextToken() != JSONToken.VALUE_NULL) {
                        if (text == 'currencyIso') {
                            currencyIso = parser.getText();
                        } else if (text == 'formattedValue') {
                            formattedValue = parser.getText();
                        } else if (text == 'priceType') {
                            priceType = parser.getText();
                        } else if (text == 'value') {
                            value = parser.getIntegerValue();
                        } else {
                            System.debug(LoggingLevel.WARN, 'Total_Z consuming unrecognized property: '+text);
                            consumeObject(parser);
                        }
                    }
                }
            }
        }
    }
    
    
    public static B2C_HybrisOrderOverviewResponse parse(String json) {
        return new B2C_HybrisOrderOverviewResponse(System.JSON.createParser(json));
    }
}