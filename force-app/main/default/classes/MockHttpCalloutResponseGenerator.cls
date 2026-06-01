/**
 * @description       : Mock Response Generator for HTTP callouts used for apex retry framework
 * @author            : Vishal Nayak
 * @group             : 
 * @last modified on  : 05-07-2021
 * @last modified by  : 
 * Modifications Log 
 * Ver  Date            Author              Modification
 * 1.0  19-MAR-2021     Vishal Nayak        Initial Version
**/

public class MockHttpCalloutResponseGenerator implements HttpCalloutMock {

    // Implement this interface method
    public HTTPResponse respond(HTTPRequest req) {
        HttpResponse response = new HttpResponse();
        if(req.getEndpoint().equals('https://th-apex-http-callout.herokuapp.com/animals') && req.getMethod().equals('GET')) {
            response.setHeader('Content-Type', 'application/json');
            response.setBody('{"animals":["majestic badger","fluffy bunny","scary bear","chicken"]}');
            response.setStatusCode(200);
        }else if(req.getEndpoint().equals('https://th-apex-http-callout.herokuapp.com/animals') && req.getMethod().equals('POST')) {
            response.setHeader('Content-Type', 'application/json');
            response.setBody('{"animals":["majestic badger","fluffy bunny","scary bear","chicken","mighty moose"]}');
            response.setStatusCode(200);
        }else if(req.getEndpoint().equals('https://th-apex-http-callout.herokuapp.com/animals123') && req.getMethod().equals('POST')) {
            response.setHeader('Content-Type', 'application/json');
            response.setBody('<!DOCTYPE html><html><head><title></title><link rel="stylesheet" href="/stylesheets/style.css"></head><body><h1>Not Found</h1><h2></h2><pre></pre></body></html>');
            response.setStatusCode(404);
        }else if(req.getEndpoint().equals('https://th-apex-http-callout.herokuapp.com/animals123') && req.getMethod().equals('GET')) {
            response.setHeader('Content-Type', 'application/json');
            response.setBody('<!DOCTYPE html><html><head><title></title><link rel="stylesheet" href="/stylesheets/style.css"></head><body><h1>Not Found</h1><h2></h2><pre></pre></body></html>');
            response.setStatusCode(404);
        }
        return response;
    }
}