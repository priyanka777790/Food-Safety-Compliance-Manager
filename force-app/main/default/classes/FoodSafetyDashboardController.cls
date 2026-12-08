public with sharing class FoodSafetyDashboardController {

    @AuraEnabled(cacheable=true)
    public static Map<String, Integer> getDashboardStats() {

        Map<String, Integer> stats = new Map<String, Integer>();

        // Inspection Status
        stats.put('totalInspections',
            [SELECT COUNT() FROM Inspection__c]);

        stats.put('submittedInspections',
            [SELECT COUNT() FROM Inspection__c WHERE Inspection_Status__c = 'Submitted']);

        stats.put('draftInspections',
            [SELECT COUNT() FROM Inspection__c WHERE Inspection_Status__c = 'Draft']);

        stats.put('scheduledInspections',
            [SELECT COUNT() FROM Inspection__c WHERE Inspection_Status__c = 'Scheduled']);

        stats.put('reviewedInspections',
            [SELECT COUNT() FROM Inspection__c WHERE Inspection_Status__c = 'Reviewed']);

        stats.put('closedInspections',
            [SELECT COUNT() FROM Inspection__c WHERE Inspection_Status__c = 'Closed']);

        stats.put('failedInspections',
            [SELECT COUNT() FROM Inspection__c WHERE Failed_Checks__c > 0]);

        // Inspection Performance
        AggregateResult checkTotals = [
            SELECT
                SUM(Total_Checks__c) totalChecks,
                SUM(Passed_Checks__c) passedChecks,
                SUM(Failed_Checks__c) failedChecks,
                SUM(Critical_Failures__c) criticalFailures
            FROM Inspection__c
        ];

        Decimal totalChecksValue = (Decimal) checkTotals.get('totalChecks');
        Decimal passedChecksValue = (Decimal) checkTotals.get('passedChecks');
        Decimal failedChecksValue = (Decimal) checkTotals.get('failedChecks');
        Decimal criticalFailuresValue = (Decimal) checkTotals.get('criticalFailures');

        stats.put('totalChecks', totalChecksValue == null ? 0 : totalChecksValue.intValue());
        stats.put('passedChecks', passedChecksValue == null ? 0 : passedChecksValue.intValue());
        stats.put('failedChecks', failedChecksValue == null ? 0 : failedChecksValue.intValue());
        stats.put('criticalFailures', criticalFailuresValue == null ? 0 : criticalFailuresValue.intValue());

        // Risk Level
        stats.put('lowRiskInspections',
            [SELECT COUNT() FROM Inspection__c WHERE Risk_Level__c = 'Low']);

        stats.put('mediumRiskInspections',
            [SELECT COUNT() FROM Inspection__c WHERE Risk_Level__c = 'Medium']);

        stats.put('highRiskInspections',
            [SELECT COUNT() FROM Inspection__c WHERE Risk_Level__c = 'High']);

        stats.put('criticalRiskInspections',
            [SELECT COUNT() FROM Inspection__c WHERE Risk_Level__c = 'Critical']);

        // Compliance Score
        stats.put('highComplianceInspections',
            [SELECT COUNT() FROM Inspection__c WHERE Compliance_Score__c >= 0.8]);

        stats.put('lowComplianceInspections',
            [SELECT COUNT() FROM Inspection__c WHERE Compliance_Score__c < 0.8]);

        // Corrective Actions
        stats.put('openCorrectiveActions',
            [SELECT COUNT() FROM Corrective_Action__c WHERE Action_Status__c = 'Open']);

        stats.put('inProgressActions',
            [SELECT COUNT() FROM Corrective_Action__c WHERE Action_Status__c = 'In Progress']);

        stats.put('completedActions',
            [SELECT COUNT() FROM Corrective_Action__c WHERE Action_Status__c = 'Completed']);

        stats.put('verifiedActions',
            [SELECT COUNT() FROM Corrective_Action__c WHERE Action_Status__c = 'Verified']);

        // Overdue Corrective Actions
        stats.put('overdueCorrectiveActions',
            [SELECT COUNT()
             FROM Corrective_Action__c
             WHERE Due_Date__c < TODAY
             AND Action_Status__c NOT IN ('Completed', 'Verified')]);

        // Inspection Findings
        stats.put('openFindings',
            [SELECT COUNT() FROM Inspection_Finding__c WHERE Finding_Status__c = 'Open']);

        stats.put('minorFindings',
            [SELECT COUNT() FROM Inspection_Finding__c WHERE Severity__c = 'Minor']);

        stats.put('majorFindings',
            [SELECT COUNT() FROM Inspection_Finding__c WHERE Severity__c = 'Major']);

        stats.put('criticalFindings',
            [SELECT COUNT() FROM Inspection_Finding__c WHERE Severity__c = 'Critical']);

        // Inspection Trends - Inspections in the current month
        Date todayDate = Date.today();
        Date monthStart = todayDate.toStartOfMonth();
        Date nextMonthStart = monthStart.addMonths(1);

        stats.put('currentMonthInspections',
            [SELECT COUNT()
             FROM Inspection__c
             WHERE Inspection_Date__c >= :monthStart
             AND Inspection_Date__c < :nextMonthStart]);

        // Previous month inspections
        Date previousMonthStart = monthStart.addMonths(-1);

        stats.put('previousMonthInspections',
            [SELECT COUNT()
             FROM Inspection__c
             WHERE Inspection_Date__c >= :previousMonthStart
             AND Inspection_Date__c < :monthStart]);

        return stats;
    }
}