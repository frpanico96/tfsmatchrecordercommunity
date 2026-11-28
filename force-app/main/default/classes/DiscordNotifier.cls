public with sharing class DiscordNotifier {


    public static void sendNotification(String namedCred, String message){

        String webhookurl = namedCred;



        HttpRequest req = new HttpRequest();
        req.setEndpoint(webhookurl);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');

        Map<String, Object> payload = new Map<String, Object>();
        payload.put('username', 'Fighty Bot');
        payload.put('content', message);

        req.setBody(JSON.serialize(payload));


        Http h = new Http();

        try{
            HttpResponse res = h.send(req);
            System.debug(res.getStatusCode());
            System.debug(res.getBody());
            LogService.insertTrace('DISCORD_MATCH_REPORT', 'DISCORD_MATCH_REPORT', String.valueOf(res.getStatusCode()), req.getBody());
        }catch(Exception e){
            System.debug('Failed callout');
        }



    }



}