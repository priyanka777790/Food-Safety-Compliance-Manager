@isTest
private class InspectionFindingTriggerTest {

    @isTest
    static void testPriorityAssignment() {

        Inspection_Finding__c criticalFinding =
            new Inspection_Finding__c(Severity__c = 'Critical');

        Inspection_Finding__c majorFinding =
            new Inspection_Finding__c(Severity__c = 'Major');

        Inspection_Finding__c minorFinding =
            new Inspection_Finding__c(Severity__c = 'Minor');

        insert new List<Inspection_Finding__c>{
            criticalFinding, majorFinding, minorFinding
        };

        Set<Id> findingIds = new Set<Id>{
            criticalFinding.Id,
            majorFinding.Id,
            minorFinding.Id
        };

        List<Inspection_Finding__c> results = [
            SELECT Severity__c, Priority__c
            FROM Inspection_Finding__c
            WHERE Id IN :findingIds
        ];

        System.assertEquals(3, results.size());

        for (Inspection_Finding__c finding : results) {
            if (finding.Severity__c == 'Critical') {
                System.assertEquals('Critical', finding.Priority__c);
            } else if (finding.Severity__c == 'Major') {
                System.assertEquals('High', finding.Priority__c);
            } else if (finding.Severity__c == 'Minor') {
                System.assertEquals('Low', finding.Priority__c);
            }
        }
    }
}