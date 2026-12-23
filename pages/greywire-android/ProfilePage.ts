import GreywirePage from './GreywirePage';
import TabsPage from './TabsPage';

/** The Profile tab, its edit forms and Settings. */
class GreywireProfilePage extends GreywirePage {
    /** Opens the tab and waits for the profile. */
    async open(): Promise<void> {
        await TabsPage.open('profile');
        await this.scrollTo('profile-header');
    }

    /** Waits until a form has closed and the tab shows again. */
    async waitForReturn(form: string): Promise<void> {
        await this.waitGone(form);
        await this.rid('profile-screen').waitForDisplayed({ timeout: 15000 });
    }

    async isOn(switchId: string): Promise<boolean> {
        return (await (await this.scrollTo(switchId)).getAttribute('checked')) === 'true';
    }
}

export default new GreywireProfilePage();
