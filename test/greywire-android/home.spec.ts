import HomePage, { signInFresh } from '../../pages/greywire-android/HomePage';
import MyPedalsPage from '../../pages/greywire-android/MyPedalsPage';
import TestUsers from '../data/testUsers';

/**
 * Home: the membership card, My Pedals and the pedal catalog. Uses the seeded
 * users: testmember owns pedal 00000000000000B1, testuser has no pedals.
 */
describe('Greywire Android - Home', () => {
    describe('as a member', () => {
        before(async () => {
            await signInFresh(TestUsers.member.handle, TestUsers.member.password);
        });

        it('should show the member state with the pedal', async () => {
            expect(await HomePage.membershipStatus()).toBe('member');
            expect(await HomePage.hasText(TestUsers.member.pedalSerial)).toBe(true);
        });

        it('should show the main pedals from the catalog', async () => {
            await HomePage.scrollTo('pedal-card-flashover');
            await HomePage.scrollTo('pedal-card-switchyard');
        });

        it('should show the upcoming pedals', async () => {
            for (const slug of ['tap-changer', 'three-phase', 'rolling-blackout', 'double-circuit']) {
                await HomePage.scrollTo(`next-pedal-${slug}`);
            }
        });

        it('should open My Pedals with the claimed pedal', async () => {
            await HomePage.openMyPedals();
            await MyPedalsPage.waitForScreen();
            expect(await MyPedalsPage.hasText(TestUsers.member.pedalSerial)).toBe(true);
            expect(await MyPedalsPage.hasText('Oct 2026')).toBe(true);
            await MyPedalsPage.goBack();
            // Back to Home as it was left, scrolled down to the My Pedals card
            expect(await HomePage.isShown('my-pedals-card')).toBe(true);
        });
    });

    describe('as a non-member', () => {
        before(async () => {
            await signInFresh(TestUsers.standard.handle, TestUsers.standard.password);
        });

        it('should show the not-a-member state with Claim a pedal', async () => {
            expect(await HomePage.membershipStatus()).toBe('not-member');
            expect(await HomePage.hasText('Claim a pedal')).toBe(true);
        });
    });
});
