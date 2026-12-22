import mysql from 'mysql2/promise';
import HomePage, { signInFresh } from '../../pages/greywire-android/HomePage';
import ClaimPage from '../../pages/greywire-android/ClaimPage';
import TestUsers from '../data/testUsers';

// The seeded, unclaimed test pedal this suite claims as testuser (and gives back)
const SERIAL = '00000000000000A2';

async function withDb<T>(fn: (conn: mysql.Connection) => Promise<T>): Promise<T> {
    const conn = await mysql.createConnection({
        host: process.env.TEST_DB_HOST,
        port: Number(process.env.TEST_DB_PORT),
        user: process.env.TEST_DB_USER,
        password: process.env.TEST_DB_PASS,
        database: process.env.TEST_DB_NAME,
    });
    try {
        return await fn(conn);
    } finally {
        await conn.end();
    }
}

// Puts the pedal back unclaimed, as the seed has it
async function releasePedal(): Promise<void> {
    await withDb(async conn => {
        await conn.execute(
            `DELETE e FROM greywire_pedal_events e JOIN greywire_pedals p ON p.id = e.pedal_id
             WHERE p.serial = ? AND e.event <> 'added'`,
            [SERIAL]
        );
        await conn.execute('UPDATE greywire_pedals SET claimed_by = NULL, claimed_at = NULL WHERE serial = ?', [SERIAL]);
    });
}

/**
 * Claiming a pedal by its serial. The backend allows 10 failed claims per user
 * per hour; this suite makes one failed claim per run.
 */
describe('Greywire Android - Claim a pedal', () => {
    before(async () => {
        await releasePedal();
        await signInFresh(TestUsers.standard.handle, TestUsers.standard.password);
        expect(await HomePage.membershipStatus()).toBe('not-member');
    });

    after(async () => {
        await releasePedal();
    });

    it('should refuse a serial that is not a Greywire pedal', async () => {
        await HomePage.openClaim();
        await ClaimPage.waitForScreen();
        await ClaimPage.claim('FFFFFFFFFFFFFFFF');
        await ClaimPage.error.waitForDisplayed({ timeout: 15000 });
        expect((await ClaimPage.error.getText()).length).toBeGreaterThan(0);
        await ClaimPage.goBack();
        await HomePage.waitForScreen();
    });

    it('should offer a transfer request for a pedal someone else owns', async () => {
        await HomePage.openClaim();
        await ClaimPage.waitForScreen();
        await ClaimPage.claim(TestUsers.member.pedalSerial);
        await ClaimPage.requestTransferButton.waitForDisplayed({ timeout: 15000 });
        await ClaimPage.goBack();
        await HomePage.waitForScreen();
    });

    it('should claim a registered serial and become a member', async () => {
        await HomePage.openClaim();
        await ClaimPage.waitForScreen();
        await ClaimPage.claim(SERIAL);
        await ClaimPage.success.waitForDisplayed({ timeout: 15000 });
        await ClaimPage.doneButton.click();
        await HomePage.waitForScreen();
        expect(await HomePage.membershipStatus()).toBe('member');
        expect(await HomePage.hasText(SERIAL)).toBe(true);
    });
});
