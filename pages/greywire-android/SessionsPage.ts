import GreywirePage from './GreywirePage';

/** The Sessions tab: My Sessions, Band and Bands, and what opens inside it. */
class GreywireSessionsPage extends GreywirePage {
    /** Opens the tab's lists afresh, leaving any open session, band or form. */
    async open(section: 'mine' | 'band' | 'bands'): Promise<void> {
        await this.tap('tab-home');
        await this.rid('home-title').waitForDisplayed({ timeout: 15000 });
        await this.tap('tab-sessions');
        for (let i = 0; i < 4 && !(await this.isShown('sessions-screen', 3000)); i++) await this.goBack();
        await this.tap(`sessions-section-${section}`);
    }
}

export default new GreywireSessionsPage();
