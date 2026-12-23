import GreywirePage from './GreywirePage';
import TabsPage from './TabsPage';

export type FriendsSection = 'friends' | 'requests' | 'find' | 'blocked';

/** The Friends tab, and the profile a person on it opens. */
class GreywireFriendsPage extends GreywirePage {
    get findInput() { return this.rid('find-input'); }

    /** Opens the tab afresh (it loads its lists each time it's opened). */
    async open(section: FriendsSection): Promise<void> {
        await TabsPage.open('home');
        await TabsPage.open('friends');
        await this.tap(`friends-section-${section}`);
    }

    async confirm(): Promise<void> {
        await this.tap('confirm-button');
    }

    async find(text: string): Promise<void> {
        await this.findInput.waitForDisplayed({ timeout: 15000 });
        await this.findInput.setValue(text);
        await this.hideKeyboard();
    }
}

export default new GreywireFriendsPage();
