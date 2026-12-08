trigger InspectionFindingTrigger on Inspection_Finding__c (before insert, before update) {

    for (Inspection_Finding__c finding : Trigger.new) {

        if (finding.Severity__c == 'Critical') {
            finding.Priority__c = 'Critical';

        } else if (finding.Severity__c == 'Major') {
            finding.Priority__c = 'High';

        } else if (finding.Severity__c == 'Minor') {
            finding.Priority__c = 'Low';
        }
    }
}