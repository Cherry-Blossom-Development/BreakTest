import GreywirePage from './GreywirePage';

class GreywireClaimPage extends GreywirePage {
    get screen() { return this.rid('claim-screen'); }
    get serialInput() { return this.rid('serial-input'); }
    get claimButton() { return this.rid('claim-button'); }
    get requestTransferButton() { return this.rid('request-transfer-button'); }
    get error() { return this.rid('claim-error'); }
    get success() { return this.rid('claim-success'); }
    get doneButton() { return this.rid('claim-done-button'); }

    async waitForScreen(timeout = 20000): Promise<void> {
        await this.screen.waitForDisplayed({ timeout });
    }

    async claim(serial: string): Promise<void> {
        await this.serialInput.setValue(serial);
        await this.hideKeyboard();
        await this.claimButton.click();
    }
}

export default new GreywireClaimPage();
