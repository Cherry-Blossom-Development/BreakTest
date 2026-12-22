import GreywirePage from './GreywirePage';

class GreywireMyPedalsPage extends GreywirePage {
    get screen() { return this.rid('my-pedals-screen'); }
    get claimAnotherButton() { return this.rid('claim-another-button'); }

    async waitForScreen(timeout = 20000): Promise<void> {
        await this.screen.waitForDisplayed({ timeout });
    }

    /** The card for a pedal, by its pedal id (not its serial). */
    pedalCard(pedalId: number) { return this.rid(`pedal-card-${pedalId}`); }
}

export default new GreywireMyPedalsPage();
