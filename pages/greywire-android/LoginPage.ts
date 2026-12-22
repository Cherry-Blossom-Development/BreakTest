import GreywirePage from './GreywirePage';

class GreywireLoginPage extends GreywirePage {
    get usernameInput() { return this.rid('username-input'); }
    get passwordInput() { return this.rid('password-input'); }
    get loginButton() { return this.rid('login-button'); }
    get errorMessage() { return this.rid('error-message'); }

    async waitForScreen(timeout = 60000): Promise<void> {
        await this.loginButton.waitForDisplayed({ timeout });
    }

    async isDisplayed(): Promise<boolean> {
        return this.isShown('login-button', 3000);
    }

    async login(handle: string, password: string): Promise<void> {
        await this.usernameInput.setValue(handle);
        await this.passwordInput.setValue(password);
        await this.hideKeyboard();
        await this.loginButton.click();
    }

    async getErrorMessage(timeout = 15000): Promise<string> {
        await this.errorMessage.waitForDisplayed({ timeout });
        return this.errorMessage.getText();
    }
}

export default new GreywireLoginPage();
