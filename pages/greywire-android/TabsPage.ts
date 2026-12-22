import GreywirePage from './GreywirePage';

export type GreywireTab = 'home' | 'sessions' | 'chat' | 'friends' | 'profile';

/** The bottom tabs and the screens they open. */
class GreywireTabsPage extends GreywirePage {
    tab(name: GreywireTab) { return this.rid(`tab-${name}`); }

    /** The tag of the tab's screen. */
    screenId(name: GreywireTab): string {
        return name === 'home' ? 'home-title' : `${name}-screen`;
    }

    async open(name: GreywireTab): Promise<void> {
        await this.tab(name).click();
        await this.rid(this.screenId(name)).waitForDisplayed({ timeout: 20000 });
    }

    async signOut(): Promise<void> {
        await this.open('profile');
        await (await this.scrollTo('logout-button')).click();
    }
}

export default new GreywireTabsPage();
