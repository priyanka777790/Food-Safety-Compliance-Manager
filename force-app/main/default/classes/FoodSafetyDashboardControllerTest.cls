@isTest
private class FoodSafetyDashboardControllerTest {

    @isTest
    static void testDashboardStats() {

        // Create two inspections
        Inspection__c submittedInspection = new Inspection__c(
            Inspection_Date__c = Date.today(),
            Inspection_Status__c = 'Submitted',
            Total_Checks__c = 10,
            Passed_Checks__c = 8,
            Failed_Checks__c = 2,
            Critical_Failures__c = 1,
            Risk_Level__c = 'High'
        );

        Inspection__c draftInspection = new Inspection__c(
            Inspection_Date__c = Date.today(),
            Inspection_Status__c = 'Draft',
            Total_Checks__c = 10,
            Passed_Checks__c = 10,
            Failed_Checks__c = 0,
            Critical_Failures__c = 0,
            Risk_Level__c = 'Low'
        );

        insert new List<Inspection__c>{
            submittedInspection, draftInspection
        };

        // Create food safety findings
        Inspection_Finding__c openFinding =
            new Inspection_Finding__c(
                Inspection__c = submittedInspection.Id,
                Category__c = 'Food Storage',
                Severity__c = 'Critical',
                Finding_Status__c = 'Open'
            );

        Inspection_Finding__c resolvedFinding =
            new Inspection_Finding__c(
                Inspection__c = submittedInspection.Id,
                Category__c = 'Kitchen Hygiene',
                Severity__c = 'Minor',
                Finding_Status__c = 'Resolved'
            );

        insert new List<Inspection_Finding__c>{
            openFinding, resolvedFinding
        };

        Test.startTest();

        Map<String, Integer> stats =
            FoodSafetyDashboardController.getDashboardStats();

        Test.stopTest();

        // Inspection Status Assertions
        System.assertEquals(2, stats.get('totalInspections'));
        System.assertEquals(1, stats.get('submittedInspections'));
        System.assertEquals(1, stats.get('draftInspections'));
        System.assertEquals(0, stats.get('scheduledInspections'));
        System.assertEquals(0, stats.get('reviewedInspections'));
        System.assertEquals(0, stats.get('closedInspections'));
        System.assertEquals(1, stats.get('failedInspections'));

        // Inspection Performance Assertions
        System.assertEquals(20, stats.get('totalChecks'));
        System.assertEquals(18, stats.get('passedChecks'));
        System.assertEquals(2, stats.get('failedChecks'));
        System.assertEquals(1, stats.get('criticalFailures'));

        // Risk Level Assertions
        System.assertEquals(1, stats.get('highRiskInspections'));
        System.assertEquals(1, stats.get('lowRiskInspections'));
        System.assertEquals(0, stats.get('mediumRiskInspections'));
        System.assertEquals(0, stats.get('criticalRiskInspections'));

        // Compliance Score Assertions
        System.assertEquals(2, stats.get('highComplianceInspections'));
        System.assertEquals(0, stats.get('lowComplianceInspections'));

        // Corrective Action Assertions
        System.assertEquals(2, stats.get('openCorrectiveActions'));
        
        // Finding Assertions
        System.assertEquals(1, stats.get('openFindings'));
        System.assertEquals(1, stats.get('minorFindings'));
        System.assertEquals(0, stats.get('majorFindings'));
        System.assertEquals(1, stats.get('criticalFindings'));

        // Inspection Trends Assertions
        System.assertEquals(2, stats.get('currentMonthInspections'));
        System.assertEquals(0, stats.get('previousMonthInspections'));
    }
}