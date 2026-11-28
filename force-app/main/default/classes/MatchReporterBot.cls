public without sharing class MatchReporterBot implements Queueable, Finalizer, Database.AllowsCallouts {

    String matchId;

    public MatchReporterBot(String matchId){
        this.matchId = matchId;
    }

    public void execute(QueueableContext context) {

        EnvVariable__mdt matchReportUrl = EnvVariable__mdt.getInstance('MatchReportChannel');

        List<Step__c> matchSteps = [
            SELECT Match__r.Player1__c,
            Match__r.Player1__r.DiscordId__c, 
            Match__r.Player2__c,
            Match__r.Player2__r.DiscordId__c, 
            Match__r.Name,
            Player__c, 
            Player__r.DiscordId__c, 
            Type__c,  
            Game__r.Name 
            FROM Step__c 
            WHERE Match__c = :matchId];

        String matchName = matchSteps[0].Match__r.Name;
        String p1Id = matchSteps[0].Match__r.Player1__r.DiscordId__c;
        String p2Id = matchSteps[0].Match__r.Player2__r.DiscordId__c; 

        String message = '**' + matchName + '**:';
        message += '<@' + p1Id + '>' + ' vs ' + '<@' + p2Id + '>\n';
        for(Step__c step : matchSteps){
            String player = String.isBlank(step.Player__c) 
                ? ''
                : step.Player__c == step.Match__r.Player1__c
                ? 'P1'
                : 'P2';
            if(String.isNotBlank(player)){
                message += '**' + player + '** ';
            }
            message += '**' + step.Type__c + '**: ' + step.Game__r.Name + '\n';
        }

        message += '\n';
        message += '**Results**:\n';

        List<MatchResult__c> matchResults = [
            SELECT Id,
            Game__r.Name, 
            P1Score__c, 
            P2Score__c, 
            DqPlayer1__c, 
            DqPlayer2__c 
            FROM MatchResult__c 
            WHERE Match__c = :matchId
            ORDER BY Set__c];
        Integer p1Win = 0;
        Integer p2Win = 0;
        for(MatchResult__c matchResult : matchResults){
            if(matchResult.P1Score__c == null && matchResult.P2Score__c == null && !matchResult.DqPlayer1__c && !matchResult.DqPlayer2__c){
                continue;
            }
            message += matchResult.Game__r.Name + ': ';
            String p1Score = matchResult.DqPlayer1__c ? 'DQ' 
            : matchResult.P1Score__c == null
            ? '0'
            : String.valueOf(matchResult.P1Score__c);
            String p2Score = matchResult.DqPlayer2__c ? 'DQ' 
            : matchResult.P2Score__c == null
            ? '0'
            : String.valueOf(matchResult.P2Score__c);

            if(matchResult.DqPlayer1__c && !matchResult.DqPlayer2__c){
                p2Score = 'W';
                p2Win++;
            }
            else if(!matchResult.DqPlayer1__c && matchResult.DqPlayer2__c){
                p1Score = 'W';
                p1Win++;
            } else if(matchResult.P1Score__c != null && matchResult.P2Score__c != null && matchResult.P1Score__c > matchResult.P2Score__c){
                p1Win++;
            } else if(matchResult.P1Score__c != null && matchResult.P2Score__c != null && matchResult.P1Score__c < matchResult.P2Score__c){
                p2Win++;
            }
            message+= p1Score + ' - ' + p2Score + '\n';
        }
        message+='\n';
        message+= '**Winner**: ';
        if(p1Win > p2Win){
            message += '<@' + p1Id + '>';
        } else if(p1Win < p2Win){
            message += '<@' + p2Id + '>';
        }
        //System.debug(message);
        DiscordNotifier.sendNotification(matchReportUrl.Value__c, message);
    }

    public void execute(FinalizerContext context) {
        if (context.getResult() == ParentJobResult.UNHANDLED_EXCEPTION) {
           // handle failure
        }
    }
}