import LoginPage from '../../pages/greywire-android/LoginPage';
import HomePage from '../../pages/greywire-android/HomePage';
import TabsPage from '../../pages/greywire-android/TabsPage';
import { freshStart } from '../../pages/greywire-android/GreywirePage';
import TestUsers from '../data/testUsers';

describe('Greywire Android - Login', () => {
    beforeEach(async () => {
        await freshStart();
        await LoginPage.waitForScreen();
    });

    it('should show the login screen when signed out', async () => {
        expect(await LoginPage.isDisplayed()).toBe(true);
    });

    it('should refuse a wrong password', async () => {
        await LoginPage.login(TestUsers.standard.handle, 'WrongPassword!');
        const message = await LoginPage.getErrorMessage();
        expect(message.length).toBeGreaterThan(0);
        expect(await LoginPage.isDisplayed()).toBe(true);
    });

    it('should sign in and open Home', async () => {
        await LoginPage.login(TestUsers.member.handle, TestUsers.member.password);
        await HomePage.waitForScreen();
        expect(await HomePage.title.isDisplayed()).toBe(true);
    });

    it('should stay signed in after a restart', async () => {
        await LoginPage.login(TestUsers.member.handle, TestUsers.member.password);
        await HomePage.waitForScreen();
        await driver.terminateApp('com.cherryblossomdev.greywire');
        await driver.activateApp('com.cherryblossomdev.greywire');
        await HomePage.waitForScreen();
    });

    it('should sign out from Profile', async () => {
        await LoginPage.login(TestUsers.member.handle, TestUsers.member.password);
        await HomePage.waitForScreen();
        await TabsPage.signOut();
        await LoginPage.waitForScreen(20000);
    });
});
