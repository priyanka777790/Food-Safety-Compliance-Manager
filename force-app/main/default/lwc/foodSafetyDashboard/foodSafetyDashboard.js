import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getDashboardStats from '@salesforce/apex/FoodSafetyDashboardController.getDashboardStats';

export default class FoodSafetyDashboard extends LightningElement {

    totalInspections = 0;
    submittedInspections = 0;
    draftInspections = 0;
    scheduledInspections = 0;
    reviewedInspections = 0;
    closedInspections = 0;

    lowRiskInspections = 0;
    mediumRiskInspections = 0;
    highRiskInspections = 0;
    criticalRiskInspections = 0;

    highComplianceInspections = 0;
    lowComplianceInspections = 0;

    failedInspections = 0;

    openCorrectiveActions = 0;
    overdueCorrectiveActions = 0;
    currentMonthInspections = 0;
    previousMonthInspections = 0;
    inProgressActions = 0;
    completedActions = 0;
    verifiedActions = 0;

    openFindings = 0;
    minorFindings = 0;
    majorFindings = 0;
    criticalFindings = 0;

    totalChecks = 0;
    passedChecks = 0;
    failedChecks = 0;
    criticalFailures = 0;

    error;
    wiredDashboardResult;

    // Last Refreshed Timestamp
    lastRefreshed = 'Loading...';

    // Update timestamp
    updateRefreshTime() {
        this.lastRefreshed = new Intl.DateTimeFormat('en-IN', {
            dateStyle: 'medium',
            timeStyle: 'medium'
        }).format(new Date());
    }

    // Refresh Dashboard
    async handleRefresh() {
        try {
            await refreshApex(this.wiredDashboardResult);

            this.updateRefreshTime();

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Dashboard statistics refreshed successfully!',
                    variant: 'success'
                })
            );

        } catch (error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Refresh Failed',
                    message: 'Unable to refresh dashboard statistics.',
                    variant: 'error'
                })
            );
        }
    }

    // Overall Passed Checks Percentage
    get passedChecksPercentage() {
        if (this.totalChecks === 0) {
            return 0;
        }

        return Math.round(
            (this.passedChecks / this.totalChecks) * 100
        );
    }

    // Overall Compliance Progress Bar
    get progressBarStyle() {
        let barColor;

        if (this.passedChecksPercentage >= 80) {
            barColor = '#16a34a';
        } else if (this.passedChecksPercentage >= 60) {
            barColor = '#f59e0b';
        } else {
            barColor = '#dc2626';
        }

        return `width: ${this.passedChecksPercentage}%; background-color: ${barColor};`;
    }

    // Passed Checks Bar
    get passedChecksBarStyle() {
        const percentage = this.totalChecks === 0
            ? 0
            : Math.min((this.passedChecks / this.totalChecks) * 100, 100);

        return `width: ${percentage}%; background-color: #16a34a;`;
    }

    // Failed Checks Bar
    get failedChecksBarStyle() {
        const percentage = this.totalChecks === 0
            ? 0
            : Math.min((this.failedChecks / this.totalChecks) * 100, 100);

        return `width: ${percentage}%; background-color: #f59e0b;`;
    }

    // Critical Failures Bar
    get criticalFailuresBarStyle() {
        const percentage = this.totalChecks === 0
            ? 0
            : Math.min((this.criticalFailures / this.totalChecks) * 100, 100);

        return `width: ${percentage}%; background-color: #dc2626;`;
    }

    // Individual Performance Percentages
    get passedChecksBarPercentage() {
        return this.totalChecks === 0
            ? 0
            : Math.round((this.passedChecks / this.totalChecks) * 100);
    }

    get failedChecksBarPercentage() {
        return this.totalChecks === 0
            ? 0
            : Math.round((this.failedChecks / this.totalChecks) * 100);
    }

    get criticalFailuresBarPercentage() {
        return this.totalChecks === 0
            ? 0
            : Math.round((this.criticalFailures / this.totalChecks) * 100);
    }

    // Compliance Status Message
    get complianceStatusMessage() {
        if (this.passedChecksPercentage >= 80) {
            return 'Excellent Compliance';
        } else if (this.passedChecksPercentage >= 60) {
            return 'Needs Improvement';
        } else {
            return 'Critical Attention Required';
        }
    }

    // Compliance Status Text Color
    get complianceStatusStyle() {
        if (this.passedChecksPercentage >= 80) {
            return 'color: #16a34a; font-weight: bold;';
        } else if (this.passedChecksPercentage >= 60) {
            return 'color: #f59e0b; font-weight: bold;';
        } else {
            return 'color: #dc2626; font-weight: bold;';
        }
    }

    @wire(getDashboardStats)
    wiredStats(result) {

        this.wiredDashboardResult = result;

        const { data, error } = result;

        if (data) {

            // Automatically update timestamp when dashboard loads
            this.updateRefreshTime();

            this.totalInspections = data.totalInspections;
            this.submittedInspections = data.submittedInspections;
            this.draftInspections = data.draftInspections;
            this.scheduledInspections = data.scheduledInspections;
            this.reviewedInspections = data.reviewedInspections;
            this.closedInspections = data.closedInspections;

            this.lowRiskInspections = data.lowRiskInspections;
            this.mediumRiskInspections = data.mediumRiskInspections;
            this.highRiskInspections = data.highRiskInspections;
            this.criticalRiskInspections = data.criticalRiskInspections;

            this.highComplianceInspections = data.highComplianceInspections;
            this.lowComplianceInspections = data.lowComplianceInspections;

            this.failedInspections = data.failedInspections;

            this.openCorrectiveActions = data.openCorrectiveActions;
            this.overdueCorrectiveActions = data.overdueCorrectiveActions;
            this.currentMonthInspections = data.currentMonthInspections;
            this.previousMonthInspections = data.previousMonthInspections;
            this.inProgressActions = data.inProgressActions;
            this.completedActions = data.completedActions;
            this.verifiedActions = data.verifiedActions;

            this.openFindings = data.openFindings;
            this.minorFindings = data.minorFindings;
            this.majorFindings = data.majorFindings;
            this.criticalFindings = data.criticalFindings;

            // Inspection Performance
            this.totalChecks = data.totalChecks;
            this.passedChecks = data.passedChecks;
            this.failedChecks = data.failedChecks;
            this.criticalFailures = data.criticalFailures;

            this.error = undefined;

        } else if (error) {
            this.error = error;
        }
    }
}