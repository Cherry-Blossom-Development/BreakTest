import HomePage, { signInFresh } from '../../pages/greywire-android/HomePage';
import MyPedalsPage from '../../pages/greywire-android/MyPedalsPage';
import { ApiUser, rows, userId, withDb } from '../../utils/greywireTestData';
import TestUsers from '../data/testUsers';

const MODEL = 'BreakTest Transfer';
// The spec's own pedals, so the seeded ones never change hands
const MINE = 'BE57000000000001';
const THEIRS = 'BE57000000000002';

/**
 * Pedal transfers on My Pedals: testmember in the app, testadmin through the
 * API. Each test starts with one pedal each and no transfers.
 */
describe('Greywire Android - Pedal transfers', () => {
    let me: number;
    let other: ApiUser;
    let mine: number;
    let theirs: number;

    async function clear(): Promise<void> {
        await withDb(async conn => {
            const pedals = 'SELECT id FROM greywire_pedals WHERE model = ?';
            await conn.query(`DELETE FROM greywire_pedal_transfers WHERE pedal_id IN (${pedals})`, [MODEL]);
            await conn.query(`DELETE FROM greywire_pedal_events WHERE pedal_id IN (${pedals})`, [MODEL]);
            await conn.query('DELETE FROM greywire_pedals WHERE model = ?', [MODEL]);
        });
    }

    async function addPedal(serial: string, owner: number): Promise<number> {
        return withDb(async conn => {
            const [made]: any = await conn.query(
                'INSERT INTO greywire_pedals (model, serial, claimed_by, claimed_at) VALUES (?, ?, ?, NOW())', [MODEL, serial, owner]);
            return made.insertId;
        });
    }

    const owner = async (pedal: number) => (await rows('SELECT claimed_by FROM greywire_pedals WHERE id = ?', [pedal]))[0].claimed_by;

    /** The latest transfer of a pedal, once there is one. */
    async function transferOf(pedal: number): Promise<{ id: number; status: string }> {
        let found: any;
        await browser.waitUntil(async () => {
            [found] = await rows('SELECT id, status FROM greywire_pedal_transfers WHERE pedal_id = ? ORDER BY id DESC LIMIT 1', [pedal]);
            return found !== undefined;
        }, { timeout: 15000, timeoutMsg: 'No transfer was started' });
        return found;
    }

    /** Opens My Pedals afresh from Home. */
    async function openMyPedals(): Promise<void> {
        if (await MyPedalsPage.screen.isDisplayed()) await MyPedalsPage.tap('back-button');
        await MyPedalsPage.tap('tab-home');
        await HomePage.openMyPedals();
        await MyPedalsPage.waitForScreen();
    }

    async function offer(handle: string): Promise<void> {
        await MyPedalsPage.scrollTap(`transfer-pedal-${mine}`);
        await MyPedalsPage.fill('transfer-handle-input', handle);
        await MyPedalsPage.tap('transfer-send-button');
    }

    before(async () => {
        me = await userId(TestUsers.member.handle);
        other = await ApiUser.signIn(TestUsers.admin.handle, TestUsers.admin.password);
        await clear();
        await signInFresh(TestUsers.member.handle, TestUsers.member.password);
    });

    beforeEach(async () => {
        await clear();
        mine = await addPedal(MINE, me);
        theirs = await addPedal(THEIRS, other.id);
    });

    after(clear);

    it('should refuse an unknown username, then offer the pedal and cancel', async () => {
        await openMyPedals();
        await offer('zzqx-nobody');
        expect(await MyPedalsPage.isShown('transfer-dialog-error')).toBe(true);
        await MyPedalsPage.fill('transfer-handle-input', other.handle);
        await MyPedalsPage.tap('transfer-send-button');
        const { id } = await transferOf(mine);
        await MyPedalsPage.scrollTap(`cancel-transfer-${id}`);
        await MyPedalsPage.waitGone(`transfer-${id}`);
        expect((await transferOf(mine)).status).toBe('cancelled');
        expect(await owner(mine)).toBe(me);
    });

    it('should accept a pedal someone offers', async () => {
        await other.call('POST', `/api/greywire/pedals/${theirs}/transfer`, { handle: TestUsers.member.handle });
        const { id } = await transferOf(theirs);
        await openMyPedals();
        await MyPedalsPage.scrollTap(`accept-transfer-${id}`);
        await MyPedalsPage.waitGone(`transfer-${id}`);
        expect(await owner(theirs)).toBe(me);
        await MyPedalsPage.scrollTo(`pedal-card-${theirs}`);
    });

    it('should approve a request for my pedal', async () => {
        await other.call('POST', '/api/greywire/transfers/request', { serial: MINE });
        const { id } = await transferOf(mine);
        await openMyPedals();
        await MyPedalsPage.scrollTap(`accept-transfer-${id}`);
        await MyPedalsPage.tap('confirm-button');
        await MyPedalsPage.waitGone(`transfer-${id}`);
        await MyPedalsPage.waitGone(`pedal-card-${mine}`);
        expect(await owner(mine)).toBe(other.id);
    });

    it('should decline a request for my pedal', async () => {
        await other.call('POST', '/api/greywire/transfers/request', { serial: MINE });
        const { id } = await transferOf(mine);
        await openMyPedals();
        await MyPedalsPage.scrollTap(`decline-transfer-${id}`);
        await MyPedalsPage.waitGone(`transfer-${id}`);
        expect((await transferOf(mine)).status).toBe('declined');
        expect(await owner(mine)).toBe(me);
    });
});
