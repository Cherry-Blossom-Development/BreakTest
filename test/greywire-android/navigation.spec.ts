import { signInFresh } from '../../pages/greywire-android/HomePage';
import TabsPage, { GreywireTab } from '../../pages/greywire-android/TabsPage';
import TestUsers from '../data/testUsers';

describe('Greywire Android - Navigation', () => {
    before(async () => {
        await signInFresh(TestUsers.member.handle, TestUsers.member.password);
    });

    const tabs: GreywireTab[] = ['sessions', 'chat', 'friends', 'profile', 'home'];
    for (const tab of tabs) {
        it(`should open the ${tab} tab`, async () => {
            await TabsPage.open(tab);
        });
    }

    it('should go back to Home from another tab', async () => {
        await TabsPage.open('friends');
        await driver.back();
        expect(await TabsPage.isShown('home-title')).toBe(true);
    });
});
