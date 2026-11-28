public with sharing class MatchTriggerImp extends TriggerRunner {
    public override void beforeInsert(List<SObject> records) {
        
        for(Match__c match : (List<Match__c>)records) {
            match.Uid__c = UUID.randomUUID().toString().substring(0, 8).toUpperCase();
            match.Status__c = 'New';
        }

    }


    public override void afterUpdate(List<SObject> record, Map<Id, SObject> oldMap){

        /* Can fire only with one record */
        if(record.size() > 1){
            return;
        }

        Match__c match = (Match__c) record[0];
        Match__c oldMatch  = (Match__c) (oldMap.get(match.Id));
        System.debug(match.Status__c);
        System.debug(oldMatch.Status__c);
        if(match.Status__c == 'Played' && oldMatch.Status__c != match.Status__c){
            System.enqueueJob(new MatchReporterBot(match.Id));
        }

    }

}