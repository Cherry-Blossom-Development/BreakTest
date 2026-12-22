import GreywirePage from './GreywirePage';
import LoginPage from './LoginPage';
import { freshStart } from './GreywirePage';

class GreywireHomePage extends GreywirePage {
    get title() { return this.rid('home-title'); }
    get membershipCard() { return this.rid('membership-card'); }
    get claimPedalButton() { return this.rid('claim-pedal-button'); }

    async waitForScreen(timeout = 30000): Promise<void> {
        await this.title.waitForDisplayed({ timeout });
    }

    /** Waits until the membership card has loaded and says member or not. */
    async membershipStatus(timeout = 20000): Promise<'member' | 'not-member'> {
        await this.scrollTo('membership-card');
        let status: 'member' | 'not-member' | null = null;
        await browser.waitUntil(async () => {
            if (await this.hasText('MEMBER', 500)) status = 'member';
            else if (await this.hasText('NOT A MEMBER YET', 500)) status = 'not-member';
            return status !== null;
        }, { timeout, timeoutMsg: 'The membership card never loaded' });
        return status!;
    }

    async openMyPedals(): Promise<void> {
        await (await this.scrollTo('my-pedals-card')).click();
    }

    async openClaim(): Promise<void> {
        await (await this.scrollTo('claim-pedal-button')).click();
    }
}

const HomePage = new GreywireHomePage();
export default HomePage;

/** Starts the app signed out, signs in and waits for Home (the seeded users have accepted the EULA). */
export async function signInFresh(handle: string, password: string): Promise<void> {
    await freshStart();
    await LoginPage.waitForScreen();
    await LoginPage.login(handle, password);
    await HomePage.waitForScreen();
}
