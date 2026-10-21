import BasePage from './BasePage';

/**
 * Page object for the Greywire community claim page (/claim on the Greywire
 * host), where a signed-in user enters a pedal serial to become a member.
 */
class GreywireClaimPage extends BasePage {
    get heading() {
        return $('.claim-card h1');
    }

    get serialInput() {
        return $('#claim-serial');
    }

    get claimButton() {
        return $('.claim-form button[type="submit"]');
    }

    get errorMessage() {
        return $('.claim-error');
    }

    get continueLink() {
        return $('button=Go to the community');
    }

    async open(): Promise<void> {
        await super.open('/claim');
    }

    async claim(serial: string): Promise<void> {
        await this.serialInput.waitForDisplayed();
        await this.serialInput.setValue(serial);
        await this.claimButton.click();
    }
}

export default new GreywireClaimPage();
